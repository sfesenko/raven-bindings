namespace Raven.Elmish

/// Enqueues a message and wakes the frame loop. Safe from any thread.
type Dispatch<'Msg> = 'Msg -> unit
