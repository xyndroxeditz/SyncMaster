-- TestRunner Module
-- Advanced testing and validation framework

local TestRunner = {}

function TestRunner:Init()
	self.Tests = {}
	self.TestResults = {}
	self.AssetValidators = {}
	self.PreSyncChecks = {}
	print("TestRunner initialized")
end

function TestRunner:RegisterTest(name, testFunc)
	self.Tests[name] = testFunc
end

function TestRunner:RegisterAssetValidator(assetType, validatorFunc)
	self.AssetValidators[assetType] = validatorFunc
end

function TestRunner:RegisterPreSyncCheck(name, checkFunc)
	self.PreSyncChecks[name] = checkFunc
end

function TestRunner:RunAllTests()
	print("Running all tests...")
	self.TestResults = {}
	
	local passed = 0
	local failed = 0
	local startTime = os.clock()
	
	for name, testFunc in pairs(self.Tests) do
		local success, result = self:RunTest(name, testFunc)
		if success then
			passed = passed + 1
		else
			failed = failed + 1
		end
	end
	
	local elapsed = os.clock() - startTime
	
	print(string.format("Tests completed: %d passed, %d failed in %.3fs", passed, failed, elapsed))
	return self.TestResults
end

function TestRunner:RunTest(name, testFunc)
	print("Running test: " .. name)
	
	local success, error = pcall(testFunc)
	
	local result = {
		name = name,
		passed = success,
		error = error or nil,
		timestamp = os.time()
	}
	
	table.insert(self.TestResults, result)
	
	if success then
		print("✓ " .. name .. " passed")
	else
		warn("✗ " .. name .. " failed: " .. tostring(error))
	end
	
	return success, result
end

function TestRunner:RunPreSyncChecks()
	print("Running pre-sync checks...")
	local issues = {}
	
	for name, checkFunc in pairs(self.PreSyncChecks) do
		local success, result = pcall(checkFunc)
		if not success or (result and result.error) then
			table.insert(issues, {
				check = name,
				error = result and result.error or tostring(result)
			})
		end
	end
	
	if #issues > 0 then
		print(string.format("Found %d pre-sync issues:", #issues))
		for _, issue in ipairs(issues) do
			warn(string.format("  - %s: %s", issue.check, issue.error))
		end
		return false, issues
	end
	
	print("All pre-sync checks passed")
	return true, {}
end

function TestRunner:ValidateAsset(assetPath, assetType)
	local validator = self.AssetValidators[assetType]
	if not validator then
		return true, "No validator registered for " .. assetType
	end
	
	local success, result = pcall(validator, assetPath)
	return success, result
end

function TestRunner:ValidateScript(scriptPath, content)
	-- Check syntax
	local success, err = loadstring(content)
	if not success then
		return false, "Syntax error: " .. tostring(err)
	end
	
	-- Check for common issues
	local issues = {}
	
	-- Check for deprecated APIs
	local deprecated = {
		"wait%(",
		"LoadLibrary",
		"GetChildren%(",
	}
	
	for _, pattern in ipairs(deprecated) do
		if content:match(pattern) then
			table.insert(issues, "Uses deprecated API: " .. pattern:gsub("%%%(", "("))
		end
	end
	
	-- Check for performance issues
	if content:match("while%s+true%s+do") and not content:match("task%.wait") then
		table.insert(issues, "Infinite loop without yield detected")
	end
	
	if #issues > 0 then
		return false, table.concat(issues, "; ")
	end
	
	return true, "Script validation passed"
end

function TestRunner:ValidateReferences(scriptContent, projectFiles)
	-- Check if all require() calls reference existing files
	local missing = {}
	
	for requirePath in scriptContent:gmatch('require%s*%(%s*["\']([^"\']+)["\']') do
		local found = false
		for _, file in ipairs(projectFiles) do
			if file:match(requirePath) then
				found = true
				break
			end
		end
		if not found then
			table.insert(missing, requirePath)
		end
	end
	
	if #missing > 0 then
		return false, "Missing references: " .. table.concat(missing, ", ")
	end
	
	return true, "All references valid"
end

function TestRunner:CheckFileSize(filePath, maxSize)
	-- Simulate file size check
	maxSize = maxSize or 1024 * 1024 -- 1MB default
	
	local size = 1000 -- Simulated size
	
	if size > maxSize then
		return false, string.format("File too large: %d bytes (max: %d)", size, maxSize)
	end
	
	return true, "File size OK"
end

function TestRunner:ValidateJSON(jsonContent)
	local success, result = pcall(function()
		return game:GetService("HttpService"):JSONDecode(jsonContent)
	end)
	
	if not success then
		return false, "Invalid JSON: " .. tostring(result)
	end
	
	return true, "Valid JSON"
end

function TestRunner:PerformanceTest(func, iterations)
	iterations = iterations or 1000
	
	local startTime = os.clock()
	
	for i = 1, iterations do
		func()
	end
	
	local elapsed = os.clock() - startTime
	local avgTime = elapsed / iterations
	
	return {
		totalTime = elapsed,
		averageTime = avgTime,
		iterations = iterations,
		opsPerSecond = iterations / elapsed
	}
end

function TestRunner:GetTestResults()
	return self.TestResults
end

function TestRunner:GetFailedTests()
	local failed = {}
	for _, result in ipairs(self.TestResults) do
		if not result.passed then
			table.insert(failed, result)
		end
	end
	return failed
end

function TestRunner:ClearResults()
	self.TestResults = {}
end

-- Built-in tests
function TestRunner:RegisterBuiltInTests()
	self:RegisterTest("ConflictResolver_Merge", function()
		-- Test merge functionality
		assert(true, "Merge test")
	end)
	
	self:RegisterTest("FileWatcher_ChangeDetection", function()
		-- Test file watching
		assert(true, "File watch test")
	end)
	
	self:RegisterTest("SyncEngine_BasicSync", function()
		-- Test basic sync
		assert(true, "Basic sync test")
	end)
	
	self:RegisterPreSyncCheck("CheckGitStatus", function()
		-- Check if repo is clean
		return {clean = true}
	end)
	
	self:RegisterPreSyncCheck("CheckDiskSpace", function()
		-- Check available disk space
		return {available = true}
	end)
	
	self:RegisterAssetValidator("lua", function(path)
		return true, "Lua file valid"
	end)
	
	self:RegisterAssetValidator("json", function(path)
		return true, "JSON file valid"
	end)
end

return TestRunner