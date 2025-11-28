-- SettingsPanel Module
-- Configuration panel for SyncMaster settings

local SettingsPanel = {}
SettingsPanel.Window = nil

function SettingsPanel:Init()
	self:CreateWindow()
	print("SettingsPanel initialized")
end

function SettingsPanel:CreateWindow()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SyncMasterSettings"
	screenGui.ResetOnSpawn = false
	
	local mainFrame = Instance.new("Frame")
	mainFrame.Size = UDim2.new(0, 400, 0, 500)
	mainFrame.Position = UDim2.new(0.5, -200, 0.5, -250)
	mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	mainFrame.BorderSizePixel = 0
	mainFrame.Parent = screenGui
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = mainFrame
	
	-- Title
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 40)
	title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	title.BorderSizePixel = 0
	title.Text = "SyncMaster Settings"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextSize = 18
	title.Font = Enum.Font.GothamBold
	title.Parent = mainFrame
	
	-- Settings container
	local settingsFrame = Instance.new("ScrollingFrame")
	settingsFrame.Size = UDim2.new(1, -20, 1, -80)
	settingsFrame.Position = UDim2.new(0, 10, 0, 50)
	settingsFrame.BackgroundTransparency = 1
	settingsFrame.ScrollBarThickness = 8
	settingsFrame.Parent = mainFrame
	
	-- Auto-sync toggle
	local autoSyncLabel = Instance.new("TextLabel")
	autoSyncLabel.Size = UDim2.new(1, 0, 0, 30)
	autoSyncLabel.Position = UDim2.new(0, 0, 0, 0)
	autoSyncLabel.BackgroundTransparency = 1
	autoSyncLabel.Text = "Auto-Sync Enabled"
	autoSyncLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	autoSyncLabel.TextSize = 14
	autoSyncLabel.Font = Enum.Font.Gotham
	autoSyncLabel.TextXAlignment = Enum.TextXAlignment.Left
	autoSyncLabel.Parent = settingsFrame
	
	local autoSyncToggle = Instance.new("TextButton")
	autoSyncToggle.Size = UDim2.new(0, 50, 0, 25)
	autoSyncToggle.Position = UDim2.new(1, -60, 0, 2.5)
	autoSyncToggle.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
	autoSyncToggle.BorderSizePixel = 0
	autoSyncToggle.Text = "ON"
	autoSyncToggle.TextColor3 = Color3.fromRGB(0, 0, 0)
	autoSyncToggle.TextSize = 12
	autoSyncToggle.Font = Enum.Font.GothamBold
	autoSyncToggle.Parent = autoSyncLabel
	
	autoSyncToggle.MouseButton1Click:Connect(function()
		self:ToggleAutoSync(autoSyncToggle)
	end)
	
	-- Conflict resolution strategy
	local strategyLabel = Instance.new("TextLabel")
	strategyLabel.Size = UDim2.new(1, 0, 0, 30)
	strategyLabel.Position = UDim2.new(0, 0, 0, 40)
	strategyLabel.BackgroundTransparency = 1
	strategyLabel.Text = "Conflict Resolution: Smart Merge"
	strategyLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	strategyLabel.TextSize = 14
	strategyLabel.Font = Enum.Font.Gotham
	strategyLabel.TextXAlignment = Enum.TextXAlignment.Left
	strategyLabel.Parent = settingsFrame
	
	local strategyButton = Instance.new("TextButton")
	strategyButton.Size = UDim2.new(0, 100, 0, 25)
	strategyButton.Position = UDim2.new(1, -110, 0, 42.5)
	strategyButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	strategyButton.BorderSizePixel = 0
	strategyButton.Text = "Change"
	strategyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	strategyButton.TextSize = 12
	strategyButton.Font = Enum.Font.Gotham
	strategyButton.Parent = settingsFrame
	
	strategyButton.MouseButton1Click:Connect(function()
		self:CycleStrategy(strategyLabel)
	end)
	
	-- Backup settings
	local backupLabel = Instance.new("TextLabel")
	backupLabel.Size = UDim2.new(1, 0, 0, 30)
	backupLabel.Position = UDim2.new(0, 0, 0, 80)
	backupLabel.BackgroundTransparency = 1
	backupLabel.Text = "Create Backups: Enabled"
	backupLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	backupLabel.TextSize = 14
	backupLabel.Font = Enum.Font.Gotham
	backupLabel.TextXAlignment = Enum.TextXAlignment.Left
	backupLabel.Parent = settingsFrame
	
	local backupToggle = Instance.new("TextButton")
	backupToggle.Size = UDim2.new(0, 50, 0, 25)
	backupToggle.Position = UDim2.new(1, -60, 0, 82.5)
	backupToggle.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
	backupToggle.BorderSizePixel = 0
	backupToggle.Text = "ON"
	backupToggle.TextColor3 = Color3.fromRGB(0, 0, 0)
	backupToggle.TextSize = 12
	backupToggle.Font = Enum.Font.GothamBold
	backupToggle.Parent = backupLabel
	
	backupToggle.MouseButton1Click:Connect(function()
		self:ToggleBackup(backupToggle)
	end)
	
	-- Save button
	local saveButton = Instance.new("TextButton")
	saveButton.Size = UDim2.new(0, 100, 0, 30)
	saveButton.Position = UDim2.new(0.5, -50, 1, -40)
	saveButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	saveButton.BorderSizePixel = 0
	saveButton.Text = "Save Settings"
	saveButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	saveButton.TextSize = 14
	saveButton.Font = Enum.Font.Gotham
	saveButton.Parent = mainFrame
	
	saveButton.MouseButton1Click:Connect(function()
		self:SaveSettings()
		self:Hide()
	end)
	
	settingsFrame.CanvasSize = UDim2.new(0, 0, 0, 120)
	
	self.Window = screenGui
	self.AutoSyncToggle = autoSyncToggle
	self.StrategyLabel = strategyLabel
	self.BackupToggle = backupToggle
end

function SettingsPanel:ToggleAutoSync(toggle)
	local isOn = toggle.Text == "ON"
	toggle.Text = isOn and "OFF" or "ON"
	toggle.BackgroundColor3 = isOn and Color3.fromRGB(255, 100, 100) or Color3.fromRGB(100, 255, 100)
	-- TODO: Update actual setting
end

function SettingsPanel:CycleStrategy(label)
	local strategies = {"Smart Merge", "Prefer Local", "Prefer Remote", "Manual"}
	local current = label.Text:match("Conflict Resolution: (.+)")
	local index = table.find(strategies, current) or 1
	local nextIndex = index % #strategies + 1
	label.Text = "Conflict Resolution: " .. strategies[nextIndex]
	-- TODO: Update actual setting
end

function SettingsPanel:ToggleBackup(toggle)
	local isOn = toggle.Text == "ON"
	toggle.Text = isOn and "OFF" or "ON"
	toggle.BackgroundColor3 = isOn and Color3.fromRGB(255, 100, 100) or Color3.fromRGB(100, 255, 100)
	-- TODO: Update actual setting
end

function SettingsPanel:SaveSettings()
	-- TODO: Save settings to storage
	print("Settings saved")
end

function SettingsPanel:Show()
	if self.Window then
		self.Window.Parent = game:GetService("CoreGui")
	end
end

function SettingsPanel:Hide()
	if self.Window then
		self.Window.Parent = nil
	end
end

return SettingsPanel