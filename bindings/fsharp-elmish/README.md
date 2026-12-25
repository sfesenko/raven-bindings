# Raven.FSharp.Elmish

Optional Elmish MVU host for Raven's F# bindings. Add it alongside
`Raven.FSharp`; the core package does not depend on it.

It provides `RavenProgram` (with the `Program` alias kept for compatibility),
`Host`, `Bindings`, `Sub`, `Command`, `SubscriptionScope` and `Dispatch` over
Raven's frame pump. `Cmd<'Msg>` comes from Elmish.

See [Raven for F# — Elmish](../fsharp/README.md#elmish) for the host
lifecycle, step/stop and failure semantics, threading rules, binding cache,
subscriptions, timers and the current limitations.
The complete sample lives in `samples/fsharp/counter_elmish`.
