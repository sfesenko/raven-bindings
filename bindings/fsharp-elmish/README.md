# Raven.FSharp.Elmish

Optional Elmish MVU host for Raven's F# bindings. Add it alongside
`Raven.FSharp`; the core package does not depend on it.

It provides `RavenProgram` (with the `Program` alias kept for compatibility),
`Host`, `Bindings`, `Sub`, `Command`, `SubscriptionScope` and `Dispatch` over
Raven's frame pump. `Cmd<'Msg>` comes from Elmish.

`Program.Subscribe` takes a `SubscriptionScope` and adds subscriptions with
`scope.Add(...)`; adding after the scope closes (after `Subscribe` returns or
the host stops) raises `InvalidOperationException` and disposes the supplied
subscription. `Host.start` applies the initial view, starts initial commands
and runs `Subscribe`. If `Init`, `View` or `Subscribe` throws, or another
exception escapes command setup, start disposes subscriptions already added,
clears the host's binding cache and propagates the exception. Command effects run
through `ElmishCommandRunner.run`, which catches, logs and isolates each effect
exception, so a command effect fault does not fail `Host.start` or `Host.step`.

`Host.step` returns `unit`, drains the dispatch queue, runs `Update` and
`View`, runs returned commands and pumps one frame. An `Update`, `View` or live
subscription refresh exception stops the host: it disposes subscriptions,
clears the host's binding cache and propagates, and later steps raise
`InvalidOperationException`. `Host.stop` disposes subscriptions, clears only
that host's binding cache (the standalone fallback used outside a host is left
alone) and returns the exit code; `Host.run` is the blocking loop over them.
`Host.step` after `Host.stop` raises `InvalidOperationException`. Dispatching
synchronously from `View` raises `InvalidOperationException`; dispatch from
`Update`, commands and background callbacks remains allowed.

`Bindings.apply` uses a per-host cache with non-boxing comparisons (weak keys
keep dropped `WidgetRef`s collectable); stopping one host does not clear
another host's cache. `Sub.refresh` keeps the old working binding until
resubscription succeeds and lets a bind failure surface from `Host.step`
instead of logging once per frame. `Ui.mount` failures are returned at mount;
resolved handles are passed into the `WidgetRef`s.
`Sub.action`, `Sub.buttonClicked`, `Sub.sliderChanged` and `Sub.timer` take
the `Dispatch` first and return `IDisposable`. `Sub.timer` raises
`InvalidOperationException` for a negative or NaN interval, before `Core.init`,
off the UI thread, or when Raven rejects the timer. `Sub.tryTimer` returns
`Result<IDisposable, RavenError>` with the local invalid-value/not-initialized/
wrong-thread error or Raven's native error. `Raven.Elmish.Command.ofAsync work
arg onSuccess onError` passes the `exn` from an async fault to `onError` so
thread-pool exceptions do not escape.

See `bindings/fsharp/README.md` for the full API and known limitations (static
subscriptions and command cancellation).
The counter sample lives in `samples/fsharp/counter_elmish`.
