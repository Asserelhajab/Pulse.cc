--!nonstrict
-- Complete control gallery and an editable settings/profile example.
local PHO = require(game:GetService("ReplicatedStorage"):WaitForChild("PHO"))
local menu = PHO.CreateWindow({
	Title = "PHO", Subtitle = "Control gallery", ToggleKey = Enum.KeyCode.Insert,
	Blur = { Enabled = true, Size = 18 }, AnimationDuration = 0.18,
})

local general = menu:AddTab({ Id = "general", Name = "General" })
local controls = general:AddSection({ Title = "Controls", Column = 1 })
local details = general:AddSection({ Title = "Details", Column = 2 })
local status = details:AddLabel({ Text = "Change a setting to see its value here.", Height = 62 })

controls:AddToggle({ Id = "Hints", Text = "Show hints", Default = true })
controls:AddSlider({ Id = "Volume", Text = "Volume", Min = 0, Max = 100, Step = 1, Default = 60, Suffix = "%" })
local quality = controls:AddDropdown({ Id = "Quality", Text = "Quality", Options = { "Low", "Medium", "High" }, Default = "High" })
controls:AddTextbox({ Id = "Nickname", Text = "Display name", Default = "Guest", MaxLength = 24, Placeholder = "Your display name" })

details:AddKeybind({
	Id = "ActionKey", Text = "Example action", Default = Enum.KeyCode.K,
	OnPressed = function() status:SetText("Action key pressed while General is selected.") end,
})
details:AddButton({ Text = "Change quality options", Callback = function()
	quality:SetOptions({ "Balanced", "Performance", "Quality" }, "Balanced")
end })
details:AddButton({ Text = "Reset values", Callback = function() menu:Reset() end })
details:AddButton({ Text = "Center window", Callback = function() menu:Center() end })

menu.Changed:Connect(function(id, value)
	status:SetText(id .. " = " .. tostring(value))
end)

local appearance = menu:AddTab({ Id = "appearance", Name = "Appearance" })
local effects = appearance:AddSection({ Title = "Menu effects" })
effects:AddToggle({ Id = "MenuBlur", Text = "Menu blur", Default = true,
	Callback = function(value) menu:SetBlur({ Enabled = value }) end })
effects:AddSlider({ Id = "BlurStrength", Text = "Blur strength", Min = 0, Max = 56, Default = 18, Suffix = " px",
	Callback = function(value) menu:SetBlur({ Size = value }) end })
effects:AddToggle({ Id = "ReducedMotion", Text = "Reduced motion", Default = false,
	Callback = function(value) menu:SetReducedMotion(value) end })
effects:AddSlider({ Id = "Scale", Text = "Window scale", Min = 0.5, Max = 1, Step = 0.05, Default = 1,
	Callback = function(value) menu:SetScale(value) end })

local colors = appearance:AddSection({ Title = "Theme", Column = 2 })
colors:AddDropdown({ Id = "Accent", Text = "Accent", Options = { "Rose", "Blue", "Green" }, Callback = function(value)
	local palette = { Rose = Color3.fromRGB(174, 139, 148), Blue = Color3.fromRGB(117, 173, 230), Green = Color3.fromRGB(129, 188, 158) }
	menu:SetTheme({ Accent = palette[value] })
end })
colors:AddLabel("Themes update existing controls. The original PHO logo uses local vector masks.")
colors:AddButton({ Text = "Hide menu", Callback = function() menu:Hide() end })

local profiles = menu:AddTab({ Id = "profiles", Name = "Profiles" })
local slot = profiles:AddSection({ Title = "Session profile" })
local notice = profiles:AddSection({ Title = "About profiles", Column = 2 })
local profileStatus = notice:AddLabel({ Text = "No saved profile yet.", Height = 74 })
local saved
slot:AddButton({ Text = "Save current values", Callback = function()
	saved = menu:ExportConfig()
	profileStatus:SetText("Saved a JSON profile for this session.")
end })
slot:AddButton({ Text = "Load saved values", Callback = function()
	if not saved then profileStatus:SetText("Save a profile first.") return end
	-- Keep the choices compatible if the control gallery changed them.
	quality:SetOptions({ "Low", "Medium", "High", "Balanced", "Performance", "Quality" }, nil, true)
	local ok, failure = pcall(function() menu:ImportConfig(saved) end)
	profileStatus:SetText(ok and "Profile loaded." or tostring(failure))
end })
slot:AddButton({ Text = "Clear saved profile", Callback = function() saved = nil profileStatus:SetText("Saved profile cleared.") end })
notice:AddLabel({ Text = "Profiles contain control values and key names. To keep them across visits, connect your own server storage.", Height = 94 })
notice:AddButton({ Text = "Destroy demo", Callback = function() menu:Destroy() end })

script.Destroying:Connect(function() menu:Destroy() end)
