--!nonstrict
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Util = require(script.Parent.Util)
local Signal = require(script.Parent.Signal)
local Theme = require(script.Parent.Theme)
local Blur = require(script.Parent.Blur)
local Controls = require(script.Parent.Controls)
local Logo = require(script.Parent.Logo)
local Window, Tab, Section = {}, {}, {}
Window.__index, Tab.__index, Section.__index = Window, Tab, Section

local function alive(self)
	assert(not self._dead, "Window is destroyed")
end

local function keyCode(key)
	assert(typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode and key ~= Enum.KeyCode.Unknown,
		"ToggleKey must be a non-Unknown Enum.KeyCode")
	return key
end

local function paintLogo(parent, mask, x, y, color, maid)
	local frame = Util.new("Frame", parent, {
		Name = "Logo", BackgroundTransparency = 1,
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(120, 98),
	})
	local runs = {}
	for _, row in ipairs(mask) do
		local run = Util.new("Frame", frame, {
			Name = "Ink", BorderSizePixel = 0, Position = UDim2.fromOffset(row[1], row[2]),
			Size = UDim2.fromOffset(row[3], 1), BackgroundColor3 = color,
			BackgroundTransparency = row[4] and 1 - math.min(1, row[4] / 3) or 0,
		})
		table.insert(runs, run)
	end
	return function(tint) for _, run in ipairs(runs) do run.BackgroundColor3 = tint end end
end

function Window:_bindTheme(callback)
	self._themeListeners[callback] = true
	callback(self._theme)
	return function() self._themeListeners[callback] = nil end
end

function Window:_closePopup()
	if self._popup then self._popup:_close() end
end

function Window:_cancelCapture()
	local handle = self._capturing
	self._capturing = nil
	if handle and not handle._dead then handle._capturing = false handle:_paint() end
end

function Window:_stopDrag()
	self._drag, self._dragOwner = nil, nil
end

function Window:_clearInput()
	self:_stopDrag()
	self:_closePopup()
	self:_cancelCapture()
	local focused = UIS:GetFocusedTextBox()
	if focused and focused:IsDescendantOf(self.Gui) then focused:ReleaseFocus() end
end

function Window:_startDrag(owner, input, callback)
	if self._dead or not self._open or not Util.pointer(input) then return end
	self:_stopDrag()
	self:_closePopup()
	self._dragOwner = owner
	self._drag = { input = input, touch = input.UserInputType == Enum.UserInputType.Touch, callback = callback }
	callback(input.Position)
end

function Window:_canUse(tab)
	return not self._dead and self._open and self.Gui.Enabled and self._selected == tab and not tab._dead
end

function Window:_viewport()
	return workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
end

function Window:_resize()
	if self._dead then return end
	self:_closePopup()
	local vp = self:_viewport()
	if vp.X <= 0 or vp.Y <= 0 then return end
	local inset = GuiService:GetGuiInset()
	local side, top = 12, math.max(12, inset.Y + 8)
	local scale = math.max(0.05, math.min(self._userScale, (vp.X - side * 2) / 838, (vp.Y - top - 12) / 535))
	self._scale.Scale = scale
	local halfX, halfY = 419 * scale, 267.5 * scale
	local point = self._position or Vector2.new(vp.X / 2, (vp.Y + top - 12) / 2)
	local x = math.clamp(point.X, halfX + side, math.max(halfX + side, vp.X - halfX - side))
	local y = math.clamp(point.Y, halfY + top, math.max(halfY + top, vp.Y - halfY - 12))
	self._body.Position = UDim2.fromOffset(x, y)
	if self._position then self._position = Vector2.new(x, y) end
	self._reopen.Position = UDim2.new(1, -60, 0, top + 8)
end

function Window:_positionPopup(handle, desiredHeight)
	local scale = self._scale.Scale
	local relative = (handle._popupAnchor.AbsolutePosition - self._body.AbsolutePosition) / scale
	local size = handle._popupAnchor.AbsoluteSize / scale
	local width = math.clamp(size.X, 80, 814)
	local below, above = 535 - relative.Y - size.Y - 10, relative.Y - 10
	local height = math.min(desiredHeight, math.max(below, above))
	local y = below >= height and relative.Y + size.Y + 3 or relative.Y - height - 3
	handle._popup.Size = UDim2.fromOffset(width, math.max(30, height))
	handle._popup.Position = UDim2.fromOffset(math.clamp(relative.X, 8, 830 - width), math.clamp(y, 8, 527 - math.max(30, height)))
