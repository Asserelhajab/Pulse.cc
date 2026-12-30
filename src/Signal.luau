--!nonstrict
-- Synchronous notification with deterministic order and isolated listener errors.
local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ _listeners = {}, _next = 0, _dead = false }, Signal)
end

function Signal:Connect(callback)
	assert(not self._dead, "Signal is destroyed")
	assert(type(callback) == "function", "Listener must be a function")
	self._next += 1
	local id, owner = self._next, self
	local connection = { Connected = true }
	function connection:Disconnect()
		if not self.Connected then return end
		self.Connected = false
		owner._listeners[id] = nil
	end
	self._listeners[id] = { callback = callback, connection = connection }
	return connection
end

function Signal:Once(callback)
	local connection
	connection = self:Connect(function(...)
		connection:Disconnect()
		callback(...)
	end)
	return connection
end

function Signal:Fire(...)
	if self._dead then return end
	local snapshot = {}
	for id, listener in pairs(self._listeners) do
		table.insert(snapshot, { id = id, listener = listener })
	end
	table.sort(snapshot, function(a, b) return a.id < b.id end)
	for _, entry in ipairs(snapshot) do
		local listener = entry.listener
		if self._dead then break end
		if listener.connection.Connected then
			local ok, failure = pcall(listener.callback, ...)
			if not ok then warn("PHO listener: " .. tostring(failure)) end
		end
	end
end

function Signal:Destroy()
	if self._dead then return end
	self._dead = true
	for _, listener in pairs(self._listeners) do listener.connection.Connected = false end
	table.clear(self._listeners)
end

return Signal
