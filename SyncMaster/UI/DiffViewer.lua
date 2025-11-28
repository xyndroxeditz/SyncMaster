-- DiffViewer Module
-- Shows differences between file versions

local DiffViewer = {}
DiffViewer.Window = nil

function DiffViewer:Init()
	self:CreateWindow()
	print("DiffViewer initialized")
end

function DiffViewer:CreateWindow()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SyncMasterDiff"
	screenGui.ResetOnSpawn = false
	
	local mainFrame = Instance.new("Frame")
	mainFrame.Size = UDim2.new(0, 800, 0, 600)
	mainFrame.Position = UDim2.new(0.5, -400, 0.5, -300)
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
	title.Text = "File Differences"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextSize = 18
	title.Font = Enum.Font.GothamBold
	title.Parent = mainFrame
	
	-- Diff display area
	local diffFrame = Instance.new("Frame")
	diffFrame.Size = UDim2.new(1, -20, 1, -80)
	diffFrame.Position = UDim2.new(0, 10, 0, 50)
	diffFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	diffFrame.BorderSizePixel = 0
	diffFrame.Parent = mainFrame
	
	local diffScroll = Instance.new("ScrollingFrame")
	diffScroll.Size = UDim2.new(1, 0, 1, 0)
	diffScroll.BackgroundTransparency = 1
	diffScroll.ScrollBarThickness = 8
	diffScroll.Parent = diffFrame
	
	self.Window = screenGui
	self.DiffScroll = diffScroll
end

function DiffViewer:ShowDiff(localContent, remoteContent, filePath)
	if not self.Window then return end
	
	-- Clear previous diff
	for _, child in ipairs(self.DiffScroll:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	
	-- Generate diff
	local diffLines = self:GenerateDiff(localContent, remoteContent)
	
	-- Display diff
	local yPos = 0
	for i, line in ipairs(diffLines) do
		local lineLabel = Instance.new("TextLabel")
		lineLabel.Size = UDim2.new(1, 0, 0, 20)
		lineLabel.Position = UDim2.new(0, 0, 0, yPos)
		lineLabel.BackgroundTransparency = 1
		lineLabel.Text = line.text
		lineLabel.TextColor3 = line.color
		lineLabel.TextSize = 14
		lineLabel.Font = Enum.Font.Code
		lineLabel.TextXAlignment = Enum.TextXAlignment.Left
		lineLabel.Parent = self.DiffScroll
		
		yPos = yPos + 20
	end
	
	self.DiffScroll.CanvasSize = UDim2.new(0, 0, 0, yPos)
	
	-- Show window
	self.Window.Parent = game:GetService("CoreGui")
end

function DiffViewer:GenerateDiff(localContent, remoteContent)
	local diff = {}
	
	local localLines = self:SplitLines(localContent)
	local remoteLines = self:SplitLines(remoteContent)
	
	local maxLines = math.max(#localLines, #remoteLines)
	
	for i = 1, maxLines do
		local localLine = localLines[i]
		local remoteLine = remoteLines[i]
		
		if localLine and remoteLine then
			if localLine == remoteLine then
				table.insert(diff, {text = "  " .. localLine, color = Color3.fromRGB(200, 200, 200)})
			else
				table.insert(diff, {text = "- " .. localLine, color = Color3.fromRGB(255, 100, 100)})
				table.insert(diff, {text = "+ " .. remoteLine, color = Color3.fromRGB(100, 255, 100)})
			end
		elseif localLine then
			table.insert(diff, {text = "- " .. localLine, color = Color3.fromRGB(255, 100, 100)})
		elseif remoteLine then
			table.insert(diff, {text = "+ " .. remoteLine, color = Color3.fromRGB(100, 255, 100)})
		end
	end
	
	return diff
end

function DiffViewer:SplitLines(content)
	local lines = {}
	for line in content:gmatch("[^\r\n]+") do
		table.insert(lines, line)
	end
	return lines
end

function DiffViewer:Hide()
	if self.Window then
		self.Window.Parent = nil
	end
end

return DiffViewer