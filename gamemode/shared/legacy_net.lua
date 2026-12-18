-- Transitional adapter for the old DarkRP usermessage API.
-- Keep the existing call sites working while sending everything through the
-- supported net library. New code should use net.Start/net.Receive directly.

if SERVER then
	local registeredMessages = {}
	local currentRecipient
	local currentMessage

	local function start(name, recipient)
		if currentMessage then
			error("Cannot start a usermessage while another message is open", 2)
		end

		if not isstring(name) or name == "" then
			error("Usermessage name must be a non-empty string", 2)
		end

		if not registeredMessages[name] then
			util.AddNetworkString(name)
			registeredMessages[name] = true
		end

		currentRecipient = recipient
		currentMessage = name
		net.Start(name)
	end

	local function finish()
		if not currentMessage then
			error("No usermessage is open", 2)
		end

		local recipient = currentRecipient
		currentRecipient = nil
		currentMessage = nil

		if recipient == nil then
			net.Broadcast()
		else
			net.Send(recipient)
		end
	end

	_G.umsg = {
		Start = start,
		End = finish,
		Bool = net.WriteBool,
		Char = function(value) net.WriteInt(value, 8) end,
		Short = function(value) net.WriteInt(value, 16) end,
		Long = function(value) net.WriteInt(value, 32) end,
		Float = net.WriteFloat,
		String = net.WriteString,
		Entity = net.WriteEntity,
		Vector = net.WriteVector,
	}
end

if CLIENT then
	local handlers = {}

	local readMethods = {
		ReadBool = function() return net.ReadBool() end,
		ReadChar = function() return net.ReadInt(8) end,
		ReadShort = function() return net.ReadInt(16) end,
		ReadLong = function() return net.ReadInt(32) end,
		ReadFloat = function() return net.ReadFloat() end,
		ReadString = function() return net.ReadString() end,
		ReadEntity = function() return net.ReadEntity() end,
		ReadVector = function() return net.ReadVector() end,
	}

	_G.usermessage = _G.usermessage or {}
	function usermessage.Hook(name, callback)
		if not isstring(name) or name == "" then
			error("Usermessage name must be a non-empty string", 2)
		end
		if not isfunction(callback) then
			error("Usermessage callback must be a function", 2)
		end

		if not handlers[name] then
			handlers[name] = {}
			net.Receive(name, function()
				local message = {}
				for methodName, readMethod in pairs(readMethods) do
					message[methodName] = readMethod
				end

				for _, registeredCallback in ipairs(handlers[name]) do
					registeredCallback(message)
				end
			end)
		end

		table.insert(handlers[name], callback)
	end
end
