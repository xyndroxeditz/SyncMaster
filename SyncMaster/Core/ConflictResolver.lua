-- ConflictResolver Module
-- Advanced conflict resolution with AI-assisted merging, semantic analysis, and history tracking

local ConflictResolver = {}
ConflictResolver.ConflictHistory = {}
ConflictResolver.UndoStack = {}

function ConflictResolver:Init()
	self.MergeStrategies = {
		["overwrite"] = self.OverwriteStrategy,
		["merge"] = self.MergeStrategy,
		["manual"] = self.ManualStrategy,
		["smartmerge"] = self.AIAssistedMerge,
		["semantic"] = self.SemanticMerge,
		["threeway"] = self.ThreeWayMerge
	}
	self.MaxHistorySize = 50
	self.SemanticAnalysisEnabled = true
	print("ConflictResolver initialized with AI-assisted merging")
end

function ConflictResolver:ResolveConflict(conflict, strategy)
	-- Record conflict in history
	self:RecordConflict(conflict)
	
	local resolveFunc = self.MergeStrategies[strategy or "smartmerge"]
	local result, confidence
	
	if resolveFunc then
		result, confidence = resolveFunc(self, conflict)
	else
		warn("Unknown merge strategy: " .. strategy)
		result, confidence = self.AIAssistedMerge(self, conflict)
	end
	
	-- Push to undo stack
	if result and type(result) == "string" then
		self:PushUndo(conflict.path, conflict.localContent, result)
	end
	
	return result, confidence
end

function ConflictResolver:OverwriteStrategy(conflict)
	-- Always use the newer version
	if conflict.localTime > conflict.remoteTime then
		return conflict.localContent
	else
		return conflict.remoteContent
	end
end

