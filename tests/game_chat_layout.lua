local source = GAME_CHAT_SOURCE
if not source then
	local file = assert(io.open("gamedata\\scripts\\chernobyl_relay_chat.script", "rb"))
	source = file:read("*a")
	file:close()
end

local start = assert(source:find("function ChatBox:UpdateMessages()", 1, true))
local nextFunction = assert(source:find("function ChatBox:Send()", start, true))
local updateMessages = source:sub(start, nextFunction - 1)
ChatBox = {}
messageLog = {}
assert((loadstring or load)(updateMessages))()

function vector2()
	return {
		set = function(self, x, y)
			self.x, self.y = x, y
			return self
		end
	}
end

local function widget(x, y, width, height, kind)
	local result = {pos = {x = x, y = y}, width = width, height = height, kind = kind}
	function result:GetWndPos() return self.pos end
	function result:SetWndPos(pos) self.pos = pos end
	function result:GetWidth() return self.width end
	function result:GetHeight() return self.height end
	function result:SetWndSize(size) self.width, self.height = size.x, size.y end
	function result:TextControl() return self end
	function result:SetText(value) self.value = value end
	function result:AdjustHeightToText()
		self.height = self.kind == "title" and 22 or (self.value == "long" and 65 or 20)
	end
	function result:InitTexture(value) self.texture = value end
	return result
end

local xml = {}
function xml:InitStatic(path, parent)
	if path == "message" then return widget(0, 0, 1024, 49, "message") end
	if path == "message:icon" then
		parent.icon = widget(20, 5, 41, 29, "icon")
		return parent.icon
	end
	if path == "message:title" then
		parent.title = widget(66, 5, 958, 29, "title")
		return parent.title
	end
	if path == "message:message_text" then
		parent.body = widget(66, 28, 958, 29, "body")
		return parent.body
	end
	error("Unexpected widget: " .. path)
end

local chat = {xml = xml, editBox = widget(20, 718, 984, 30, "input"), messages = {}, detached = 0}
function chat:DetachChild(child) self.detached = self.detached + 1 end

ChatBox.UpdateMessages(chat)
assert(#chat.messages == 0)
messageLog = {
	{title = "first", text = "short", icon = "a"},
	{title = "second", text = "long", icon = "b"},
	{title = "third", text = "short", icon = "c"}
}
ChatBox.UpdateMessages(chat)
assert(#chat.messages == 3)
local newest, middle, oldest = chat.messages[1], chat.messages[2], chat.messages[3]
assert(newest.title.value == "third" and middle.title.value == "second" and oldest.title.value == "first")
assert(newest.icon.texture == "c" and middle.icon.texture == "b" and oldest.icon.texture == "a")
for _, row in ipairs(chat.messages) do
	assert(row.width == 1024)
	assert(row.body.pos.y >= row.title.pos.y + row.title.height + 4)
	assert(row.height >= row.body.pos.y + row.body.height + 4)
end
assert(middle.height > newest.height)
assert(newest.pos.y + newest.height == chat.editBox.pos.y)
assert(middle.pos.y + middle.height == newest.pos.y)
assert(oldest.pos.y + oldest.height == middle.pos.y)
ChatBox.UpdateMessages(chat)
assert(chat.detached == 3 and #chat.messages == 3)
print("Game chat layout tests passed.")
