--!nonstrict
local Theme = {}
Theme.Default = table.freeze({
	Background = Color3.fromRGB(26, 26, 26),
	Surface = Color3.fromRGB(32, 32, 32),
	Raised = Color3.fromRGB(41, 41, 41),
	Border = Color3.fromRGB(50, 50, 50),
	Text = Color3.fromRGB(245, 242, 243),
	Muted = Color3.fromRGB(157, 153, 154),
	Accent = Color3.fromRGB(174, 139, 148),
	Hover = Color3.fromRGB(75, 75, 75),
})

function Theme.resolve(overrides, base)
	assert(overrides == nil or type(overrides) == "table", "Theme must be a table")
	local result = {}
	for key, value in pairs(base or Theme.Default) do result[key] = value end
	for key, value in pairs(overrides or {}) do
		assert(Theme.Default[key] ~= nil, "Unknown theme token: " .. tostring(key))
		assert(typeof(value) == "Color3", "Theme colors must be Color3 values")
		result[key] = value
	end
	return result
end

return Theme
