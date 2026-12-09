namespace Raven.Elmish

/// Internal command helpers. Elmish already dispatches on whatever thread an
/// effect runs on, and [Host]'s dispatch is thread-safe, so the helpers only
/// add the failure policy: one broken effect is reported, the rest still run.
module internal Cmd =
    /// Runs [cmd] on the calling thread. An exception from an effect is
    /// reported instead of unwinding into the host.
    let run (dispatch: 'Msg -> unit) (cmd: Elmish.Cmd<'Msg>) : unit =
        for effect in cmd do
            try
                effect dispatch
            with error ->
                eprintfn "raven: Elmish command: %s" error.Message
