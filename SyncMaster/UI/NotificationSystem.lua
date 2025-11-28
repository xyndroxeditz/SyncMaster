-- NotificationSystem Module
-- Advanced notification and toast message system

local NotificationSystem = {}

function NotificationSystem:Init()
	self.Notifications = {}
	self.MaxNotifications = 5
	self.NotificationDuration = 5 -- seconds
	self.Container = nil
	self:CreateContainer()
	print("NotificationSystem initialized")
end

function NotificationSystem:CreateContainer()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SyncMasterNotifications"
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 100
	
	local container = Instance.new("Frame")
	container.Name = "NotificationContainer"
	container.Size = UDim2.new(0, 350, 1, -20)
	container.Position = UDim2.new(1, -360, 0, 10)
	container.BackgroundTransparency = 1
	container.Parent = screenGui
	
	self.Container = container
	self.ScreenGui = screenGui
end

function NotificationSystem:Show(message, notifType, duration)
	notifType = notifType or "info"
	duration = duration or self.NotificationDuration
	
	-- Remove oldest notification if at capacity
	if #self.Notifications >= self.MaxNotifications then
		self:RemoveNotification(self.Notifications[1])
	end
	
	local notification = self:CreateNotification(message, notifType)
	table.insert(self.Notifications, notification)
	
	-- Auto-remove after duration
	delay(duration, function()
		self:RemoveNotification(notification)
	end)
	
	self:RepositionNotifications()
end

function NotificationSystem:CreateNotification(message, notifType)
	local colors = {
		info = Color3.fromRGB(52, 152, 219),
		success = Color3.fromRGB(46, 204, 113),
		warning = Color3.fromRGB(241, 196, 15),
		error = Color3.fromRGB(231, 76, 60)
	}
	
	local icons = {
		info = "ℹ",
		success = "✓",
		warning = "⚠",
		error = "✗"
	}
	
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 70)
	frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	frame.BorderSizePixel = 0
	frame.Parent = self.Container
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame
	
	-- Color accent
	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(0, 4, 1, 0)
	accent.BackgroundColor3 = colors[notifType] or colors.info
	accent.BorderSizePixel = 0
	accent.Parent = frame
	
	local accentCorner = Instance.new("UICorner")
	accentCorner.CornerRadius = UDim.new(0, 8)
	accentCorner.Parent = accent
	
	-- Icon
	local icon = Instance.new("TextLabel")
	icon.Size = UDim2.new(0, 40, 0, 40)
	icon.Position = UDim2.new(0, 15, 0, 15)
	icon.BackgroundColor3 = colors[notifType] or colors.info
	icon.Text = icons[notifType] or icons.info
	icon.TextColor3 = Color3.fromRGB(255, 255, 255)
	icon.TextSize = 24
	icon.Font = Enum.Font.GothamBold
	icon.BorderSizePixel = 0
	icon.Parent = frame
	
	local iconCorner = Instance.new("UICorner")
	iconCorner.CornerRadius = UDim.new(1, 0)
	iconCorner.Parent = icon
	
	-- Message
	local messageLabel = Instance.new("TextLabel")
	messageLabel.Size = UDim2.new(1, -70, 1, -20)
	messageLabel.Position = UDim2.new(0, 65, 0, 10)
	messageLabel.BackgroundTransparency = 1
	messageLabel.Text = message
	messageLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	messageLabel.TextSize = 14
	messageLabel.Font = Enum.Font.Gotham
	messageLabel.TextWrapped = true
	messageLabel.TextXAlignment = Enum.TextXAlignment.Left
	messageLabel.TextYAlignment = Enum.TextYAlignment.Top
	messageLabel.Parent = frame
	
	-- Close button
	local closeButton = Instance.new("TextButton")
	closeButton.Size = UDim2.new(0, 20, 0, 20)
	closeButton.Position = UDim2.new(1, -25, 0, 5)
	closeButton.BackgroundTransparency = 1
	closeButton.Text = "×"
	closeButton.TextColor3 = Color3.fromRGB(200, 200, 200)
	closeButton.TextSize = 20
	closeButton.Font = Enum.Font.GothamBold
	closeButton.Parent = frame
	
	closeButton.MouseButton1Click:Connect(function()
		self:RemoveNotification(frame)
	end)
	
	-- Slide in animation
	frame.Position = UDim2.new(1, 0, 0, 0)
	frame:TweenPosition(
		UDim2.new(0, 0, 0, 0),
		Enum.EasingDirection.Out,
		Enum.EasingStyle.Back,
		0.3,
		true
	)
	
	return frame
