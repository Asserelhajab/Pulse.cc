--!nonstrict
local UIS = game:GetService("UserInputService")
local Util = require(script.Parent.Util)
local Signal = require(script.Parent.Signal)
local Controls = {}
local Handle = {}
Handle.__index = Handle

local function alive(self)
	assert(not self._dead and not self._window._dead, "Control is destroyed")
end

function Handle:GetValue()
	alive(self)
	return self._value
end

function Handle:_canInput()
	return not self._dead and not self.Disabled and self._window:_canUse(self._section._tab)
end

function Handle:SetValue(value, silent)
	alive(self)
	assert(self._normalize, "This control has no value")
	value = self._normalize(value)
	if value == self._value then return self end
	self._value = value
	self._window._values[self.Id] = value
	self:_paint()
	if not silent then
		self.Changed:Fire(value)
		if not self._dead and not self._window._dead then self._window.Changed:Fire(self.Id, value) end
	end
	return self
end

function Handle:SetDisabled(disabled)
	alive(self)
	assert(type(disabled) == "boolean", "Disabled must be boolean")
	self.Disabled = disabled
	if disabled and self._window._dragOwner == self then self._window:_stopDrag() end
	if disabled and self._close then self:_close() end
	if disabled and self._box then self._box:ReleaseFocus() end
	if disabled and self._window._capturing == self then
		self._window._capturing = nil
		self._capturing = false
	end
	self:_paint()
	return self
end

function Handle:SetText(text)
	alive(self)
	assert(type(text) == "string", "Text must be a string")
	self._text = text
	self._caption.Text = text
	return self
end

function Handle:Destroy()
	if self._dead then return end
	self._dead = true
	local window = self._window
	if window._dragOwner == self then window:_stopDrag() end
	if window._capturing == self then window._capturing = nil end
	if self._close then self:_close() end
	if self.Id and window._controls[self.Id] == self then
		window._controls[self.Id] = nil
		window._values[self.Id] = nil
	end
	self._section._handles[self] = nil
	window._handles[self] = nil
	self._maid:Destroy()
end

local function create(section, kind, options, height, normalizer, default)
	assert(not section._dead and not section._window._dead, "Section is destroyed")
	options = options or {}
	assert(type(options) == "table", "Control options must be a table")
	assert(options.Callback == nil or type(options.Callback) == "function", "Callback must be a function")
	assert(options.Disabled == nil or type(options.Disabled) == "boolean", "Disabled must be boolean")
	local window = section._window
	local id = options.Id
	if normalizer then
		Util.string(id, "Control.Id")
		assert(not window._controls[id], "Duplicate control Id: " .. id)
		default = normalizer(default)
	end
	local text = options.Text or id or kind
	assert(type(text) == "string", "Control.Text must be a string")
	section._order += 1
	local frame = Util.new("Frame", section._content, {
		Name = id or kind, BackgroundTransparency = 1, BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, height), LayoutOrder = section._order,
	})
	local self = setmetatable({
		Id = id, Kind = kind, Instance = frame, Disabled = options.Disabled == true,
		_window = window, _section = section, _maid = Util.janitor(), _dead = false,
		_text = text, _value = default, _default = default, _normalize = normalizer,
		Changed = Signal.new(), _themePaint = function() end,
	}, Handle)
	self._maid:Add(frame)
	self._maid:Add(self.Changed)
	function self:_paint()
		self._themePaint(window._theme)
	end
	self._maid:Add(window:_bindTheme(function() if not self._dead then self:_paint() end end))
	self._maid:Add(frame.Destroying:Connect(function() self:Destroy() end))
	if normalizer then window._controls[id] = self window._values[id] = default end
	section._handles[self] = true
	window._handles[self] = true
	if options.Callback and normalizer then self.Changed:Connect(options.Callback) end
	return self
end

local function interactive(self, button)
	local over = false
	self._maid:Add(button.MouseEnter:Connect(function() over = true self:_paint() end))
	self._maid:Add(button.MouseLeave:Connect(function() over = false self:_paint() end))
	self._isOver = function() return over and not self.Disabled end
