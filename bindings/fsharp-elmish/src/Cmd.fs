namespace Raven.Elmish

open System

/// Internal command helpers. Elmish already dispatches on whatever thread an
/// effect runs on, and [Host]'s dispatch is thread-safe, so the helpers only
/// add the failure policy: one broken effect is reported, the rest still run.
module internal ElmishCommandRunner =
    /// Runs [cmd] on the calling thread. An exception from an effect is
    /// reported instead of unwinding into the host.
    let run (dispatch: 'Msg -> unit) (cmd: Elmish.Cmd<'Msg>) : unit =
        for effect in cmd do
            try
                effect dispatch
            with error ->
                Console.Error.WriteLine($"raven: Elmish command: {error.Message}")

/// Command helpers that add an explicit error policy to Elmish commands.
module Command =
    /// Wraps an async effect so both its result and a thread-pool exception
    /// become messages: a fault passes the exception to [onError] instead of
    /// escaping the command runner. The argument order mirrors
    /// [Elmish.Cmd.OfAsync.either].
    let ofAsync (work: 'Arg -> Async<'Result>) (arg: 'Arg)
            (onSuccess: 'Result -> 'Msg) (onError: exn -> 'Msg)
            : Elmish.Cmd<'Msg> =
        Elmish.Cmd.OfAsync.either work arg onSuccess onError