end

function NotificationSystem:RemoveNotification(notification)
	for i, notif in ipairs(self.Notifications) do
		if notif == notification then
			table.remove(self.Notifications, i)
			break
		end
	end
	
	if notification then
		-- Slide out animation
		notification:TweenPosition(
			UDim2.new(1, 0, notification.Position.Y.Scale, notification.Position.Y.Offset),
			Enum.EasingDirection.In,
			Enum.EasingStyle.Back,
			0.3,
			true,
			function()
				notification:Destroy()
			end
		)
	end
	
	self:RepositionNotifications()
end

function NotificationSystem:RepositionNotifications()
	local yOffset = 0
	for i, notification in ipairs(self.Notifications) do
		notification:TweenPosition(
			UDim2.new(0, 0, 0, yOffset),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quad,
			0.2,
			true
		)
		yOffset = yOffset + 80
	end
end

function NotificationSystem:ShowInfo(message, duration)
	self:Show(message, "info", duration)
end

function NotificationSystem:ShowSuccess(message, duration)
	self:Show(message, "success", duration)
end

function NotificationSystem:ShowWarning(message, duration)
	self:Show(message, "warning", duration)
end

function NotificationSystem:ShowError(message, duration)
	self:Show(message, "error", duration)
end

function NotificationSystem:ShowProgress(message, progress)
	-- Show progress notification
	local notification = self:CreateProgressNotification(message, progress)
	return notification
end

function NotificationSystem:CreateProgressNotification(message, progress)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 80)
	frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	frame.BorderSizePixel = 0
	frame.Parent = self.Container
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame
	
	local messageLabel = Instance.new("TextLabel")
	messageLabel.Size = UDim2.new(1, -20, 0, 30)
	messageLabel.Position = UDim2.new(0, 10, 0, 10)
	messageLabel.BackgroundTransparency = 1
	messageLabel.Text = message
	messageLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	messageLabel.TextSize = 14
	messageLabel.Font = Enum.Font.Gotham
	messageLabel.TextXAlignment = Enum.TextXAlignment.Left
	messageLabel.Parent = frame
	
	local progressBar = Instance.new("Frame")
	progressBar.Size = UDim2.new(1, -20, 0, 20)
	progressBar.Position = UDim2.new(0, 10, 0, 45)
	progressBar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	progressBar.BorderSizePixel = 0
	progressBar.Parent = frame
	
	local progressFill = Instance.new("Frame")
	progressFill.Size = UDim2.new(progress, 0, 1, 0)
	progressFill.BackgroundColor3 = Color3.fromRGB(52, 152, 219)
	progressFill.BorderSizePixel = 0
	progressFill.Parent = progressBar
	
	table.insert(self.Notifications, frame)
	self:RepositionNotifications()
	
	return {
		frame = frame,
		progressFill = progressFill,
		UpdateProgress = function(self, newProgress)
			self.progressFill:TweenSize(
				UDim2.new(newProgress, 0, 1, 0),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quad,
				0.2,
				true
			)
		end,
		Close = function(self)
			NotificationSystem:RemoveNotification(self.frame)
		end
	}
end

function NotificationSystem:ClearAll()
	for _, notification in ipairs(self.Notifications) do
		notification:Destroy()
	end
	self.Notifications = {}
end

function NotificationSystem:Enable()
	if self.ScreenGui then
		self.ScreenGui.Parent = game:GetService("CoreGui")
	end
end

function NotificationSystem:Disable()
	if self.ScreenGui then
		self.ScreenGui.Parent = nil
	end
end

return NotificationSystem