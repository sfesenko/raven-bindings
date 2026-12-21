# Raven.FSharp.Elmish

Optional Elmish MVU host for Raven's F# bindings. Add it alongside
`Raven.FSharp`; the core package does not depend on it.

It provides `Program`, `Host`, `Bindings`, `Sub`, `Command`, `SubscriptionScope`
and `Dispatch` over Raven's frame pump. `Cmd<'Msg>` comes from Elmish.

`Program.Subscribe` takes a `SubscriptionScope` and adds subscriptions with
`scope.Add(...)`; adding after the scope closes (after `Subscribe` returns or
the host stops) raises `InvalidOperationException` and disposes the supplied
subscription. `Host.start` applies the initial view, starts initial commands
and runs `Subscribe`. If `Init`, `View` or `Subscribe` throws, or another
exception escapes command setup, start disposes subscriptions already added,
clears the binding cache and propagates the exception. Command effects run
through `CommandRunner.run`, which catches, logs and isolates each effect
exception, so a command effect fault does not fail `Host.start` or `Host.step`.

`Host.step` drains the dispatch queue, runs `Update` and `View`, runs returned
commands and pumps one frame. An `Update` or `View` exception stops the host:
it disposes subscriptions, clears the binding cache and propagates, and later
steps raise `InvalidOperationException`. `Host.stop` disposes subscriptions
and returns the exit code; `Host.run` is the blocking loop over them.
`Host.step` after `Host.stop` raises `InvalidOperationException`. Dispatching
synchronously from `View` raises `InvalidOperationException`; dispatch from
`Update`, commands and background callbacks remains allowed.

`Sub.action`, `Sub.buttonClicked`, `Sub.sliderChanged` and `Sub.timer` take
the `Dispatch` first and return `IDisposable`. `Sub.timer` raises
`InvalidOperationException` for a negative or NaN interval, before `Core.init`,
off the UI thread, or when Raven rejects the timer. `Sub.tryTimer` returns
`Result<IDisposable, RavenError>` with the local invalid-value/not-initialized/
wrong-thread error or Raven's native error. `Raven.Elmish.Command.ofAsync work
arg onSuccess onError` passes the `exn` from an async fault to `onError` so
thread-pool exceptions do not escape.

See `bindings/fsharp/README.md` for the full API and known limitations (the
process-wide binding cache, static subscriptions and command cancellation).
The counter sample lives in `samples/fsharp/counter_elmish`.