function ConflictResolver:MergeStrategy(conflict)
	-- Attempt intelligent merge
	local localLines = self:SplitLines(conflict.localContent)
	local remoteLines = self:SplitLines(conflict.remoteContent)
	
	-- Simple merge: prefer local changes, append remote additions
	local merged = {}
	local maxLines = math.max(#localLines, #remoteLines)
	
	for i = 1, maxLines do
		if localLines[i] and remoteLines[i] then
			-- Both have content, check if different
			if localLines[i] ~= remoteLines[i] then
				-- Conflict: use local version with marker
				table.insert(merged, localLines[i] .. " -- CONFLICT: " .. remoteLines[i])
			else
				table.insert(merged, localLines[i])
			end
		elseif localLines[i] then
			table.insert(merged, localLines[i])
		elseif remoteLines[i] then
			table.insert(merged, remoteLines[i])
		end
	end
	
	return table.concat(merged, "\n")
end

function ConflictResolver:ManualStrategy(conflict)
	-- Return conflict for manual resolution
	return {
		type = "manual",
		localContent = conflict.localContent,
		remoteContent = conflict.remoteContent,
		path = conflict.path
	}
end

function ConflictResolver:SplitLines(content)
	local lines = {}
	for line in content:gmatch("[^\r\n]+") do
		table.insert(lines, line)
	end
	return lines
end

-- Advanced AI-Assisted Merge with semantic understanding
function ConflictResolver:AIAssistedMerge(conflict)
	local localLines = self:SplitLines(conflict.localContent)
	local remoteLines = self:SplitLines(conflict.remoteContent)
	
	local merged = {}
	local confidence = 1.0
	local i, j = 1, 1
	
	while i <= #localLines or j <= #remoteLines do
		local localLine = localLines[i]
		local remoteLine = remoteLines[j]
		
		if localLine == remoteLine then
			table.insert(merged, localLine)
			i = i + 1
			j = j + 1
		elseif self:IsComment(localLine) and self:IsComment(remoteLine) then
			-- Both are comments, prefer more descriptive
			table.insert(merged, #localLine > #remoteLine and localLine or remoteLine)
			i = i + 1
			j = j + 1
			confidence = confidence * 0.95
		elseif self:IsWhitespace(localLine) and not self:IsWhitespace(remoteLine) then
			table.insert(merged, remoteLine)
			i = i + 1
			j = j + 1
		elseif not self:IsWhitespace(localLine) and self:IsWhitespace(remoteLine) then
			table.insert(merged, localLine)
			i = i + 1
			j = j + 1
		elseif self:AreSemanticallyEquivalent(localLine, remoteLine) then
			table.insert(merged, self:ChooseCleanerSyntax(localLine, remoteLine))
			i = i + 1
			j = j + 1
			confidence = confidence * 0.98
		else
			-- Real conflict - use heuristics
			if localLine and remoteLine then
				table.insert(merged, localLine)
				table.insert(merged, remoteLine)
				confidence = confidence * 0.8
			else
				table.insert(merged, localLine or remoteLine)
			end
			i = i + 1
			j = j + 1
		end
	end
	
	return table.concat(merged, "\n"), confidence
end

-- Semantic merge based on code structure
function ConflictResolver:SemanticMerge(conflict)
	local localFuncs = self:ExtractFunctions(conflict.localContent)
	local remoteFuncs = self:ExtractFunctions(conflict.remoteContent)
	
	local merged = {}
	local allFuncs = {}
	
	for name, code in pairs(localFuncs) do
		allFuncs[name] = code
	end
	
	for name, code in pairs(remoteFuncs) do
		if not allFuncs[name] then
			allFuncs[name] = code
		else
			allFuncs[name] = self:MergeFunctionBodies(allFuncs[name], code)
		end
	end
	
	for name, code in pairs(allFuncs) do
		table.insert(merged, code)
		table.insert(merged, "")
	end
	
	return table.concat(merged, "\n"), 0.85
end

-- Git-style three-way merge
function ConflictResolver:ThreeWayMerge(conflict)
	local ancestor = self:FindCommonAncestor(conflict.path)
	if not ancestor then
		return self:MergeStrategy(conflict), 0.7
	end
	
	local ancestorLines = self:SplitLines(ancestor)
	local localLines = self:SplitLines(conflict.localContent)
	local remoteLines = self:SplitLines(conflict.remoteContent)
	
	local merged = {}
	local maxLines = math.max(#ancestorLines, #localLines, #remoteLines)
	
	for i = 1, maxLines do
		local ancestorLine = ancestorLines[i]
		local localLine = localLines[i]
		local remoteLine = remoteLines[i]
		
		if localLine == remoteLine then
			table.insert(merged, localLine or "")
		elseif localLine == ancestorLine then
			table.insert(merged, remoteLine or "")
		elseif remoteLine == ancestorLine then
			table.insert(merged, localLine or "")
		else
			table.insert(merged, remoteLine or localLine or "")
		end
	end
	
	return table.concat(merged, "\n"), 0.9
end

-- Conflict history and undo management
function ConflictResolver:RecordConflict(conflict)
	table.insert(self.ConflictHistory, {
		path = conflict.path,
		localContent = conflict.localContent,
		remoteContent = conflict.remoteContent,
		timestamp = os.time(),
		resolved = false
	})
	
	if #self.ConflictHistory > self.MaxHistorySize then
		table.remove(self.ConflictHistory, 1)
	end
end

function ConflictResolver:PushUndo(filePath, before, after)
	table.insert(self.UndoStack, {
		filePath = filePath,
		before = before,
		after = after,
		timestamp = os.time()
	})
	
	if #self.UndoStack > 20 then
		table.remove(self.UndoStack, 1)
	end
end

function ConflictResolver:Undo()
	if #self.UndoStack == 0 then
		return nil, "Nothing to undo"
	end
	
	local lastChange = table.remove(self.UndoStack)
	return lastChange.before, lastChange.filePath
end

function ConflictResolver:FindCommonAncestor(filePath)
	for i = #self.ConflictHistory, 1, -1 do
		if self.ConflictHistory[i].path == filePath then
			return self.ConflictHistory[i].localContent
		end
	end
	return nil
end

-- Helper functions for semantic analysis
function ConflictResolver:IsComment(line)
	return line and (line:match("^%s*%-%-") ~= nil)
end

function ConflictResolver:IsWhitespace(line)
	return not line or line:match("^%s*$") ~= nil
end

function ConflictResolver:AreSemanticallyEquivalent(line1, line2)
	if not line1 or not line2 then return false end
	local clean1 = line1:gsub("%s+", "")
	local clean2 = line2:gsub("%s+", "")
	return clean1 == clean2
end

function ConflictResolver:ChooseCleanerSyntax(line1, line2)
	local indent1 = line1:match("^(%s*)")
	local indent2 = line2:match("^(%s*)")
	
	if indent1:match("\t") and not indent2:match("\t") then
		return line2
	elseif indent2:match("\t") and not indent1:match("\t") then
		return line1
	end
	
	return line1
end

function ConflictResolver:ExtractFunctions(content)
	local functions = {}
	local lines = self:SplitLines(content)
	local currentFunc = nil
	local funcLines = {}
	
	for _, line in ipairs(lines) do
		if line:match("^function%s+([%w_:]+)") then
			if currentFunc then
				functions[currentFunc] = table.concat(funcLines, "\n")
			end
			currentFunc = line:match("^function%s+([%w_:]+)")
			funcLines = {line}
		elseif currentFunc then
			table.insert(funcLines, line)
			if line:match("^end%s*$") then
				functions[currentFunc] = table.concat(funcLines, "\n")
				currentFunc = nil
				funcLines = {}
			end
		end
	end
	
	return functions
end

function ConflictResolver:MergeFunctionBodies(func1, func2)
	local lines1 = self:SplitLines(func1)
	local lines2 = self:SplitLines(func2)
	local merged = {}
	local seen = {}
	
	for _, line in ipairs(lines1) do
		if not seen[line] then
			table.insert(merged, line)
			seen[line] = true
		end
	end
	
	for _, line in ipairs(lines2) do
		if not seen[line] and not line:match("^function") and not line:match("^end%s*$") then
			table.insert(merged, line)
		end
	end
	
	return table.concat(merged, "\n")
end

function ConflictResolver:GetConflictHistory()
	return self.ConflictHistory
end

return ConflictResolver