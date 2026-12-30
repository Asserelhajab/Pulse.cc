--!nonstrict
-- Place PHO in ReplicatedStorage. Run this as a LocalScript in StarterPlayerScripts.
local PHO = require(game:GetService("ReplicatedStorage"):WaitForChild("PHO"))
local menu = PHO.CreateWindow({
	Title = "My menu",
	Subtitle = "Built with PHO",
	ToggleKey = Enum.KeyCode.Insert,
	Blur = { Enabled = true, Size = 18 },
})

local general = menu:AddTab({ Name = "General" })
local preferences = general:AddSection({ Title = "Preferences" })

preferences:AddToggle({
	Id = "Hints", Text = "Show hints", Default = true,
	Callback = function(enabled) print("Show hints:", enabled) end,
})

preferences:AddSlider({
	Id = "Volume", Text = "Volume", Min = 0, Max = 100, Default = 60, Suffix = "%",
	Callback = function(value) print("Volume:", value) end,
})

preferences:AddDropdown({
	Id = "Quality", Text = "Quality", Options = { "Low", "Medium", "High" }, Default = "High",
	Callback = function(value) print("Quality:", value) end,
})

preferences:AddButton({ Text = "Reset settings", Callback = function() menu:Reset() end })

-- The module cannot infer which consumer owns it. Release it explicitly.
script.Destroying:Connect(function() menu:Destroy() end)
