--!nonstrict
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Util = require(script.Parent.Util)
local Blur = {}
Blur.__index = Blur

function Blur.new(settings, duration)
	local self = setmetatable({
		Enabled = settings.Enabled, Size = settings.Size, _duration = duration,
		_open = false, _dead = false, _generation = 0,
	}, Blur)
	self._effect = Util.new("BlurEffect", Lighting, {
		Name = "PHO_MenuBlur_" .. HttpService:GenerateGUID(false), Size = 0, Enabled = false,
	})
	return self
end

function Blur:_update(instant)
	self._generation += 1
	local generation = self._generation
	if self._complete then self._complete:Disconnect() self._complete = nil end
	if self._tween then self._tween:Cancel() self._tween = nil end
	local target = self.Enabled and self._open and self.Size or 0
	self._effect.Enabled = target > 0 or self._effect.Size > 0
	if instant or self._duration == 0 then
		self._effect.Size = target
		self._effect.Enabled = target > 0
		return
	end
	local tween = TweenService:Create(self._effect,
		TweenInfo.new(self._duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = target })
	self._tween = tween
	self._complete = tween.Completed:Connect(function(status)
		if self._dead or generation ~= self._generation then return end
		if status == Enum.PlaybackState.Completed then self._effect.Enabled = target > 0 end
		if self._complete then self._complete:Disconnect() self._complete = nil end
		self._tween = nil
	end)
	tween:Play()
end

function Blur:SetOpen(open, instant)
	if self._dead then return end
	self._open = open
	self:_update(instant)
end

function Blur:Configure(settings)
	assert(not self._dead, "Blur is destroyed")
	assert(type(settings) == "table", "Blur settings must be a table")
	if settings.Enabled ~= nil then assert(type(settings.Enabled) == "boolean", "Blur.Enabled must be boolean") end
	if settings.Size ~= nil then Util.number(settings.Size, "Blur.Size", 0, 56) end
	if settings.Enabled ~= nil then self.Enabled = settings.Enabled end
	if settings.Size ~= nil then self.Size = settings.Size end
	self:_update(false)
end

function Blur:SetDuration(duration)
	self._duration = duration
	self:_update(true)
end

function Blur:Destroy()
	if self._dead then return end
	self._dead = true
	self._generation += 1
	if self._complete then self._complete:Disconnect() end
	if self._tween then self._tween:Cancel() end
	self._effect:Destroy()
end

return Blur