end

function Controls.Toggle(section, options)
	options = options or {}
	local function normalize(value)
		assert(type(value) == "boolean", "Toggle value must be boolean")
		return value
	end
	local default = options.Default
	if default == nil then default = false end
	local self = create(section, "Toggle", options, 32, normalize, default)
	local hit = Util.button(self.Instance, "", { Size = UDim2.fromScale(1, 1) })
	local box = Util.new("Frame", hit, { Position = UDim2.fromOffset(2, 6), Size = UDim2.fromOffset(20, 20), BorderSizePixel = 0 })
	Util.corner(box, 4)
	local edge = Util.stroke(box, self._window._theme.Border)
	local check = Util.label(box, "✓", { TextSize = 17, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1) })
	self._caption = Util.label(hit, self._text, { Position = UDim2.fromOffset(34, 5), Size = UDim2.new(1, -34, 0, 22) })
	interactive(self, hit)
	self._themePaint = function(t)
		box.BackgroundColor3 = t.Background
		edge.Color = self:_isOver() and t.Hover or t.Border
		check.Visible = self._value
		check.TextColor3 = t.Accent
		check.TextTransparency = self.Disabled and 0.6 or 0
		self._caption.TextColor3 = self.Disabled and t.Hover or (self._value and t.Text or t.Muted)
		hit.Selectable = not self.Disabled
	end
	self._maid:Add(hit.Activated:Connect(function() if self:_canInput() then self:SetValue(not self._value) end end))
	self:_paint()
	return self
end

function Controls.Slider(section, options)
	options = options or {}
	local minimum = options.Min == nil and 0 or Util.number(options.Min, "Slider.Min")
	local maximum = options.Max == nil and 100 or Util.number(options.Max, "Slider.Max")
	assert(maximum > minimum, "Slider.Max must be greater than Slider.Min")
	local step = options.Step == nil and 1 or Util.number(options.Step, "Slider.Step")
	assert(step > 0, "Slider.Step must be greater than zero")
	Util.number(maximum - minimum, "Slider range")
	Util.number((maximum - minimum) / step, "Slider step count")
	local suffix = options.Suffix or ""
	assert(type(suffix) == "string", "Slider.Suffix must be a string")
	local function normalize(value)
		Util.number(value, "Slider value")
		value = math.clamp(value, minimum, maximum)
		if value == maximum then return maximum end
		local snapped = minimum + math.floor((value - minimum) / step + 0.5) * step
		return math.clamp(tonumber(string.format("%.10g", snapped)), minimum, maximum)
	end
	local self = create(section, "Slider", options, 61, normalize, options.Default == nil and minimum or options.Default)
	self._caption = Util.label(self.Instance, self._text, { Size = UDim2.new(1, -86, 0, 23) })
	local entry = Util.new("TextBox", self.Instance, {
		Name = "Value", Size = UDim2.fromOffset(82, 23), Position = UDim2.new(1, -82, 0, 0),
		BackgroundTransparency = 1, ClearTextOnFocus = false, Text = "", BorderSizePixel = 0,
		TextSize = 13, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Right,
	})
	self._box = entry
	local track = Util.button(self.Instance, "", {
		Name = "Track", Position = UDim2.fromOffset(0, 31), Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 0,
	})
	Util.corner(track, 4)
	local border = Util.stroke(track, self._window._theme.Border)
	local fill = Util.new("Frame", track, { Name = "Fill", BorderSizePixel = 0, Size = UDim2.fromScale(0, 1) })
	Util.corner(fill, 4)
	interactive(self, track)
	self._themePaint = function(t)
		self._caption.TextColor3 = self.Disabled and t.Hover or t.Muted
		entry.TextColor3 = self.Disabled and t.Hover or t.Text
		entry.TextEditable = not self.Disabled
		entry.Text = tostring(self._value) .. suffix
		track.BackgroundColor3 = t.Background
		track.Selectable = not self.Disabled
		border.Color = self:_isOver() and t.Hover or t.Border
		fill.BackgroundColor3 = t.Accent
		fill.BackgroundTransparency = self.Disabled and 0.65 or 0
		fill.Size = UDim2.fromScale((self._value - minimum) / (maximum - minimum), 1)
	end
	self._maid:Add(entry.FocusLost:Connect(function()
		if self._dead or self._window._dead then return end
		if not self.Disabled then
			local text = entry.Text
			if #suffix > 0 and text:sub(-#suffix) == suffix then text = text:sub(1, -#suffix - 1) end
			local value = tonumber(text)
			if Util.finite(value) then self:SetValue(value) end
		end
		if not self._dead then self:_paint() end
	end))
	self._maid:Add(track.InputBegan:Connect(function(input)
		if self.Disabled or not Util.pointer(input) then return end
		self._window:_startDrag(self, input, function(point)
			local ratio = (point.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X)
			self:SetValue(minimum + math.clamp(ratio, 0, 1) * (maximum - minimum))
		end)
	end))
	self._maid:Add(UIS.InputBegan:Connect(function(input, processed)
		if processed or self.Disabled or not self._window:_canUse(section._tab) then return end
		local selected = game:GetService("GuiService").SelectedObject
		if selected ~= track then return end
		if input.KeyCode == Enum.KeyCode.Left or input.KeyCode == Enum.KeyCode.DPadLeft then self:SetValue(self._value - step) end
		if input.KeyCode == Enum.KeyCode.Right or input.KeyCode == Enum.KeyCode.DPadRight then self:SetValue(self._value + step) end
	end))
	self:_paint()
	return self
