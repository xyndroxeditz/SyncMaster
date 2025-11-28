-- MainWindow Module
-- Main UI window for SyncMaster

local MainWindow = {}
MainWindow.Window = nil
MainWindow.Visible = false

function MainWindow:Init()
	-- Create main window GUI
	self:CreateWindow()
	print("MainWindow initialized")
end

function MainWindow:CreateWindow()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SyncMasterMain"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	
	-- Main frame
	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.new(0, 600, 0, 400)
	mainFrame.Position = UDim2.new(0.5, -300, 0.5, -200)
	mainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	mainFrame.BorderSizePixel = 0
	mainFrame.Parent = screenGui
	
	-- Add rounded corners
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = mainFrame
	
	-- Title bar
	local titleBar = Instance.new("Frame")
	titleBar.Name = "TitleBar"
	titleBar.Size = UDim2.new(1, 0, 0, 40)
	titleBar.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	titleBar.BorderSizePixel = 0
	titleBar.Parent = mainFrame
	
	local titleCorner = Instance.new("UICorner")
	titleCorner.CornerRadius = UDim.new(0, 8)
	titleCorner.Parent = titleBar
	
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -80, 1, 0)
	title.Position = UDim2.new(0, 20, 0, 0)
	title.BackgroundTransparency = 1
	title.Text = "SyncMaster - Advanced Roblox Sync"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextSize = 18
	title.Font = Enum.Font.GothamBold
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = titleBar
	
	-- Close button
	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 30, 0, 30)
	closeBtn.Position = UDim2.new(1, -35, 0, 5)
	closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
	closeBtn.BorderSizePixel = 0
	closeBtn.Text = "×"
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.TextSize = 20
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.Parent = titleBar
	
	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 4)
	closeCorner.Parent = closeBtn
	
	closeBtn.MouseButton1Click:Connect(function()
		self:Hide()
	end)
	
	-- Content area
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, -20, 1, -60)
	content.Position = UDim2.new(0, 10, 0, 50)
	content.BackgroundTransparency = 1
	content.Parent = mainFrame
	
	-- Sync button
	local syncBtn = Instance.new("TextButton")
	syncBtn.Name = "SyncButton"
	syncBtn.Size = UDim2.new(0, 200, 0, 50)
	syncBtn.Position = UDim2.new(0.5, -100, 0.1, 0)
	syncBtn.BackgroundColor3 = Color3.fromRGB(100, 200, 100)
	syncBtn.BorderSizePixel = 0
	syncBtn.Text = "🚀 SMART SYNC"
	syncBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	syncBtn.TextSize = 16
	syncBtn.Font = Enum.Font.GothamBold
	syncBtn.Parent = content
	
	local syncCorner = Instance.new("UICorner")
	syncCorner.CornerRadius = UDim.new(0, 8)
	syncCorner.Parent = syncBtn
	
	syncBtn.MouseButton1Click:Connect(function()
		-- Trigger sync
		print("Starting smart sync...")
	end)
	
	-- Status text
	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.Size = UDim2.new(1, 0, 0, 30)
	status.Position = UDim2.new(0, 0, 0.8, 0)
	status.BackgroundTransparency = 1
	status.Text = "Ready to sync"
	status.TextColor3 = Color3.fromRGB(200, 200, 200)
	status.TextSize = 14
	status.Font = Enum.Font.Gotham
	status.Parent = content
	
	self.Window = screenGui
	self.StatusLabel = status
end

function MainWindow:Show()
	if self.Window then
		self.Window.Parent = game:GetService("CoreGui")
		self.Visible = true
	end
end

function MainWindow:Hide()
	if self.Window then
		self.Window.Parent = nil
		self.Visible = false
	end
end

function MainWindow:UpdateStatus(message)
	if self.StatusLabel then
		self.StatusLabel.Text = message
	end
end

return MainWindow