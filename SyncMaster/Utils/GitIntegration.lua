-- GitIntegration Module
-- Advanced Git integration for version control workflow

local GitIntegration = {}
GitIntegration.HttpService = game:GetService("HttpService")

function GitIntegration:Init()
	self.GitPath = "git" -- Command path
	self.AutoCommit = false
	self.CurrentBranch = "main"
	self.CommitHistory = {}
	self.StagedFiles = {}
	print("GitIntegration initialized")
end

function GitIntegration:IsGitRepository(path)
	-- Check if directory is a Git repository
	-- TODO: Implement actual file system check
	return true
end

function GitIntegration:InitRepository(path)
	-- Initialize new Git repository
	local command = string.format('%s init "%s"', self.GitPath, path)
	return self:ExecuteGitCommand(command)
end

function GitIntegration:Clone(repoUrl, targetPath)
	local command = string.format('%s clone "%s" "%s"', self.GitPath, repoUrl, targetPath)
	return self:ExecuteGitCommand(command)
end

function GitIntegration:GetCurrentBranch(path)
	local command = string.format('%s -C "%s" branch --show-current', self.GitPath, path)
	local success, result = self:ExecuteGitCommand(command)
	if success then
		self.CurrentBranch = result:gsub("%s+", "")
	end
	return self.CurrentBranch
end

function GitIntegration:CreateBranch(branchName, path)
	local command = string.format('%s -C "%s" checkout -b %s', self.GitPath, path, branchName)
	return self:ExecuteGitCommand(command)
end

function GitIntegration:SwitchBranch(branchName, path)
	local command = string.format('%s -C "%s" checkout %s', self.GitPath, path, branchName)
	local success, result = self:ExecuteGitCommand(command)
	if success then
		self.CurrentBranch = branchName
	end
	return success, result
end

function GitIntegration:GetBranches(path)
	local command = string.format('%s -C "%s" branch --list', self.GitPath, path)
	local success, result = self:ExecuteGitCommand(command)
	if success then
		local branches = {}
		for branch in result:gmatch("[^\r\n]+") do
			local cleanBranch = branch:gsub("%*", ""):gsub("^%s+", ""):gsub("%s+$", "")
			if cleanBranch ~= "" then
				table.insert(branches, cleanBranch)
			end
		end
		return branches
	end
	return {}
end

function GitIntegration:GetStatus(path)
	local command = string.format('%s -C "%s" status --porcelain', self.GitPath, path)
	local success, result = self:ExecuteGitCommand(command)
	if success then
		return self:ParseGitStatus(result)
	end
	return {}
end

function GitIntegration:ParseGitStatus(statusOutput)
	local status = {
		modified = {},
		added = {},
		deleted = {},
		untracked = {}
	}
	
	for line in statusOutput:gmatch("[^\r\n]+") do
		local statusCode = line:sub(1, 2)
		local filePath = line:sub(4)
		
		if statusCode:match("M") then
			table.insert(status.modified, filePath)
		elseif statusCode:match("A") then
			table.insert(status.added, filePath)
		elseif statusCode:match("D") then
			table.insert(status.deleted, filePath)
		elseif statusCode:match("%?") then
			table.insert(status.untracked, filePath)
		end
	end
	
	return status
end

function GitIntegration:Stage(files, path)
	if type(files) == "string" then
		files = {files}
	end
	
	for _, file in ipairs(files) do
		local command = string.format('%s -C "%s" add "%s"', self.GitPath, path, file)
		local success = self:ExecuteGitCommand(command)
		if success then
			table.insert(self.StagedFiles, file)
		end
	end
	
	return true
end

function GitIntegration:StageAll(path)
	local command = string.format('%s -C "%s" add -A', self.GitPath, path)
	return self:ExecuteGitCommand(command)
end

function GitIntegration:Unstage(files, path)
	if type(files) == "string" then
		files = {files}
	end
	
	for _, file in ipairs(files) do
		local command = string.format('%s -C "%s" reset HEAD "%s"', self.GitPath, path, file)
		self:ExecuteGitCommand(command)
	end
	
	return true
end

function GitIntegration:Commit(message, path, options)
	options = options or {}
	local author = options.author or ""
	
	local command = string.format('%s -C "%s" commit -m "%s"', self.GitPath, path, message)
	if author ~= "" then
		command = command .. string.format(' --author="%s"', author)
	end
	
	local success, result = self:ExecuteGitCommand(command)
	if success then
		table.insert(self.CommitHistory, {
			message = message,
			timestamp = os.time(),
			branch = self.CurrentBranch
		})
	end
	
	return success, result
end

function GitIntegration:AutoCommitChanges(files, path)
	if not self.AutoCommit then return false end
	
	self:Stage(files, path)
	local message = string.format("Auto-sync: %d file(s) changed", #files)
	return self:Commit(message, path)
end

function GitIntegration:Push(remoteName, branchName, path)
	remoteName = remoteName or "origin"
	branchName = branchName or self.CurrentBranch
	
	local command = string.format('%s -C "%s" push %s %s', self.GitPath, path, remoteName, branchName)
	return self:ExecuteGitCommand(command)
end

function GitIntegration:Pull(remoteName, branchName, path)
	remoteName = remoteName or "origin"
	branchName = branchName or self.CurrentBranch
	
	local command = string.format('%s -C "%s" pull %s %s', self.GitPath, path, remoteName, branchName)
	return self:ExecuteGitCommand(command)
end

function GitIntegration:GetCommitHistory(path, limit)
	limit = limit or 20
	local command = string.format('%s -C "%s" log --oneline -n %d', self.GitPath, path, limit)
	local success, result = self:ExecuteGitCommand(command)
	
	if success then
		local commits = {}
		for line in result:gmatch("[^\r\n]+") do
			local hash, message = line:match("^(%w+)%s+(.+)$")
			if hash then
				table.insert(commits, {
					hash = hash,
					message = message
				})
			end
		end
		return commits
	end
	
	return {}
end

function GitIntegration:GetDiff(filePath, path)
	local command = string.format('%s -C "%s" diff "%s"', self.GitPath, path, filePath)
	return self:ExecuteGitCommand(command)
end

function GitIntegration:ResolveConflict(filePath, resolution, path)
	-- Mark conflict as resolved
	local command = string.format('%s -C "%s" add "%s"', self.GitPath, path, filePath)
	return self:ExecuteGitCommand(command)
end

function GitIntegration:Merge(branchName, path)
	local command = string.format('%s -C "%s" merge %s', self.GitPath, path, branchName)
	return self:ExecuteGitCommand(command)
end

function GitIntegration:MergeAbort(path)
	local command = string.format('%s -C "%s" merge --abort', self.GitPath, path)
	return self:ExecuteGitCommand(command)
end

function GitIntegration:Revert(commitHash, path)
	local command = string.format('%s -C "%s" revert %s --no-edit', self.GitPath, path, commitHash)
	return self:ExecuteGitCommand(command)
end

function GitIntegration:Reset(mode, path)
	mode = mode or "soft"
	local command = string.format('%s -C "%s" reset --%s HEAD~1', self.GitPath, path, mode)
	return self:ExecuteGitCommand(command)
end

function GitIntegration:ExecuteGitCommand(command)
	-- Simulate Git command execution
	-- In real implementation, this would use external process execution
	print("Executing Git command: " .. command)
	return true, "Command executed successfully"
end

function GitIntegration:SetAutoCommit(enabled)
	self.AutoCommit = enabled
end

function GitIntegration:GetAutoCommit()
	return self.AutoCommit
end

return GitIntegration