end

function Window.new(options)
	assert(type(options) == "table", "Window options must be a table")
	local title = options.Title or "PHO"
	Util.string(title, "Title")
	local subtitle = options.Subtitle or "Reusable interface"
	assert(type(subtitle) == "string", "Subtitle must be a string")
	local theme = Theme.resolve(options.Theme)
	local duration = options.AnimationDuration == nil and 0.18 or Util.number(options.AnimationDuration, "AnimationDuration", 0, 5)
	local scale = options.Scale == nil and 1 or Util.number(options.Scale, "Scale", 0.25, 2)
	local hotkey = options.ToggleKey == nil and Enum.KeyCode.Insert or keyCode(options.ToggleKey)
	for _, key in ipairs({ "Visible", "ReopenButton", "ReducedMotion" }) do
		assert(options[key] == nil or type(options[key]) == "boolean", key .. " must be boolean")
	end
	local blurOptions = options.Blur or {}
	assert(type(blurOptions) == "table", "Blur must be a table")
	assert(blurOptions.Enabled == nil or type(blurOptions.Enabled) == "boolean", "Blur.Enabled must be boolean")
	local blurSize = blurOptions.Size == nil and 18 or Util.number(blurOptions.Size, "Blur.Size", 0, 56)
	local player = Players.LocalPlayer
	assert(player, "PHO requires Players.LocalPlayer")
	local parent = options.Parent or player:WaitForChild("PlayerGui")
	assert(typeof(parent) == "Instance" and parent:IsA("PlayerGui"), "Parent must be a PlayerGui")
	local order = options.DisplayOrder == nil and 30 or Util.number(options.DisplayOrder, "DisplayOrder", -100000, 100000)
	assert(order % 1 == 0, "DisplayOrder must be an integer")
	local self = setmetatable({
		_dead = false, _open = options.Visible ~= false, _theme = theme,
		_duration = duration, _reducedMotion = options.ReducedMotion == true,
		_userScale = scale, _toggleKey = hotkey, _themeListeners = {}, _tabs = {}, _tabIds = {},
		_values = {}, _controls = {}, _handles = {}, _maid = Util.janitor(), _generation = 0,
		Changed = Signal.new(), VisibilityChanged = Signal.new(), Destroyed = Signal.new(),
	}, Window)
	self.Gui = Util.new("ScreenGui", parent, {
		Name = "PHO_" .. HttpService:GenerateGUID(false), DisplayOrder = order,
		IgnoreGuiInset = true, ScreenInsets = Enum.ScreenInsets.None,
		ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	self._maid:Add(self.Gui)
	self._maid:Add(self.Changed)
	self._maid:Add(self.VisibilityChanged)
	self._maid:Add(self.Destroyed)
	local body = Util.new("CanvasGroup", self.Gui, {
		Name = "Window", Size = UDim2.fromOffset(838, 535), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = theme.Background,
		BorderSizePixel = 0, GroupTransparency = 1, Visible = self._open, Active = true,
		Interactable = self._open, ClipsDescendants = true, ZIndex = 2,
	})
	self._body = body
	Util.corner(body, 10)
	local bodyEdge = Util.stroke(body, theme.Border)
	self._scale = Util.new("UIScale", body, { Scale = 1 })
	local sidebar = Util.new("Frame", body, {
		Name = "Sidebar", Size = UDim2.fromOffset(161, 535), BackgroundColor3 = theme.Surface, BorderSizePixel = 0,
	})
	local divider = Util.new("Frame", sidebar, {
		Name = "Divider", Position = UDim2.fromOffset(160, 0), Size = UDim2.fromOffset(1, 535), BorderSizePixel = 0,
	})
	local tintLogo = paintLogo(sidebar, Logo["#logo_two"], 36, -7, theme.Accent)
	local titleLabel = Util.label(sidebar, title, { Position = UDim2.fromOffset(17, 74), Size = UDim2.fromOffset(129, 25), TextSize = 20 })
	local subLabel = Util.label(sidebar, subtitle, { Position = UDim2.fromOffset(17, 101), Size = UDim2.fromOffset(129, 20), TextSize = 11 })
	local tabList = Util.new("ScrollingFrame", sidebar, {
		Name = "Tabs", Position = UDim2.fromOffset(12, 137), Size = UDim2.fromOffset(137, 320),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
	})
	Util.new("UIListLayout", tabList, { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder })
	self._tabList = tabList
	local profile = Util.new("Frame", sidebar, { Position = UDim2.fromOffset(9, 477), Size = UDim2.fromOffset(143, 45), BorderSizePixel = 0 })
	Util.corner(profile, 5)
	local profileName = Util.label(profile, player.DisplayName, { Position = UDim2.fromOffset(10, 4), Size = UDim2.fromOffset(125, 20), TextSize = 12 })
	local version = Util.label(profile, "PHO UI · 1.0.0", { Position = UDim2.fromOffset(10, 24), Size = UDim2.fromOffset(125, 17), TextSize = 10 })
	self._pageTitle = Util.label(body, "Create a tab to begin", { Position = UDim2.fromOffset(180, 17), Size = UDim2.fromOffset(565, 28), TextSize = 18 })
	self._close = Util.button(body, "×", { Position = UDim2.fromOffset(797, 14), Size = UDim2.fromOffset(25, 28), TextSize = 24, ZIndex = 12 })
	self._reopen = Util.button(self.Gui, "P", { Name = "Reopen", Size = UDim2.fromOffset(44, 44), TextSize = 22, BackgroundTransparency = 0, ZIndex = 10, Visible = not self._open and options.ReopenButton ~= false })
	self._showReopen = options.ReopenButton ~= false
	Util.corner(self._reopen, 8)
	local reopenEdge = Util.stroke(self._reopen, theme.Border)
	self._overlay = Util.new("Frame", body, { Name = "Overlay", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 50 })
	self:_bindTheme(function(t)
		body.BackgroundColor3 = t.Background bodyEdge.Color = t.Border
		sidebar.BackgroundColor3 = t.Surface divider.BackgroundColor3 = t.Border
		tintLogo(t.Accent)
		titleLabel.TextColor3 = t.Text subLabel.TextColor3 = t.Muted
		profile.BackgroundColor3 = t.Raised profileName.TextColor3 = t.Text version.TextColor3 = t.Muted
		self._pageTitle.TextColor3 = t.Text self._close.TextColor3 = t.Muted
		self._reopen.BackgroundColor3 = t.Surface self._reopen.TextColor3 = t.Accent reopenEdge.Color = t.Border
		tabList.ScrollBarImageColor3 = t.Accent
	end)
	self._blur = Blur.new({ Enabled = blurOptions.Enabled ~= false, Size = blurSize }, self._reducedMotion and 0 or duration)
	self._maid:Add(self._blur)
	self._maid:Add(self._close.Activated:Connect(function() self:Hide() end))
	self._maid:Add(self._reopen.Activated:Connect(function() self:Show() end))
	local dragHit = Util.button(body, "", { Name = "DragHandle", Position = UDim2.fromOffset(163, 0), Size = UDim2.fromOffset(620, 13), ZIndex = 11, Selectable = false })
	self._maid:Add(dragHit.InputBegan:Connect(function(input)
		if not Util.pointer(input) then return end
		local start, point = input.Position, self._body.AbsolutePosition + self._body.AbsoluteSize / 2
		self:_startDrag(self, input, function(pos)
			self._position = point + Vector2.new(pos.X - start.X, pos.Y - start.Y)
			self:_resize()
		end)
	end))
	self._maid:Add(UIS.InputChanged:Connect(function(input)
		local drag = self._drag
		if drag and ((drag.touch and input == drag.input) or (not drag.touch and input.UserInputType == Enum.UserInputType.MouseMovement)) then drag.callback(input.Position) end
	end))
	self._maid:Add(UIS.InputEnded:Connect(function(input)
		local drag = self._drag
		if drag and (input == drag.input or (not drag.touch and input.UserInputType == Enum.UserInputType.MouseButton1)) then self:_stopDrag() end
	end))
	self._maid:Add(UIS.WindowFocusReleased:Connect(function() self:_clearInput() end))
	self._maid:Add(UIS.InputBegan:Connect(function(input, processed)
		self._consumedInput = nil
		if self._capturing then
			if input.KeyCode ~= Enum.KeyCode.Unknown and not processed and not UIS:GetFocusedTextBox() then
				local handle = self._capturing
				self._consumedInput = input
				self:_cancelCapture()
				if input.KeyCode ~= Enum.KeyCode.Escape then handle:SetValue(input.KeyCode) end
			end
			return
		end
		if input.KeyCode == Enum.KeyCode.Escape and self._popup then self:_closePopup() return end
		if not processed and not UIS:GetFocusedTextBox() and input.KeyCode == self._toggleKey then
			self._consumedInput = input
			self:Toggle()
		end
		if self._popup and Util.pointer(input) and not Util.inside(self._popup._popup, input.Position) and not Util.inside(self._popup._popupAnchor, input.Position) then self:_closePopup() end
	end))
	local viewportConnection
	local function watchCamera()
		if viewportConnection then viewportConnection:Disconnect() end
		local camera = workspace.CurrentCamera
		viewportConnection = camera and camera:GetPropertyChangedSignal("ViewportSize"):Connect(function() self:_stopDrag() self:_resize() end)
		self:_resize()
	end
	self._maid:Add(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera))
	self._maid:Add(function() if viewportConnection then viewportConnection:Disconnect() end end)
	self._maid:Add(self.Gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not self.Gui.Enabled then self:_clearInput() end
		self._blur:SetOpen(self._open and self.Gui.Enabled, true)
	end))
	self._maid:Add(self.Gui.Destroying:Connect(function() self:Destroy() end))
	watchCamera()
	self:_animateVisibility(true)
	return self
