-- BackupManager Module
-- Manages file backups during sync operations

local BackupManager = {}

function BackupManager:Init()
	self.BackupDir = "SyncMaster_Backups"
	self.MaxBackups = 10
	print("BackupManager initialized")
end

function BackupManager:CreateBackup(filePath, content)
	if not self:IsBackupEnabled() then return end
	
	local timestamp = os.date("%Y%m%d_%H%M%S")
	local backupName = filePath:gsub("/", "_"):gsub("\\", "_") .. "_" .. timestamp .. ".backup"
	local backupPath = self.BackupDir .. "/" .. backupName
	
	-- TODO: Write content to backupPath
	print("Created backup: " .. backupPath)
	
	self:CleanOldBackups()
	
	return backupPath
end

function BackupManager:RestoreBackup(backupPath)
	-- TODO: Read backup content and restore to original location
	print("Restored from backup: " .. backupPath)
end

function BackupManager:ListBackups(filePath)
	local backups = {}
	-- TODO: List all backups for the given file
	return backups
end

function BackupManager:CleanOldBackups()
	local backups = self:GetAllBackups()
	if #backups <= self.MaxBackups then return end
	
	-- Sort by timestamp (newest first)
	table.sort(backups, function(a, b)
		return a.timestamp > b.timestamp
	end)
	
	-- Remove oldest backups
	for i = self.MaxBackups + 1, #backups do
		-- TODO: Delete backup file
		print("Deleted old backup: " .. backups[i].path)
	end
end

function BackupManager:GetAllBackups()
	local backups = {}
	-- TODO: Scan backup directory and return list with timestamps
	return backups
end

function BackupManager:IsBackupEnabled()
	-- TODO: Check settings
	return true
end

function BackupManager:SetMaxBackups(count)
	self.MaxBackups = count
end

return BackupManager