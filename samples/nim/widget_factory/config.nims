# Widget factory example: find the Nim package of Raven, and the library in
# RAVEN_LIB_DIR (linked, and found again when it runs).
#
# RAVEN_DIR is the Raven checkout; it defaults to the sibling "Raven" folder.
import std/os

let ravenDir = getEnv("RAVEN_DIR", thisDir() / ".." / ".." / ".." / "Raven")
switch("path", ravenDir / "bindings" / "nim" / "src")

let libDir = getEnv("RAVEN_LIB_DIR")
if libDir.len > 0:
  switch("passL", "-L" & libDir)
  when not defined(windows):
    switch("passL", "-Wl,-rpath," & libDir)
