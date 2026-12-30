--!nonstrict
local Util = {}

function Util.finite(value)
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

function Util.number(value, name, minimum, maximum)
	assert(Util.finite(value), name .. " must be a finite number")
	if minimum then assert(value >= minimum, name .. " is below its minimum") end
	if maximum then assert(value <= maximum, name .. " is above its maximum") end
	return value
end

function Util.string(value, name)
	assert(type(value) == "string" and #value > 0, name .. " must be a nonempty string")
	return value
end

function Util.new(className, parent, properties)
	local instance = Instance.new(className)
	for key, value in pairs(properties or {}) do instance[key] = value end
	instance.Parent = parent
	return instance
end

function Util.corner(parent, radius)
	return Util.new("UICorner", parent, { CornerRadius = UDim.new(0, radius or 5) })
end

function Util.stroke(parent, color)
	return Util.new("UIStroke", parent, {
		Color = color, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

function Util.label(parent, text, properties)
	local options = {
		Name = "Label", Text = text, BackgroundTransparency = 1, BorderSizePixel = 0,
		Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.new(1, 0, 0, 22), RichText = false,
	}
	for key, value in pairs(properties or {}) do options[key] = value end
	return Util.new("TextLabel", parent, options)
end

function Util.button(parent, text, properties)
	local options = {
		Name = "Button", Text = text or "", AutoButtonColor = false,
		BackgroundTransparency = 1, BorderSizePixel = 0, Active = true,
		Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = Color3.new(1, 1, 1),
		Size = UDim2.new(1, 0, 0, 32), Selectable = true,
	}
	for key, value in pairs(properties or {}) do options[key] = value end
	return Util.new("TextButton", parent, options)
end

function Util.inside(object, point)
	local position, size = object.AbsolutePosition, object.AbsoluteSize
	return point.X >= position.X and point.Y >= position.Y
		and point.X <= position.X + size.X and point.Y <= position.Y + size.Y
end

function Util.pointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

function Util.copy(values)
	local result = {}
	for key, value in pairs(values) do result[key] = value end
	return result
end

function Util.call(callback, ...)
	if not callback then return end
	local ok, failure = pcall(callback, ...)
	if not ok then warn("PHO callback: " .. tostring(failure)) end
end

function Util.janitor()
	local cleanup = { _items = {}, _dead = false }
	local function dispose(item)
		if type(item) == "function" then item()
		elseif typeof(item) == "RBXScriptConnection" or (type(item) == "table" and item.Disconnect) then item:Disconnect()
		else item:Destroy() end
	end
	function cleanup:Add(item)
		if self._dead then dispose(item) else table.insert(self._items, item) end
		return item
	end
	function cleanup:Destroy()
		if self._dead then return end
		self._dead = true
		for i = #self._items, 1, -1 do
			local ok, failure = pcall(dispose, self._items[i])
			if not ok then warn("PHO cleanup: " .. tostring(failure)) end
		end
		table.clear(self._items)
	end
	return cleanup
end

return Util