end

function Window:_animateVisibility(instant)
	self._generation += 1
	local generation = self._generation
	if self._fadeComplete then self._fadeComplete:Disconnect() self._fadeComplete = nil end
	if self._fade then self._fade:Cancel() self._fade = nil end
	self._body.Interactable = self._open
	self._reopen.Visible = not self._open and self._showReopen
	self._blur:SetOpen(self._open and self.Gui.Enabled, instant or self._reducedMotion)
	local target = self._open and 0 or 1
	if instant or self._duration == 0 or self._reducedMotion then
		self._body.GroupTransparency = target self._body.Visible = self._open
		return
	end
	self._body.Visible = true
	local tween = TweenService:Create(self._body, TweenInfo.new(self._duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = target })
	self._fade = tween
	self._fadeComplete = tween.Completed:Connect(function(status)
		if self._dead or self._generation ~= generation then return end
		if status == Enum.PlaybackState.Completed then self._body.Visible = self._open end
		if self._fadeComplete then self._fadeComplete:Disconnect() self._fadeComplete = nil end
		self._fade = nil
	end)
	tween:Play()
end

function Window:SetVisible(visible)
	alive(self)
	assert(type(visible) == "boolean", "Visible must be boolean")
	if visible then self.Gui.Enabled = true end
	if self._open == visible then return self end
	self:_clearInput()
	if self._dead then return self end
	self._open = visible
	self:_animateVisibility(false)
	self.VisibilityChanged:Fire(visible)
	return self
