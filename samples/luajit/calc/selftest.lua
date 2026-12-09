-- Headless arithmetic checks for calc.lua; no window system or GPU needed.
local Calc = require("calc")

local c = Calc.new()

c:press("7")
c:press("+")
c:press("3")
c:press("=")
assert(c.display == "10", "7+3 = " .. c.display)

c:press("AC")
c:press("8")
c:press("*")
c:press("9")
c:press("=")
assert(c.display == "72", "8*9 = " .. c.display)

c:press("AC")
c:press("1")
c:press("/")
c:press("0")
c:press("=")
assert(c.display == "inf", "1/0 = " .. c.display)

c:press("AC")
c:press("1")
c:press(".")
c:press("5")
c:press("+")
c:press("2")
c:press("=")
assert(c.display == "3.5", "1.5+2 = " .. c.display)

c:press("AC")
c:press("9")
c:press("-")
c:press("4")
c:press("=")
assert(c.display == "5", "9-4 = " .. c.display)

print("calc: ok")
