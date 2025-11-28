-- PluginAPI Module
-- Extensibility framework for third-party plugins and custom extensions

local PluginAPI = {}

function PluginAPI:Init()
	self.RegisteredPlugins = {}
	self.EventHandlers = {}
	self.CustomProviders = {}
	self.Hooks = {
		beforeSync = {},
		afterSync = {},
		onConflict = {},
		onError = {},
		onFileChange = {}
	}
	print("PluginAPI initialized - Extension system ready")
end

function PluginAPI:RegisterPlugin(pluginInfo)
	if not pluginInfo.name or not pluginInfo.version then
		warn("Plugin registration failed: Missing name or version")
		return false
	end
	
	local plugin = {
		name = pluginInfo.name,
		version = pluginInfo.version,
		author = pluginInfo.author or "Unknown",
		description = pluginInfo.description or "",
		enabled = true,
		init = pluginInfo.init,
		hooks = pluginInfo.hooks or {}
	}
	
	self.RegisteredPlugins[pluginInfo.name] = plugin
	
	-- Register hooks
	if plugin.hooks then
		for hookName, hookFunc in pairs(plugin.hooks) do
			self:RegisterHook(hookName, hookFunc, pluginInfo.name)
		end
	end
	
	-- Initialize plugin
	if plugin.init then
		pcall(plugin.init, self:GetAPI())
	end
	
	print(string.format("Plugin registered: %s v%s by %s", plugin.name, plugin.version, plugin.author))
	return true
end

function PluginAPI:UnregisterPlugin(pluginName)
	if not self.RegisteredPlugins[pluginName] then
		return false
	end
	
	-- Remove all hooks from this plugin
	for hookName, handlers in pairs(self.Hooks) do
		for i = #handlers, 1, -1 do
			if handlers[i].plugin == pluginName then
				table.remove(handlers, i)
			end
		end
	end
	
	self.RegisteredPlugins[pluginName] = nil
	print("Plugin unregistered: " .. pluginName)
	return true
end

function PluginAPI:RegisterHook(hookName, hookFunc, pluginName)
	if not self.Hooks[hookName] then
		self.Hooks[hookName] = {}
	end
	
	table.insert(self.Hooks[hookName], {
		func = hookFunc,
		plugin = pluginName
	})
end

function PluginAPI:TriggerHook(hookName, ...)
	if not self.Hooks[hookName] then return end
	
	local results = {}
	
	for _, handler in ipairs(self.Hooks[hookName]) do
		local success, result = pcall(handler.func, ...)
		if success then
			table.insert(results, result)
		else
			warn(string.format("Hook error in %s: %s", handler.plugin, tostring(result)))
		end
	end
	
	return results
end

function PluginAPI:RegisterSyncProvider(providerName, provider)
	if not provider.sync or not provider.pull or not provider.push then
		warn("Invalid sync provider: Missing required methods")
		return false
	end
	
	self.CustomProviders[providerName] = provider
	print("Sync provider registered: " .. providerName)
	return true
end

function PluginAPI:GetSyncProvider(providerName)
	return self.CustomProviders[providerName]
end

function PluginAPI:GetAPI()
	-- Return safe API for plugins
	return {
		version = "1.0.0",
		
		-- Event system
		on = function(eventName, callback)
			return self:RegisterEvent(eventName, callback)
		end,
		
		emit = function(eventName, ...)
			return self:EmitEvent(eventName, ...)
		end,
		
		-- Hook system
		registerHook = function(hookName, hookFunc)
			return self:RegisterHook(hookName, hookFunc, "external")
		end,
		
		-- Sync providers
		registerProvider = function(name, provider)
			return self:RegisterSyncProvider(name, provider)
		end,
		
		-- Utility functions
		log = function(message, level)
			self:Log(message, level)
		end,
		
		notify = function(message, type)
			-- Would call NotificationSystem
			print(string.format("[%s] %s", type or "info", message))
		end,
		
		-- File operations
		readFile = function(path)
			return self:ReadFile(path)
		end,
		
		writeFile = function(path, content)
			return self:WriteFile(path, content)
		end,
		
		-- Configuration
		getConfig = function(key)
			return self:GetConfig(key)
		end,
		
		setConfig = function(key, value)
			return self:SetConfig(key, value)
		end
	}
end

function PluginAPI:RegisterEvent(eventName, callback)
	if not self.EventHandlers[eventName] then
		self.EventHandlers[eventName] = {}
	end
	
	local id = #self.EventHandlers[eventName] + 1
	self.EventHandlers[eventName][id] = callback
	
	return {
		disconnect = function()
			self.EventHandlers[eventName][id] = nil
		end
	}
end

function PluginAPI:EmitEvent(eventName, ...)
	if not self.EventHandlers[eventName] then return end
	
	for _, handler in pairs(self.EventHandlers[eventName]) do
		if handler then
			pcall(handler, ...)
		end
	end
end

function PluginAPI:GetRegisteredPlugins()
	local plugins = {}
	for name, plugin in pairs(self.RegisteredPlugins) do
		table.insert(plugins, {
			name = plugin.name,
			version = plugin.version,
			author = plugin.author,
			description = plugin.description,
			enabled = plugin.enabled
		})
	end
	return plugins
end

function PluginAPI:EnablePlugin(pluginName)
	local plugin = self.RegisteredPlugins[pluginName]
	if plugin then
		plugin.enabled = true
		print("Plugin enabled: " .. pluginName)
		return true
	end
	return false
end

function PluginAPI:DisablePlugin(pluginName)
	local plugin = self.RegisteredPlugins[pluginName]
	if plugin then
		plugin.enabled = false
		print("Plugin disabled: " .. pluginName)
		return true
	end
	return false
end

function PluginAPI:Log(message, level)
	level = level or "info"
	print(string.format("[%s] %s", level:upper(), message))
end

function PluginAPI:ReadFile(path)
	-- Simulate file reading
	return "File content", true
end

function PluginAPI:WriteFile(path, content)
	-- Simulate file writing
	print("Writing to: " .. path)
	return true
end

function PluginAPI:GetConfig(key)
	-- Simulate config retrieval
	return nil
end

function PluginAPI:SetConfig(key, value)
	-- Simulate config storage
	print(string.format("Config set: %s = %s", key, tostring(value)))
	return true
end

-- Example plugin template
function PluginAPI:GetExamplePlugin()
	return [[
-- Example SyncMaster Plugin
local MyPlugin = {
	name = "MyPlugin",
	version = "1.0.0",
	author = "Your Name",
	description = "An example plugin"
}

function MyPlugin.init(api)
	print("MyPlugin initialized!")
	
	-- Register event handlers
	api.on("sync:start", function()
		api.log("Sync started!", "info")
	end)
	
	-- Register hooks
	api.registerHook("beforeSync", function(files)
		api.log("About to sync " .. #files .. " files")
		return files -- Can modify files list
	end)
end

MyPlugin.hooks = {
	beforeSync = function(files)
		-- Process files before sync
		return files
	end,
	
	afterSync = function(result)
		-- Handle sync completion
		print("Sync completed!")
	end
}

return MyPlugin
]]
end

return PluginAPI