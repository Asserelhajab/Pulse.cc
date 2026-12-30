--!nonstrict
-- PHO UI 1.0.0. Require this ModuleScript from a client LocalScript.
local RunService = game:GetService("RunService")
local Window = require(script.Window)
local Theme = require(script.Theme)
local PHO = { Version = "1.0.0", DefaultTheme = Theme.Default }

function PHO.CreateWindow(options)
	assert(RunService:IsClient(), "PHO.CreateWindow must run on the client in a LocalScript")
	return Window.new(options or {})
end

return table.freeze(PHO)