end

function Window:Show() return self:SetVisible(true) end
function Window:Hide() return self:SetVisible(false) end
function Window:Toggle() return self:SetVisible(not self._open) end
function Window:IsVisible() alive(self) return self._open and self.Gui.Enabled end
function Window:SetToggleKey(key) alive(self) self._toggleKey = keyCode(key) return self end
function Window:SetBlur(settings) alive(self) self._blur:Configure(settings) return self end
function Window:GetTheme() alive(self) return Util.copy(self._theme) end
function Window:GetValues() alive(self) return Util.copy(self._values) end
function Window:GetControl(id) alive(self) return self._controls[id] end

function Window:GetValue(id)
	alive(self)
	assert(self._controls[id], "Unknown control Id: " .. tostring(id))
	return self._values[id]
end

function Window:SetValue(id, value, silent)
	alive(self)
	assert(self._controls[id], "Unknown control Id: " .. tostring(id))
	self._controls[id]:SetValue(value, silent)
	return self
end

function Window:ApplyValues(values, silent)
	alive(self)
	assert(type(values) == "table", "Values must be a table")
	local prepared, ids = {}, {}
	for id, value in pairs(values) do
		local handle = self._controls[id]
		assert(handle, "Unknown control Id: " .. tostring(id))
		prepared[id] = handle._normalize(value)
		table.insert(ids, id)
	end
	table.sort(ids)
	local changed = {}
	for _, id in ipairs(ids) do
		local handle = self._controls[id]
		if handle._value ~= prepared[id] then
			handle:SetValue(prepared[id], true)
			table.insert(changed, handle)
		end
	end
	if not silent then
		for _, handle in ipairs(changed) do
			if self._dead then break end
			if not handle._dead then
				handle.Changed:Fire(handle._value)
				if not self._dead and not handle._dead then self.Changed:Fire(handle.Id, handle._value) end
			end
		end
	end
	return self
