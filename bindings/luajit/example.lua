-- A window described in XML, driven from Lua.
--
--   RAVEN_LIBRARY=/path/to/libraven.so luajit example.lua
--
-- `luajit example.lua --test` runs without a window system and without a GPU,
-- clicks its own button and checks what happened.
local raven = require("raven")

local XML = [[
<Window Title="Raven from Lua" Width="360" Height="200">
    <VBox Spacing="10" Slot.Padding="16">
        <Label Name="title" Text="Hello from Lua" TextSize="20"/>
        <TextInput Name="name" Placeholder="Your name"/>
        <HBox Spacing="8">
            <Button Name="greet" Text="Greet" Style="Primary" OnClicked="greet" Slot.Fill="1"/>
            <Button Text="Quit" OnClicked="quit"/>
        </HBox>
    </VBox>
</Window>]]

local test = arg and arg[1] == "--test"
local app = raven.init({
	backend = test and "null" or "vulkan",
	headless = test,
	app_name = "Raven from Lua",
})

local window = app:window(XML)
local title = assert(window:find("title"))
local name = assert(window:find("name"))
local clicks = 0

app:on("greet", function()
	clicks = clicks + 1
	local who = name.text
	title.text = "Hello, " .. (who ~= "" and who or "you") .. "!"
end)
app:on("quit", function() app:quit(0) end)

if not test then
	app:run()
	return
end

local raw = raven.raw
raw.Rdraw_frame()
name.text = "Zoé"
local button = assert(window:find("greet"))
local rect = button.rect
raw.Rwindow_inject_mouse_move(window.id, rect.x + rect.width / 2, rect.y + rect.height / 2)
raw.Rwindow_inject_mouse_button(window.id, raw.R_MOUSE_LEFT, 1)
raw.Rwindow_inject_mouse_button(window.id, raw.R_MOUSE_LEFT, 0)
assert(clicks == 1, "the greet action did not run")
assert(title.text == "Hello, Zoé!", title.text)
assert(name.text == "Zoé", name.text)
app:quit(0)
app:shutdown()
print("lua binding: ok")
