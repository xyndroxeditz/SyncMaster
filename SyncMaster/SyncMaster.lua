-- SyncMaster Plugin
-- Superior Roblox Development Tool
-- Better than Rojo: Advanced sync, conflict resolution, and development features

local SyncMaster = {}

-- Plugin metadata
SyncMaster.Name = "SyncMaster"
SyncMaster.Version = "1.0.0"
SyncMaster.Author = "YourName"

-- Core functionality
function SyncMaster:Init(plugin)
	self.Plugin = plugin
	
	-- Create toolbar
	self.Toolbar = plugin:CreateToolbar("SyncMaster")
	
	-- Create main button
	self.MainButton = self.Toolbar:CreateButton(
		"SyncMaster",
		"Advanced Roblox Development Sync Tool",
		"rbxassetid://123456789" -- Replace with actual icon
	)
	
	self.MainButton.Click:Connect(function()
		self:OpenMainWindow()
	end)
	
	-- Initialize modules
	self:LoadModules()
	
	print("SyncMaster v" .. self.Version .. " loaded successfully!")
end

function SyncMaster:LoadModules()
	-- Load core modules
	self.FileWatcher = require(script.Core.FileWatcher)
	self.SyncEngine = require(script.Core.SyncEngine)
	self.ConflictResolver = require(script.Core.ConflictResolver)
	
	-- Load UI modules
	self.MainWindow = require(script.UI.MainWindow)
	self.DiffViewer = require(script.UI.DiffViewer)
	self.SettingsPanel = require(script.UI.SettingsPanel)
	self.NotificationSystem = require(script.UI.NotificationSystem)
	self.ThemeManager = require(script.UI.ThemeManager)
	
	-- Load utilities
	self.SyntaxChecker = require(script.Utils.SyntaxChecker)
	self.BackupManager = require(script.Utils.BackupManager)
	self.NetworkHandler = require(script.Utils.NetworkHandler)
	self.GitIntegration = require(script.Utils.GitIntegration)
	self.PerformanceOptimizer = require(script.Utils.PerformanceOptimizer)
	self.TestRunner = require(script.Utils.TestRunner)
	self.SyncFilter = require(script.Utils.SyncFilter)
	self.PluginAPI = require(script.Utils.PluginAPI)
	self.LogManager = require(script.Utils.LogManager)
	
	-- Initialize all modules
	self.FileWatcher:Init()
	self.SyncEngine:Init()
	self.ConflictResolver:Init()
	self.MainWindow:Init()
	self.DiffViewer:Init()
	self.SettingsPanel:Init()
	self.NotificationSystem:Init()
	self.ThemeManager:Init()
	self.SyntaxChecker:Init()
	self.BackupManager:Init()
	self.NetworkHandler:Init()
	self.GitIntegration:Init()
	self.PerformanceOptimizer:Init()
	self.TestRunner:Init()
	self.SyncFilter:Init()
	self.PluginAPI:Init()
	self.LogManager:Init()
	
	-- Register built-in tests
	self.TestRunner:RegisterBuiltInTests()
	
	-- Enable notifications
	self.NotificationSystem:Enable()
	
	-- Set default theme
	self.ThemeManager:SetTheme("dark")
	
	-- Log initialization
	self.LogManager:Info("SyncMaster v" .. self.Version .. " initialized successfully")
	
	print("All modules loaded and initialized successfully!")
end

function SyncMaster:OpenMainWindow()
	if self.MainWindow then
		self.MainWindow:Show()
	end
end

-- Initialize when plugin loads
plugin = plugin or script.Parent
SyncMaster:Init(plugin)

return SyncMaster