end

function Window:Reset(silent)
	alive(self)
	local defaults = {}
	for id, handle in pairs(self._controls) do defaults[id] = handle._default end
	return self:ApplyValues(defaults, silent)
end

function Window:ExportConfig()
	alive(self)
	local values = self:GetValues()
	for id, handle in pairs(self._controls) do
		if handle.Kind == "Keybind" then values[id] = values[id].Name end
	end
	return HttpService:JSONEncode({ Version = 1, Values = values })
end

function Window:ImportConfig(json, silent)
	alive(self)
	assert(type(json) == "string" and #json <= 65536, "Config must be a JSON string of at most 64 KiB")
	local ok, config = pcall(function() return HttpService:JSONDecode(json) end)
	assert(ok and type(config) == "table", "Invalid JSON config")
	assert(config.Version == 1, "Unsupported config Version")
	assert(type(config.Values) == "table", "Config.Values must be a table")
	local values = Util.copy(config.Values)
	for id, value in pairs(values) do
		local handle = self._controls[id]
		assert(handle, "Unknown control Id: " .. tostring(id))
		if handle.Kind == "Keybind" then
			assert(type(value) == "string", "Saved keybind must be a KeyCode name")
			local valid, key = pcall(function() return Enum.KeyCode[value] end)
			assert(valid and key, "Unknown saved KeyCode: " .. tostring(value))
			values[id] = key
		end
	end
	return self:ApplyValues(values, silent)
end

function Window:SetTheme(overrides)
	alive(self)
	self._theme = Theme.resolve(overrides, self._theme)
	local callbacks = {}
	for callback in pairs(self._themeListeners) do table.insert(callbacks, callback) end
	for _, callback in ipairs(callbacks) do if self._themeListeners[callback] then callback(self._theme) end end
	return self
end

function Window:SetScale(scale)
	alive(self)
	self._userScale = Util.number(scale, "Scale", 0.25, 2)
	self:_resize()
	return self
end

function Window:SetReducedMotion(enabled)
	alive(self)
	assert(type(enabled) == "boolean", "ReducedMotion must be boolean")
	self._reducedMotion = enabled
	self._blur:SetDuration(enabled and 0 or self._duration)
	self:_animateVisibility(true)
	return self
end

function Window:Center()
	alive(self)
	self._position = nil
	self:_resize()
	return self
end

function Window:AddTab(options)
	alive(self)
	options = options or {}
	assert(type(options) == "table", "Tab options must be a table")
	local name = Util.string(options.Name, "Tab.Name")
	local id = Util.string(options.Id or name, "Tab.Id")
	assert(not self._tabIds[id], "Duplicate tab Id: " .. id)
	local tab = setmetatable({ Id = id, Name = name, _window = self, _maid = Util.janitor(), _sections = {}, _dead = false }, Tab)
	local hit = Util.button(self._tabList, name, { Size = UDim2.new(1, -3, 0, 33), BackgroundTransparency = 0, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = #self._tabs + 1 })
	Util.new("UIPadding", hit, { PaddingLeft = UDim.new(0, 12) })
	Util.corner(hit, 5)
	tab._maid:Add(hit)
	local stripe = Util.new("Frame", hit, { Position = UDim2.fromOffset(0, 6), Size = UDim2.fromOffset(2, 21), BorderSizePixel = 0 })
	local scroll = Util.new("ScrollingFrame", self._body, {
		Name = "Tab_" .. id, Position = UDim2.fromOffset(179, 60), Size = UDim2.fromOffset(643, 461),
		Visible = false, BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
	})
	tab._maid:Add(scroll)
	tab._scroll, tab._columns = scroll, {}
	for i = 1, 2 do
		local column = Util.new("Frame", scroll, {
			Name = "Column" .. i, Position = UDim2.new((i - 1) * 0.5, (i - 1) * 6, 0, 0),
			Size = UDim2.new(0.5, -12, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, BorderSizePixel = 0,
		})
		Util.new("UIListLayout", column, { Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder })
		tab._columns[i] = column
	end
	function tab:_paint(t)
		local selected = self._window._selected == self
		hit.BackgroundColor3 = selected and t.Raised or t.Surface
		hit.TextColor3 = selected and t.Text or t.Muted
		stripe.BackgroundColor3 = t.Accent stripe.Visible = selected
		scroll.ScrollBarImageColor3 = t.Accent
	end
	tab._maid:Add(self:_bindTheme(function(t) tab:_paint(t) end))
	tab._maid:Add(hit.Activated:Connect(function() tab:Select() end))
	self._tabIds[id] = tab
	table.insert(self._tabs, tab)
	if not self._selected then tab:Select() end
	return tab
end

function Window:SelectTab(id)
	alive(self)
	assert(self._tabIds[id], "Unknown tab Id: " .. tostring(id))
	self._tabIds[id]:Select()
	return self
end

function Tab:Select()
	assert(not self._dead and not self._window._dead, "Tab is destroyed")
	local window = self._window
	window:_clearInput()
	if self._dead or window._dead then return self end
	window._selected = self
	window._pageTitle.Text = self.Name
	for _, tab in ipairs(window._tabs) do tab._scroll.Visible = tab == self tab:_paint(window._theme) end
	return self
end

function Tab:AddSection(options)
	assert(not self._dead and not self._window._dead, "Tab is destroyed")
	options = options or {}
	assert(type(options) == "table", "Section options must be a table")
	local title = Util.string(options.Title, "Section.Title")
	local column = options.Column or 1
	assert(column == 1 or column == 2, "Section.Column must be 1 or 2")
	local section = setmetatable({
		_tab = self, _window = self._window, _maid = Util.janitor(), _handles = {}, _order = 0, _dead = false,
	}, Section)
	local frame = Util.new("Frame", self._columns[column], {
		Name = title, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0, LayoutOrder = #self._sections + 1,
	})
	section.Instance = frame
	section._maid:Add(frame)
	Util.corner(frame, 6)
	local edge = Util.stroke(frame, self._window._theme.Border)
	local caption = Util.label(frame, title, { Position = UDim2.fromOffset(13, 9), Size = UDim2.new(1, -26, 0, 23) })
	local divider = Util.new("Frame", frame, { Position = UDim2.fromOffset(13, 38), Size = UDim2.new(1, -26, 0, 1), BorderSizePixel = 0 })
	section._content = Util.new("Frame", frame, {
		Name = "Controls", Position = UDim2.fromOffset(13, 48), Size = UDim2.new(1, -26, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, BorderSizePixel = 0,
	})
	Util.new("UIListLayout", section._content, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
	Util.new("UIPadding", section._content, { PaddingBottom = UDim.new(0, 10) })
	section._maid:Add(self._window:_bindTheme(function(t)
		frame.BackgroundColor3 = t.Surface edge.Color = t.Border caption.TextColor3 = t.Muted divider.BackgroundColor3 = t.Border
	end))
	table.insert(self._sections, section)
	return section
end

for _, kind in ipairs({ "Toggle", "Slider", "Dropdown", "Textbox", "Button", "Label", "Keybind" }) do
	Section["Add" .. kind] = function(self, options) return Controls[kind](self, options) end
end

function Section:Destroy()
	if self._dead then return end
	self._dead = true
	local handles = {}
	for handle in pairs(self._handles) do table.insert(handles, handle) end
	for _, handle in ipairs(handles) do handle:Destroy() end
	self._maid:Destroy()
	local index = table.find(self._tab._sections, self)
	if index then table.remove(self._tab._sections, index) end
end

function Tab:Destroy()
	if self._dead then return end
	self._dead = true
	while #self._sections > 0 do self._sections[1]:Destroy() end
	self._maid:Destroy()
	local window = self._window
	window._tabIds[self.Id] = nil
	local index = table.find(window._tabs, self)
	if index then table.remove(window._tabs, index) end
	if window._selected == self then
		window._selected = nil
		if not window._dead then
			if window._tabs[1] then window._tabs[1]:Select() else window._pageTitle.Text = "Create a tab to begin" end
		end
	end
end

function Window:Destroy()
	if self._dead then return end
	self._dead = true
	self:_clearInput()
	if self._fadeComplete then self._fadeComplete:Disconnect() end
	if self._fade then self._fade:Cancel() end
	while #self._tabs > 0 do self._tabs[1]:Destroy() end
	self.Destroyed:Fire()
	self._maid:Destroy()
	table.clear(self._themeListeners)
	table.clear(self._values)
	table.clear(self._controls)
	table.clear(self._handles)
end

return Window
