namespace Raven.Elmish

/// Enqueues a message and wakes the frame loop. Safe from any thread. This is
/// an alias of Elmish's Dispatch type, not a new type that shadows it.
type Dispatch<'Msg> = Elmish.Dispatch<'Msg>
