# Raven.FSharp.Elmish

Optional Elmish MVU host for Raven's F# bindings. Add it alongside
`Raven.FSharp`; the core package does not depend on it.

It provides `Program`, `Host`, `Bindings`, `Sub` and `Dispatch` over Raven's
frame pump. `Cmd<'Msg>` comes from Elmish.

## Known limitations

- `Subscribe` runs once in `Host.start` and receives only the dispatch. It
  cannot depend on the model, and there is no keyed subscription diffing,
  `Sub.map` or `Program.map`. Bind the static widgets up front and decide
  conditional behavior in `Update`; subscriptions for dynamically created
  widgets have to be managed by the application.
- Timers are created with the host subscriptions, so they are fixed at start
  too.
- `Host.stop` disposes subscriptions but does not cancel commands that are
  already running. A late dispatch is enqueued; it is only applied if the host
  is stepped again.
- `Bindings.apply` keeps its cache in one process-wide table. Concurrent
  hosts/windows share it, and `Host.stop` clears it for all of them. Multiple
  hosts are not isolated.

The full Elmish documentation and the counter sample live in the repository
under `bindings/fsharp/README.md` and `samples/fsharp/counter_elmish`.
