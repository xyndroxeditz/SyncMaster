-- NetworkHandler Module
-- Handles network communication for remote sync

local NetworkHandler = {}
NetworkHandler.HttpService = game:GetService("HttpService")

function NetworkHandler:Init()
	self.BaseUrl = "https://api.syncmaster.com"  -- Placeholder
	self.AuthToken = nil
	print("NetworkHandler initialized")
end

function NetworkHandler:Authenticate(username, password)
	local url = self.BaseUrl .. "/auth/login"
	local data = {
		username = username,
		password = password
	}
	
	local success, response = self:PostRequest(url, data)
	if success and response.token then
		self.AuthToken = response.token
		return true
	else
		return false, response.error or "Authentication failed"
	end
end

function NetworkHandler:SyncFile(filePath, content)
	if not self.AuthToken then return false, "Not authenticated" end
	
	local url = self.BaseUrl .. "/sync/file"
	local data = {
		path = filePath,
		content = content,
		token = self.AuthToken
	}
	
	local success, response = self:PostRequest(url, data)
	return success, response
end

function NetworkHandler:GetRemoteFile(filePath)
	if not self.AuthToken then return false, "Not authenticated" end
	
	local url = self.BaseUrl .. "/sync/file?path=" .. self.HttpService:UrlEncode(filePath) .. "&token=" .. self.AuthToken
	
	local success, response = self:GetRequest(url)
	if success then
		return true, response.content
	else
		return false, response.error
	end
end

function NetworkHandler:GetRemoteFiles()
	if not self.AuthToken then return false, "Not authenticated" end
	
	local url = self.BaseUrl .. "/sync/files?token=" .. self.AuthToken
	
	local success, response = self:GetRequest(url)
	if success then
		return true, response.files
	else
		return false, response.error
	end
end

function NetworkHandler:PostRequest(url, data)
	local success, result = pcall(function()
		local jsonData = self.HttpService:JSONEncode(data)
		return self.HttpService:PostAsync(url, jsonData, Enum.HttpContentType.ApplicationJson)
	end)
	
	if success then
		local response = self.HttpService:JSONDecode(result)
		return true, response
	else
		return false, {error = result}
	end
end

function NetworkHandler:GetRequest(url)
	local success, result = pcall(function()
		return self.HttpService:GetAsync(url)
	end)
	
	if success then
		local response = self.HttpService:JSONDecode(result)
		return true, response
	else
		return false, {error = result}
	end
end

function NetworkHandler:IsConnected()
	-- TODO: Ping server to check connection
	return true
end

function NetworkHandler:Disconnect()
	self.AuthToken = nil
end

return NetworkHandler