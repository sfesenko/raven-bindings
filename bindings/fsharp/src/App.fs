namespace Raven

open System
open Raven.Types

/// Entry points of an application built on the typed API: starting Raven,
/// running the non-Elmish frame loop, and scoping a window to a function.
module App =

    /// Initializes Raven with [desc], runs [body], then always shuts Raven
    /// down. Returns the exit code of [body], or 1 when initialization fails
    /// or [body] throws.
    let run (desc: Core.InitDesc) (body: unit -> int) : int =
        match Core.init desc with
        | Error error ->
            Console.Error.WriteLine($"raven: Core.init: {Error.toString error}")
            1
        | Ok () ->
            try
                try body ()
                with error ->
                    Console.Error.WriteLine($"raven: App.run: {error.Message}")
                    1
            finally
                Core.shutdown ()

    /// Runs frames until Raven stops, then returns the exit code. Blocks until
    /// the last window is closed or Core.quit is called. This is the plain
    /// loop; Host.run owns the Elmish loop.
    let runLoop () : int =
        while Core.waitFrame -1.0 do
            ()
        Core.getExitCode()

    /// Creates a hidden window, runs [body] with it, then destroys the window.
    /// Guard/creation failures return [Error]; body exceptions propagate
    /// after the window is destroyed. Raven must already be initialized and
    /// the call must run on the UI thread.
    let tryWithWindow (body: Window -> 'T) : Result<'T, RavenError> =
        if not (Runtime.isSessionActive ()) then
            Result.Error (Error.notInitialized "App.tryWithWindow")
        elif not (Runtime.isUiThread ()) then
            Result.Error (Error.wrongThread "App.tryWithWindow")
        else
            match Window.create "app.withWindow" 320 200 WindowFlags.Hidden with
            | Error error -> Result.Error error
            | Ok window ->
                try Ok (body window)
                finally Window.destroy window

    /// Creates a hidden window, runs [body] with it, then destroys the window
    /// and returns the result of [body]. Raven must already be initialized;
    /// intended for tests that need a window outside a run loop. A creation
    /// or guard failure raises InvalidOperationException; body exceptions
    /// propagate after the window is destroyed.
    let withWindow (body: Window -> 'T) : 'T =
        match tryWithWindow body with
        | Ok result -> result
        | Error error ->
            raise (InvalidOperationException(
                $"Raven could not create a window for App.withWindow: {Error.toString error}"))
