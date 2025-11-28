-- SyncFilter Module
-- Advanced selective sync with pattern matching and ignore rules

local SyncFilter = {}

function SyncFilter:Init()
	self.IgnorePatterns = {}
	self.IncludePatterns = {}
	self.ExcludeFolders = {}
	self.IncludeFolders = {}
	self.FileSizeLimit = 10 * 1024 * 1024 -- 10MB default
	self.UseGitIgnore = true
	self:LoadDefaultPatterns()
	print("SyncFilter initialized")
end

function SyncFilter:LoadDefaultPatterns()
	-- Default ignore patterns similar to .gitignore
	self:AddIgnorePattern("%.git/")
	self:AddIgnorePattern("%.DS_Store")
	self:AddIgnorePattern("node_modules/")
	self:AddIgnorePattern("%.tmp$")
	self:AddIgnorePattern("%.temp$")
	self:AddIgnorePattern("%.log$")
	self:AddIgnorePattern("%.cache$")
	self:AddIgnorePattern("~%$")
	self:AddIgnorePattern("%.bak$")
	self:AddIgnorePattern("thumbs%.db")
end

function SyncFilter:AddIgnorePattern(pattern)
	table.insert(self.IgnorePatterns, pattern)
end

function SyncFilter:AddIncludePattern(pattern)
	table.insert(self.IncludePatterns, pattern)
end

function SyncFilter:RemoveIgnorePattern(pattern)
	for i, p in ipairs(self.IgnorePatterns) do
		if p == pattern then
			table.remove(self.IgnorePatterns, i)
			return true
		end
	end
	return false
end

function SyncFilter:ExcludeFolder(folderPath)
	table.insert(self.ExcludeFolders, folderPath)
end

function SyncFilter:IncludeFolder(folderPath)
	table.insert(self.IncludeFolders, folderPath)
end

function SyncFilter:ShouldSync(filePath)
	-- Check folder exclusions first
	for _, folder in ipairs(self.ExcludeFolders) do
		if filePath:match("^" .. folder) then
			return false, "Folder excluded"
		end
	end
	
	-- Check folder inclusions
	if #self.IncludeFolders > 0 then
		local inIncluded = false
		for _, folder in ipairs(self.IncludeFolders) do
			if filePath:match("^" .. folder) then
				inIncluded = true
				break
			end
		end
		if not inIncluded then
			return false, "Not in included folders"
		end
	end
	
	-- Check ignore patterns
	for _, pattern in ipairs(self.IgnorePatterns) do
		if filePath:match(pattern) then
			return false, "Matches ignore pattern: " .. pattern
		end
	end
	
	-- Check include patterns (if any specified, file must match at least one)
	if #self.IncludePatterns > 0 then
		local matched = false
		for _, pattern in ipairs(self.IncludePatterns) do
			if filePath:match(pattern) then
				matched = true
				break
			end
		end
		if not matched then
			return false, "Does not match any include pattern"
		end
	end
	
	return true, "OK"
end

function SyncFilter:ShouldSyncBySize(fileSize)
	if fileSize > self.FileSizeLimit then
		return false, string.format("File too large: %d bytes (limit: %d)", fileSize, self.FileSizeLimit)
	end
	return true, "OK"
end

function SyncFilter:FilterFileList(files)
	local filtered = {}
	local excluded = {}
	
	for _, file in ipairs(files) do
		local shouldSync, reason = self:ShouldSync(file.path or file)
		if shouldSync then
			table.insert(filtered, file)
		else
			table.insert(excluded, {file = file, reason = reason})
		end
	end
	
	return filtered, excluded
end

function SyncFilter:LoadSyncIgnoreFile(filePath)
	-- Simulate loading .syncignore file
	-- Format: one pattern per line, # for comments
	local patterns = {
		"*.log",
		"temp/",
		"*.tmp"
	}
	
	for _, pattern in ipairs(patterns) do
		if pattern:sub(1, 1) ~= "#" and pattern ~= "" then
			-- Convert glob pattern to Lua pattern
			local luaPattern = self:GlobToLuaPattern(pattern)
			self:AddIgnorePattern(luaPattern)
		end
	end
	
	print("Loaded patterns from .syncignore")
end

function SyncFilter:GlobToLuaPattern(glob)
	-- Convert glob patterns to Lua patterns
	local pattern = glob
	
	-- Escape special Lua pattern characters
	pattern = pattern:gsub("([%.%+%-%^%$%(%)%[%]%%])", "%%%1")
	
	-- Convert glob wildcards
	pattern = pattern:gsub("%*%*", ".*") -- ** -> .*
	pattern = pattern:gsub("%*", "[^/]*") -- * -> [^/]*
	pattern = pattern:gsub("%?", ".") -- ? -> .
	
	return pattern
end

function SyncFilter:ParseGitIgnore(gitIgnorePath)
	-- Simulate parsing .gitignore file
	if not self.UseGitIgnore then return end
	
	local gitPatterns = {
		"node_modules/",
		"*.log",
		".env",
		"dist/",
		"build/"
	}
	
	for _, pattern in ipairs(gitPatterns) do
		local luaPattern = self:GlobToLuaPattern(pattern)
		self:AddIgnorePattern(luaPattern)
	end
	
	print("Loaded patterns from .gitignore")
end

function SyncFilter:CreateSyncIgnoreFile()
	-- Generate default .syncignore content
	local content = [[# SyncMaster Ignore File
# Patterns to exclude from synchronization

# Version control
.git/
.svn/

# Dependencies
node_modules/
vendor/

# Build outputs
dist/
build/
out/
*.min.js
*.min.css

# Logs
*.log
logs/

# Temporary files
*.tmp
*.temp
*.cache
*.swp
*~

# OS files
.DS_Store
Thumbs.db
desktop.ini

# IDE
.vscode/
.idea/
*.suo
*.user

# Sensitive data
.env
.env.local
secrets/
*.key
*.pem
]]
	
	return content
end

function SyncFilter:GetIgnorePatterns()
	return self.IgnorePatterns
end

function SyncFilter:GetIncludePatterns()
	return self.IncludePatterns
end

function SyncFilter:ClearIgnorePatterns()
	self.IgnorePatterns = {}
end

function SyncFilter:ClearIncludePatterns()
	self.IncludePatterns = {}
end

function SyncFilter:SetFileSizeLimit(bytes)
	self.FileSizeLimit = bytes
end

function SyncFilter:SetUseGitIgnore(enabled)
	self.UseGitIgnore = enabled
end

return SyncFilter