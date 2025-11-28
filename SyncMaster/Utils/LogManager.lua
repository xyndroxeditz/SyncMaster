-- LogManager Module
-- Comprehensive logging system with levels, file output, and history

local LogManager = {}

function LogManager:Init()
	self.Logs = {}
	self.LogLevel = "info" -- debug, info, warn, error
	self.MaxLogSize = 1000
	self.LogToFile = true
	self.LogToConsole = true
	self.LogLevels = {
		debug = 1,
		info = 2,
		warn = 3,
		error = 4
	}
	self.SyncHistory = {}
	print("LogManager initialized")
end

function LogManager:Log(message, level, category)
	level = level or "info"
	category = category or "general"
	
	-- Check if should log based on level
	if self.LogLevels[level] < self.LogLevels[self.LogLevel] then
		return
	end
	
	local logEntry = {
		timestamp = os.time(),
		level = level,
		category = category,
		message = message,
		stack = debug.traceback("", 2)
	}
	
	table.insert(self.Logs, logEntry)
	
	-- Maintain log size
	if #self.Logs > self.MaxLogSize then
		table.remove(self.Logs, 1)
	end
	
	-- Output to console
	if self.LogToConsole then
		self:OutputToConsole(logEntry)
	end
	
	-- Output to file
	if self.LogToFile then
		self:OutputToFile(logEntry)
	end
end

function LogManager:Debug(message, category)
	self:Log(message, "debug", category)
end

function LogManager:Info(message, category)
	self:Log(message, "info", category)
end

function LogManager:Warn(message, category)
	self:Log(message, "warn", category)
end

function LogManager:Error(message, category)
	self:Log(message, "error", category)
end

function LogManager:OutputToConsole(logEntry)
	local timestamp = os.date("%Y-%m-%d %H:%M:%S", logEntry.timestamp)
	local prefix = string.format("[%s] [%s] [%s]", timestamp, logEntry.level:upper(), logEntry.category)
	
	if logEntry.level == "error" then
		warn(prefix .. " " .. logEntry.message)
	else
		print(prefix .. " " .. logEntry.message)
	end
end

function LogManager:OutputToFile(logEntry)
	-- Simulate writing to log file
	local logLine = string.format("[%s] [%s] [%s] %s\n",
		os.date("%Y-%m-%d %H:%M:%S", logEntry.timestamp),
		logEntry.level:upper(),
		logEntry.category,
		logEntry.message
	)
	
	-- In real implementation, would write to file
	-- print("Log written to file: " .. logLine)
end

function LogManager:GetLogs(filter)
	filter = filter or {}
	local filtered = {}
	
	for _, log in ipairs(self.Logs) do
		local match = true
		
		if filter.level and log.level ~= filter.level then
			match = false
		end
		
		if filter.category and log.category ~= filter.category then
			match = false
		end
		
		if filter.startTime and log.timestamp < filter.startTime then
			match = false
		end
		
		if filter.endTime and log.timestamp > filter.endTime then
			match = false
		end
		
		if match then
			table.insert(filtered, log)
		end
	end
	
	return filtered
end

function LogManager:GetLogsByLevel(level)
	return self:GetLogs({level = level})
end

function LogManager:GetLogsByCategory(category)
	return self:GetLogs({category = category})
end

function LogManager:ClearLogs()
	self.Logs = {}
	print("Logs cleared")
end

function LogManager:SetLogLevel(level)
	if self.LogLevels[level] then
		self.LogLevel = level
		print("Log level set to: " .. level)
	else
		warn("Invalid log level: " .. level)
	end
end

function LogManager:ExportLogs(format)
	format = format or "text"
	
	if format == "text" then
		return self:ExportAsText()
	elseif format == "json" then
		return self:ExportAsJSON()
	elseif format == "csv" then
		return self:ExportAsCSV()
	end
end

function LogManager:ExportAsText()
	local lines = {}
	
	for _, log in ipairs(self.Logs) do
		local line = string.format("[%s] [%s] [%s] %s",
			os.date("%Y-%m-%d %H:%M:%S", log.timestamp),
			log.level:upper(),
			log.category,
			log.message
		)
		table.insert(lines, line)
	end
	
	return table.concat(lines, "\n")
end

function LogManager:ExportAsJSON()
	return game:GetService("HttpService"):JSONEncode(self.Logs)
end

function LogManager:ExportAsCSV()
	local lines = {"Timestamp,Level,Category,Message"}
	
	for _, log in ipairs(self.Logs) do
		local line = string.format('"%s","%s","%s","%s"',
			os.date("%Y-%m-%d %H:%M:%S", log.timestamp),
			log.level,
			log.category,
			log.message:gsub('"', '""')
		)
		table.insert(lines, line)
	end
	
	return table.concat(lines, "\n")
end

-- Sync History Management
function LogManager:LogSyncOperation(operation)
	local syncEntry = {
		timestamp = os.time(),
		type = operation.type, -- "sync", "pull", "push"
		filesChanged = operation.filesChanged or 0,
		success = operation.success,
		duration = operation.duration,
		errors = operation.errors or {},
		conflicts = operation.conflicts or {}
	}
	
	table.insert(self.SyncHistory, syncEntry)
	
	-- Log to main log
	if syncEntry.success then
		self:Info(string.format("Sync completed: %d files in %.2fs", 
			syncEntry.filesChanged, syncEntry.duration), "sync")
	else
		self:Error(string.format("Sync failed after %.2fs", syncEntry.duration), "sync")
	end
end

function LogManager:GetSyncHistory(limit)
	limit = limit or 50
	local history = {}
	
	for i = math.max(1, #self.SyncHistory - limit + 1), #self.SyncHistory do
		table.insert(history, self.SyncHistory[i])
	end
	
	return history
end

function LogManager:GetSyncStats()
	local stats = {
		totalSyncs = #self.SyncHistory,
		successfulSyncs = 0,
		failedSyncs = 0,
		totalFilesChanged = 0,
		totalDuration = 0,
		averageDuration = 0
	}
	
	for _, sync in ipairs(self.SyncHistory) do
		if sync.success then
			stats.successfulSyncs = stats.successfulSyncs + 1
		else
			stats.failedSyncs = stats.failedSyncs + 1
		end
		
		stats.totalFilesChanged = stats.totalFilesChanged + (sync.filesChanged or 0)
		stats.totalDuration = stats.totalDuration + (sync.duration or 0)
	end
	
	if stats.totalSyncs > 0 then
		stats.averageDuration = stats.totalDuration / stats.totalSyncs
	end
	
	return stats
end

function LogManager:ClearSyncHistory()
	self.SyncHistory = {}
	print("Sync history cleared")
end

-- Error tracking
function LogManager:TrackError(error)
	local errorEntry = {
		timestamp = os.time(),
		message = error.message,
		stack = error.stack or debug.traceback(),
		context = error.context or {}
	}
	
	self:Error(error.message, error.category or "error")
end

function LogManager:GetErrors(limit)
	return self:GetLogs({level = "error"})
end

-- Performance monitoring
function LogManager:StartTimer(name)
	if not self.Timers then
		self.Timers = {}
	end
	
	self.Timers[name] = os.clock()
end

function LogManager:EndTimer(name, logMessage)
	if not self.Timers or not self.Timers[name] then
		return 0
	end
	
	local duration = os.clock() - self.Timers[name]
	self.Timers[name] = nil
	
	if logMessage then
		self:Debug(string.format("%s took %.3fs", logMessage, duration), "performance")
	end
	
	return duration
end

return LogManager