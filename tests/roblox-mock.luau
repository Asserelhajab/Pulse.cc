--!nonstrict
-- Behavioral test doubles only. This does not emulate Roblox rendering or layout.
local Mock = { warnings = {}, tweens = {}, instances = {}, connections = {}, json = {} }
local nativeTypeof = typeof
local function typeof(value)
	return type(value) == "table" and rawget(value, "_type") or nativeTypeof(value)
end
local function warn(message) table.insert(Mock.warnings, tostring(message)) end

local function event()
	local signal = { _listeners = {} }
	function signal:Connect(callback)
		local connection = { Connected = true, _type = "RBXScriptConnection" }
		function connection:Disconnect() self.Connected = false signal._listeners[self] = nil end
		signal._listeners[connection] = callback
		table.insert(Mock.connections, connection)
		return connection
	end
	function signal:Fire(...)
		local snapshot = {}
		for connection, callback in pairs(self._listeners) do table.insert(snapshot, { connection, callback }) end
		-- Roblox signals connect in creation order; emulate that property.
		table.sort(snapshot, function(a, b) return table.find(Mock.connections, a[1]) < table.find(Mock.connections, b[1]) end)
		for _, pair in ipairs(snapshot) do if pair[1].Connected then pair[2](...) end end
	end
	return signal
end

local vecMethods = {}
vecMethods.__index = vecMethods
local function vec(x, y) return setmetatable({ X = x or 0, Y = y or 0, _type = "Vector2" }, vecMethods) end
function vecMethods.__add(a, b) return vec(a.X + b.X, a.Y + b.Y) end
function vecMethods.__sub(a, b) return vec(a.X - b.X, a.Y - b.Y) end
function vecMethods.__div(a, b) return vec(a.X / b, a.Y / b) end
local Vector2 = { new = vec }
local UDim = { new = function(s, o) return { Scale = s, Offset = o, _type = "UDim" } end }
local UDim2 = {}
function UDim2.new(xs, xo, ys, yo) return { X = UDim.new(xs or 0, xo or 0), Y = UDim.new(ys or 0, yo or 0), _type = "UDim2" } end
function UDim2.fromOffset(x, y) return UDim2.new(0, x, 0, y) end
function UDim2.fromScale(x, y) return UDim2.new(x, 0, y, 0) end
local Color3 = {}
function Color3.new(r, g, b) return { R = r, G = g, B = b, _type = "Color3" } end
function Color3.fromRGB(r, g, b) return Color3.new(r / 255, g / 255, b / 255) end
local Enum = setmetatable({}, { __index = function(self, group)
	local enumType = { Name = group }
	local values = {}
	local typeTable = setmetatable(enumType, { __index = function(_, name)
		if values[name] then return values[name] end
		if group == "KeyCode" and not table.find({"Unknown", "Insert", "RightShift", "K", "J", "L", "F1", "Escape", "Left", "Right", "DPadLeft", "DPadRight"}, name) then error("Unknown KeyCode") end
		local value = { Name = name, EnumType = enumType, _type = "EnumItem" }
		values[name] = value
		return value
	end })
	rawset(self, group, typeTable)
	return typeTable
end })
local TweenInfo = { new = function(duration) return { Duration = duration } end }

local methods = {}
local eventNames = { Activated=true, MouseEnter=true, MouseLeave=true, InputBegan=true, InputEnded=true, FocusLost=true, Destroying=true }
local instanceMt = {}
function instanceMt.__index(self, key)
	if methods[key] then return methods[key] end
	local properties = rawget(self, "_props")
	if properties[key] ~= nil then return properties[key] end
	if eventNames[key] then
		local signals = rawget(self, "_events")
		if not signals[key] then signals[key] = event() end
		return signals[key]
	end
	for _, child in ipairs(rawget(self, "_children")) do if child.Name == key then return child end end
	return nil
end
function instanceMt.__newindex(self, key, value)
	if key:sub(1, 1) == "_" then rawset(self, key, value) return end
	local properties = rawget(self, "_props")
	local old = properties[key]
	if key == "Parent" and old ~= value then
		if old then
			local index = table.find(old._children, self)
			if index then table.remove(old._children, index) end
		end
		if value then table.insert(value._children, self) end
	end
	properties[key] = value
	local changed = rawget(self, "_changed")[key]
	if old ~= value and changed then changed:Fire() end