end

local function choices(items)
	assert(type(items) == "table" and #items > 0, "Dropdown.Options must be a nonempty array")
	local seen, result = {}, {}
	for index, value in ipairs(items) do
		Util.string(value, "Dropdown option")
		assert(not seen[value], "Duplicate dropdown option: " .. value)
		seen[value] = true
		result[index] = value
	end
	for key in pairs(items) do
		assert(type(key) == "number" and key % 1 == 0 and key >= 1 and key <= #result, "Dropdown.Options must be a dense array")
	end
	return result
end

function Controls.Dropdown(section, options)
	options = options or {}
	local items = choices(options.Options)
	local function normalize(value)
		assert(table.find(items, value), "Dropdown value is not in Options: " .. tostring(value))
		return value
	end
	local self = create(section, "Dropdown", options, 66, normalize, options.Default or items[1])
	self._caption = Util.label(self.Instance, self._text)
	local hit = Util.button(self.Instance, "", { Position = UDim2.fromOffset(0, 27), Size = UDim2.new(1, 0, 0, 31), BackgroundTransparency = 0 })
	Util.corner(hit, 5)
	local edge = Util.stroke(hit, self._window._theme.Border)
	local preview = Util.label(hit, "", { Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -38, 0, 22) })
	local arrow = Util.label(hit, "⌄", { Position = UDim2.new(1, -26, 0, 3), Size = UDim2.fromOffset(20, 22), TextSize = 19 })
	local popup = Util.new("ScrollingFrame", self._window._overlay, {
		Name = "Dropdown_" .. self.Id, BorderSizePixel = 0, Visible = false, Active = true,
		ScrollBarThickness = 4, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
		Size = UDim2.fromOffset(280, 100), ZIndex = 51, ClipsDescendants = true,
	})
	Util.corner(popup, 5)
	local popupEdge = Util.stroke(popup, self._window._theme.Border)
	Util.new("UIListLayout", popup, { SortOrder = Enum.SortOrder.LayoutOrder })
	self._maid:Add(popup)
	self._popup, self._popupAnchor = popup, hit
	local itemMaid = Util.janitor()
	self._maid:Add(function() itemMaid:Destroy() end)
	local buttons = {}
	function self:_close()
		popup.Visible = false
		arrow.Rotation = 0
		if self._window._popup == self then self._window._popup = nil end
	end
	local function rebuild()
		itemMaid:Destroy()
		itemMaid = Util.janitor()
		table.clear(buttons)
		for i, item in ipairs(items) do
			local b = Util.button(popup, item, { Size = UDim2.new(1, -5, 0, 30), LayoutOrder = i, ZIndex = 52, BackgroundTransparency = 0, TextXAlignment = Enum.TextXAlignment.Left })
			Util.new("UIPadding", b, { PaddingLeft = UDim.new(0, 10) })
			itemMaid:Add(b)
			itemMaid:Add(b.Activated:Connect(function()
				if self:_canInput() then
					self:_close()
					self:SetValue(item)
				end
			end))
			buttons[i] = b
		end
	end
	function self:SetOptions(newItems, requestedDefault, silent)
		alive(self)
		local nextItems = choices(newItems)
		local nextValue = requestedDefault or (table.find(nextItems, self._value) and self._value) or nextItems[1]
		assert(table.find(nextItems, nextValue), "Requested dropdown value is not in Options")
		self:_close()
		items = nextItems
		self._default = table.find(items, self._default) and self._default or items[1]
		rebuild()
		self:SetValue(nextValue, silent)
		self:_paint()
		return self
	end
	interactive(self, hit)
	self._themePaint = function(t)
		self._caption.TextColor3 = self.Disabled and t.Hover or t.Muted
		hit.BackgroundColor3 = t.Background
		hit.Selectable = not self.Disabled
		edge.Color = self:_isOver() and t.Hover or t.Border
		preview.Text = self._value
		preview.TextColor3 = self.Disabled and t.Hover or t.Text
		arrow.TextColor3 = t.Muted
		popup.BackgroundColor3 = t.Surface
		popup.ScrollBarImageColor3 = t.Accent
		popupEdge.Color = t.Border
		for i, b in ipairs(buttons) do
			b.TextColor3 = items[i] == self._value and t.Accent or t.Text
			b.BackgroundColor3 = items[i] == self._value and t.Raised or t.Surface
		end
	end
	self._maid:Add(hit.Activated:Connect(function()
		if not self:_canInput() then return end
		local open = popup.Visible
		self._window:_closePopup()
		if open then return end
		self._window:_positionPopup(self, math.min(180, #items * 30 + 2))
		self._window._popup = self
		popup.Visible = true
		arrow.Rotation = 180
	end))
	self._maid:Add(section._tab._scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function() self:_close() end))
	rebuild()
	self:_paint()
	return self
end

function Controls.Textbox(section, options)
	options = options or {}
	local maxLength = options.MaxLength == nil and 256 or Util.number(options.MaxLength, "Textbox.MaxLength", 0, 10000)
	assert(maxLength % 1 == 0, "Textbox.MaxLength must be an integer")
	local placeholder = options.Placeholder or "Enter text"
	assert(type(placeholder) == "string", "Textbox.Placeholder must be a string")
	local function normalize(value)
		assert(type(value) == "string", "Textbox value must be a string")
		local length = utf8.len(value)
		assert(length, "Textbox value must be valid UTF-8")
		if length > maxLength then
			local boundary = utf8.offset(value, maxLength + 1)
			return value:sub(1, boundary - 1)
		end
		return value
	end
	local self = create(section, "Textbox", options, 66, normalize, options.Default or "")
	self._caption = Util.label(self.Instance, self._text)
	local box = Util.new("TextBox", self.Instance, {
		Name = "Input", Position = UDim2.fromOffset(0, 27), Size = UDim2.new(1, 0, 0, 31),
		Text = self._value, PlaceholderText = placeholder, Font = Enum.Font.GothamMedium,
		TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
		BorderSizePixel = 0, MultiLine = false,
	})
	Util.new("UIPadding", box, { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) })
	Util.corner(box, 5)
	local edge = Util.stroke(box, self._window._theme.Border)
	self._box = box
	self._themePaint = function(t)
		self._caption.TextColor3 = self.Disabled and t.Hover or t.Muted
		box.Text = self._value
		box.BackgroundColor3 = t.Background
		box.TextColor3 = self.Disabled and t.Hover or t.Text
		box.PlaceholderColor3 = t.Muted
		box.TextEditable = not self.Disabled
		edge.Color = t.Border
	end
	self._maid:Add(box.FocusLost:Connect(function()
		if self._dead or self._window._dead then return end
		if not self.Disabled then self:SetValue(box.Text) end
		if not self._dead then self:_paint() end
	end))
	self:_paint()
	return self
end

function Controls.Button(section, options)
	options = options or {}
	local self = create(section, "Button", options, 40)
	local button = Util.button(self.Instance, self._text, { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 0 })
	Util.corner(button, 5)
	local edge = Util.stroke(button, self._window._theme.Border)
	self._caption = button
	interactive(self, button)
	function self:Press()
		alive(self)
		if not self.Disabled then Util.call(options.Callback) end
		return self
	end
	self._themePaint = function(t)
		button.TextColor3 = self.Disabled and t.Hover or t.Text
		button.BackgroundColor3 = t.Raised
		button.Selectable = not self.Disabled
		edge.Color = self:_isOver() and t.Accent or t.Border
	end
	self._maid:Add(button.Activated:Connect(function() if self:_canInput() then self:Press() end end))
	self:_paint()
	return self
end

function Controls.Label(section, options)
	options = type(options) == "string" and { Text = options } or options or {}
	local height = options.Height == nil and 44 or Util.number(options.Height, "Label.Height", 22, 1000)
	local self = create(section, "Label", options, height)
	self._caption = Util.label(self.Instance, self._text, {
		Size = UDim2.fromScale(1, 1), TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top,
	})
	self._themePaint = function(t) self._caption.TextColor3 = self.Disabled and t.Hover or t.Muted end
	self:_paint()
	return self
end

function Controls.Keybind(section, options)
	options = options or {}
	assert(options.OnPressed == nil or type(options.OnPressed) == "function", "OnPressed must be a function")
	local function normalize(value)
		assert(typeof(value) == "EnumItem" and value.EnumType == Enum.KeyCode and value ~= Enum.KeyCode.Unknown,
			"Keybind value must be a non-Unknown Enum.KeyCode")
		return value
	end
	local self = create(section, "Keybind", options, 40, normalize, options.Default or Enum.KeyCode.K)
	self.Pressed = Signal.new()
	self._maid:Add(self.Pressed)
	if options.OnPressed then self.Pressed:Connect(options.OnPressed) end
	self._caption = Util.label(self.Instance, self._text, { Size = UDim2.new(1, -110, 0, 30) })
	local hit = Util.button(self.Instance, "", { Position = UDim2.new(1, -100, 0, 0), Size = UDim2.fromOffset(100, 30), BackgroundTransparency = 0 })
	Util.corner(hit, 5)
	local edge = Util.stroke(hit, self._window._theme.Border)
	self._themePaint = function(t)
		self._caption.TextColor3 = self.Disabled and t.Hover or t.Muted
		hit.Text = self._capturing and "Press a key" or self._value.Name
		hit.TextColor3 = self.Disabled and t.Hover or t.Accent
		hit.BackgroundColor3 = t.Background
		hit.Selectable = not self.Disabled
		edge.Color = t.Border
	end
	self._maid:Add(hit.Activated:Connect(function()
		if not self:_canInput() then return end
		self._window:_cancelCapture()
		self._window._capturing = self
		self._capturing = true
		self:_paint()
	end))
	self._maid:Add(UIS.InputBegan:Connect(function(input, processed)
		if self._dead or self.Disabled or processed or UIS:GetFocusedTextBox() then return end
		if self._window._capturing or self._window._consumedInput == input then return end
		if input.KeyCode == self._value and self._window:_canUse(section._tab) then self.Pressed:Fire(input) end
	end))
	self:_paint()
	return self
end

return Controls
