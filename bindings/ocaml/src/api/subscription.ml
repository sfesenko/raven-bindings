type t = {
  disposed : bool Atomic.t;
  cleanup : unit -> unit;
}

let create cleanup = { disposed = Atomic.make false; cleanup }

let dispose subscription =
  if Atomic.compare_and_set subscription.disposed false true then
    subscription.cleanup ()

let is_disposed subscription = Atomic.get subscription.disposed