end
local Instance = {}
function Instance.new(className)
	local object = setmetatable({
		_type = "Instance", _children = {}, _events = {}, _changed = {}, _destroyed = false,
		_props = { ClassName = className, Name = className, Enabled = true, Visible = true,
			AbsolutePosition = vec(180, 100), AbsoluteSize = vec(280, 32), ViewportSize = vec(1280, 720), Size = 0 },
	}, instanceMt)
	table.insert(Mock.instances, object)
	return object
end
function methods:IsA(name) return self.ClassName == name end
function methods:GetChildren() return table.clone(self._children) end
function methods:FindFirstChild(name)
	for _, child in ipairs(self._children) do if child.Name == name then return child end end
	return nil
end
function methods:WaitForChild(name) return assert(self:FindFirstChild(name), "Missing mock child " .. name) end
function methods:IsDescendantOf(parent)
	local current = self.Parent
	while current do if current == parent then return true end current = current.Parent end
	return false
end
function methods:GetPropertyChangedSignal(name)
	if not self._changed[name] then self._changed[name] = event() end
	return self._changed[name]
end
function methods:Destroy()
	if self._destroyed then return end
	self._destroyed = true
	self.Destroying:Fire()
	for _, child in ipairs(self:GetChildren()) do child:Destroy() end
	for _, signals in ipairs({ self._events, self._changed }) do
		for _, signal in pairs(signals) do for connection in pairs(signal._listeners) do connection:Disconnect() end end
	end
	self.Parent = nil
end

local input = { InputBegan = event(), InputChanged = event(), InputEnded = event(), WindowFocusReleased = event(), TouchEnabled = false }
function input:GetFocusedTextBox() return self._focus end
function methods:CaptureFocus() input._focus = self end
function methods:ReleaseFocus()
	if input._focus == self then input._focus = nil self.FocusLost:Fire(false) end
end
local workspace = Instance.new("Workspace")
workspace.CurrentCamera = Instance.new("Camera")
local playerGui = Instance.new("PlayerGui")
playerGui.Name = "PlayerGui"
local player = Instance.new("Player")
player.DisplayName = "Tester"
playerGui.Parent = player
local services = {
	Players = { LocalPlayer = player }, UserInputService = input, Lighting = Instance.new("Lighting"),
	RunService = { IsClient = function() return true end }, GuiService = { GetGuiInset = function() return vec(0, 36), vec(0, 0) end },
	ReplicatedStorage = Instance.new("ReplicatedStorage"), TweenService = {}, HttpService = {},
}
local guid = 0
function services.HttpService:GenerateGUID() guid += 1 return "test-guid-" .. guid end
function services.HttpService:JSONEncode(value)
	-- Keep this boundary explicit: JSON syntax is not being tested by this double.
	local key = "mock-json-" .. tostring(#Mock.json + 1)
	table.insert(Mock.json, key)
	Mock.json[key] = value
	return key
end
function services.HttpService:JSONDecode(key) return assert(Mock.json[key], "Invalid JSON") end
function services.TweenService:Create(target, info, values)
	local tween = { Completed = event(), _cancelled = false, _playing = false, Target = target, Values = values }
	function tween:Play() self._playing = true end
	function tween:Cancel() self._cancelled = true self.Completed:Fire(Enum.PlaybackState.Cancelled) end
	function tween:Finish()
		if not self._cancelled then
			for key, value in pairs(values) do target[key] = value end
			self.Completed:Fire(Enum.PlaybackState.Completed)
		end
	end
	table.insert(Mock.tweens, tween)
	return tween
end
local game = { GetService = function(_, name) return assert(services[name], "Unknown mock service " .. name) end }
function Mock.finishTweens()
	for _, tween in ipairs(table.clone(Mock.tweens)) do tween:Finish() end
end
function Mock.liveConnections()
	local count = 0
	for _, connection in ipairs(Mock.connections) do if connection.Connected then count += 1 end end
	return count
end
function Mock.input(key, position, inputType)
	return { KeyCode = key or Enum.KeyCode.Unknown, UserInputType = inputType or Enum.UserInputType.Keyboard, Position = position or vec(200, 150) }
end
function Mock.child(parent, name)
	local found = parent:FindFirstChild(name)
	if found then return found end
	for _, child in ipairs(parent:GetChildren()) do local result = Mock.child(child, name) if result then return result end end
	return nil
end
