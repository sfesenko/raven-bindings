local Calc = {}
Calc.__index = Calc

Calc.xml = [[
<Window Title="Zalc v1.2.5" Width="290" Height="180" Resizable="false">
    <VBox Spacing="6" Slot.Padding="16">
        <TextInput Name="display" Text="0" ReadOnly="true" Height="30"/>
        <Grid Columns="1,1,1,1,1" Rows="1,1,1,1" Spacing="3" Slot.Fill="1">
            <Button Name="7" Text="7" OnClicked="key" Slot.Row="0" Slot.Column="0"/>
            <Button Name="8" Text="8" OnClicked="key" Slot.Row="0" Slot.Column="1"/>
            <Button Name="9" Text="9" OnClicked="key" Slot.Row="0" Slot.Column="2"/>
            <Button Name="/" Text="/" OnClicked="key" Slot.Row="0" Slot.Column="3"/>
            <Button Name="AC" Text="AC" OnClicked="key" Slot.Row="0" Slot.Column="4" Slot.RowSpan="2"/>
            <Button Name="4" Text="4" OnClicked="key" Slot.Row="1" Slot.Column="0"/>
            <Button Name="5" Text="5" OnClicked="key" Slot.Row="1" Slot.Column="1"/>
            <Button Name="6" Text="6" OnClicked="key" Slot.Row="1" Slot.Column="2"/>
            <Button Name="*" Text="*" OnClicked="key" Slot.Row="1" Slot.Column="3"/>
            <Button Name="1" Text="1" OnClicked="key" Slot.Row="2" Slot.Column="0"/>
            <Button Name="2" Text="2" OnClicked="key" Slot.Row="2" Slot.Column="1"/>
            <Button Name="3" Text="3" OnClicked="key" Slot.Row="2" Slot.Column="2"/>
            <Button Name="-" Text="-" OnClicked="key" Slot.Row="2" Slot.Column="3"/>
            <Button Name="=" Text="=" Style="Primary" OnClicked="key" Slot.Row="2" Slot.Column="4" Slot.RowSpan="2"/>
            <Button Name="0" Text="0" OnClicked="key" Slot.Row="3" Slot.Column="0"/>
            <Button Name="." Text="." OnClicked="key" Slot.Row="3" Slot.Column="1"/>
            <Button Name="+" Text="+" OnClicked="key" Slot.Row="3" Slot.Column="3"/>
        </Grid>
    </VBox>
</Window>]]

local ops = {
	["+"] = function(a, b) return a + b end,
	["-"] = function(a, b) return a - b end,
	["*"] = function(a, b) return a * b end,
	["/"] = function(a, b)
		if b == 0 then return a == 0 and "nan" or "inf" end
		return a / b
	end,
}

local function fmt(n)
	return string.format("%.12f", n):gsub("0+$", ""):gsub("%.$", "")
end

function Calc.new()
	return setmetatable({ display = "0", acc = nil, op = nil, fresh = true, dot = false }, Calc)
end

function Calc:digit(d)
	if self.fresh or self.display == "0" then
		self.display = ""
		self.fresh = false
	end
	self.display = self.display .. d
end

function Calc:point()
	if self.fresh then
		self.display = "0."
		self.fresh = false
	elseif not self.dot then
		self.display = self.display .. "."
	end
	self.dot = true
end

function Calc:operate(o)
	if self.acc ~= nil and self.op ~= nil and not self.fresh then self:equals() end
	self.acc = tonumber(self.display)
	self.op = o
	self.fresh = true
	self.dot = false
end

function Calc:equals()
	if self.acc == nil or self.op == nil then return end
	local result = ops[self.op](self.acc, tonumber(self.display))
	self.display = type(result) == "string" and result or fmt(result)
	self.acc = nil
	self.op = nil
	self.fresh = true
	self.dot = false
end

function Calc:clear()
	self.display = "0"
	self.acc = nil
	self.op = nil
	self.fresh = true
	self.dot = false
end

function Calc:press(key)
	if #key == 1 and key >= "0" and key <= "9" then self:digit(key)
	elseif key == "." then self:point()
	elseif key == "=" then self:equals()
	elseif key == "AC" then self:clear()
	else self:operate(key) end
end

local function run()
	local raven = require("raven")
	local app = raven.init({ app_name = "Zalc" })
	local window = app:window(Calc.xml)
	local display = window:find("display")
	local calc = Calc.new()
	app:on("key", function(sender)
		calc:press(sender.name)
		display.text = calc.display
	end)
	window:show()
	app:run()
end

if select("#", ...) == 0 then run() end

return Calc
