-- ThemeManager Module
-- Advanced theme system with dark/light modes and customization

local ThemeManager = {}

function ThemeManager:Init()
	self.CurrentTheme = "dark"
	self.CustomThemes = {}
	self:LoadDefaultThemes()
	print("ThemeManager initialized")
end

function ThemeManager:LoadDefaultThemes()
	self.Themes = {
		dark = {
			name = "Dark",
			background = Color3.fromRGB(30, 30, 30),
			surface = Color3.fromRGB(40, 40, 40),
			primary = Color3.fromRGB(52, 152, 219),
			secondary = Color3.fromRGB(155, 89, 182),
			accent = Color3.fromRGB(46, 204, 113),
			error = Color3.fromRGB(231, 76, 60),
			warning = Color3.fromRGB(241, 196, 15),
			success = Color3.fromRGB(46, 204, 113),
			text = Color3.fromRGB(255, 255, 255),
			textSecondary = Color3.fromRGB(200, 200, 200),
			textDisabled = Color3.fromRGB(120, 120, 120),
			border = Color3.fromRGB(60, 60, 60),
			shadow = Color3.fromRGB(0, 0, 0)
		},
		light = {
			name = "Light",
			background = Color3.fromRGB(245, 245, 245),
			surface = Color3.fromRGB(255, 255, 255),
			primary = Color3.fromRGB(41, 128, 185),
			secondary = Color3.fromRGB(142, 68, 173),
			accent = Color3.fromRGB(39, 174, 96),
			error = Color3.fromRGB(192, 57, 43),
			warning = Color3.fromRGB(243, 156, 18),
			success = Color3.fromRGB(39, 174, 96),
			text = Color3.fromRGB(30, 30, 30),
			textSecondary = Color3.fromRGB(100, 100, 100),
			textDisabled = Color3.fromRGB(180, 180, 180),
			border = Color3.fromRGB(220, 220, 220),
			shadow = Color3.fromRGB(0, 0, 0)
		},
		nord = {
			name = "Nord",
			background = Color3.fromRGB(46, 52, 64),
			surface = Color3.fromRGB(59, 66, 82),
			primary = Color3.fromRGB(136, 192, 208),
			secondary = Color3.fromRGB(180, 142, 173),
			accent = Color3.fromRGB(163, 190, 140),
			error = Color3.fromRGB(191, 97, 106),
			warning = Color3.fromRGB(235, 203, 139),
			success = Color3.fromRGB(163, 190, 140),
			text = Color3.fromRGB(236, 239, 244),
			textSecondary = Color3.fromRGB(216, 222, 233),
			textDisabled = Color3.fromRGB(129, 161, 193),
			border = Color3.fromRGB(76, 86, 106),
			shadow = Color3.fromRGB(0, 0, 0)
		},
		dracula = {
			name = "Dracula",
			background = Color3.fromRGB(40, 42, 54),
			surface = Color3.fromRGB(68, 71, 90),
			primary = Color3.fromRGB(139, 233, 253),
			secondary = Color3.fromRGB(189, 147, 249),
			accent = Color3.fromRGB(80, 250, 123),
			error = Color3.fromRGB(255, 85, 85),
			warning = Color3.fromRGB(241, 250, 140),
			success = Color3.fromRGB(80, 250, 123),
			text = Color3.fromRGB(248, 248, 242),
			textSecondary = Color3.fromRGB(191, 191, 175),
			textDisabled = Color3.fromRGB(98, 114, 164),
			border = Color3.fromRGB(98, 114, 164),
			shadow = Color3.fromRGB(0, 0, 0)
		}
	}
end

function ThemeManager:SetTheme(themeName)
	if not self.Themes[themeName] then
		warn("Theme not found: " .. themeName)
		return false
	end
	
	self.CurrentTheme = themeName
	self:ApplyTheme()
	print("Theme changed to: " .. themeName)
	return true
end

function ThemeManager:GetTheme(themeName)
	themeName = themeName or self.CurrentTheme
	return self.Themes[themeName]
end

function ThemeManager:GetCurrentTheme()
	return self.Themes[self.CurrentTheme]
end

function ThemeManager:GetAvailableThemes()
	local themes = {}
	for name, theme in pairs(self.Themes) do
		table.insert(themes, {
			id = name,
			name = theme.name
		})
	end
	return themes
end

function ThemeManager:CreateCustomTheme(name, colors)
	self.CustomThemes[name] = colors
	self.Themes[name] = colors
	print("Custom theme created: " .. name)
end

function ThemeManager:ApplyTheme()
	-- This would apply theme to all UI elements
	-- In a real implementation, this would update all plugin windows
	local theme = self:GetCurrentTheme()
	
	-- Notify all UI components to update
	print("Applying theme: " .. theme.name)
	
	-- Update color settings
	for colorName, color in pairs(theme) do
		if type(color) == "userdata" and color.ClassName == "Color3" then
			-- Apply color
		end
	end
end

function ThemeManager:GetColor(colorName)
	local theme = self:GetCurrentTheme()
	return theme[colorName] or Color3.fromRGB(255, 255, 255)
end

function ThemeManager:ApplyToFrame(frame, styleType)
	local theme = self:GetCurrentTheme()
	
	if styleType == "background" then
		frame.BackgroundColor3 = theme.background
	elseif styleType == "surface" then
		frame.BackgroundColor3 = theme.surface
	elseif styleType == "primary" then
		frame.BackgroundColor3 = theme.primary
	end
	
	-- Update text elements
	for _, child in ipairs(frame:GetDescendants()) do
		if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
			child.TextColor3 = theme.text
		end
	end
end

function ThemeManager:ApplyToButton(button, variant)
	local theme = self:GetCurrentTheme()
	variant = variant or "primary"
	
	if variant == "primary" then
		button.BackgroundColor3 = theme.primary
		button.TextColor3 = Color3.fromRGB(255, 255, 255)
	elseif variant == "secondary" then
		button.BackgroundColor3 = theme.secondary
		button.TextColor3 = Color3.fromRGB(255, 255, 255)
	elseif variant == "danger" then
		button.BackgroundColor3 = theme.error
		button.TextColor3 = Color3.fromRGB(255, 255, 255)
	elseif variant == "success" then
		button.BackgroundColor3 = theme.success
		button.TextColor3 = Color3.fromRGB(255, 255, 255)
	end
	
	-- Hover effect
	button.MouseEnter:Connect(function()
		local current = button.BackgroundColor3
		button.BackgroundColor3 = Color3.new(
			math.min(current.R + 0.1, 1),
			math.min(current.G + 0.1, 1),
			math.min(current.B + 0.1, 1)
		)
	end)
	
	button.MouseLeave:Connect(function()
		self:ApplyToButton(button, variant)
	end)
end

function ThemeManager:GetFont(fontType)
	local fonts = {
		heading = Enum.Font.GothamBold,
		body = Enum.Font.Gotham,
		code = Enum.Font.Code,
		mono = Enum.Font.RobotoMono
	}
	
	return fonts[fontType] or Enum.Font.Gotham
end

function ThemeManager:GetFontSize(sizeType)
	local sizes = {
		small = 12,
		medium = 14,
		large = 16,
		xlarge = 18,
		heading = 20
	}
	
	return sizes[sizeType] or 14
end

function ThemeManager:ExportTheme(themeName)
	local theme = self.Themes[themeName]
	if not theme then return nil end
	
	local export = {}
	for key, value in pairs(theme) do
		if type(value) == "userdata" then
			export[key] = {
				R = value.R,
				G = value.G,
				B = value.B
			}
		else
			export[key] = value
		end
	end
	
	return game:GetService("HttpService"):JSONEncode(export)
end

function ThemeManager:ImportTheme(themeName, jsonData)
	local success, data = pcall(function()
		return game:GetService("HttpService"):JSONDecode(jsonData)
	end)
	
	if not success then
		warn("Failed to import theme: Invalid JSON")
		return false
	end
	
	local theme = {}
	for key, value in pairs(data) do
		if type(value) == "table" and value.R then
			theme[key] = Color3.new(value.R, value.G, value.B)
		else
			theme[key] = value
		end
	end
	
	self:CreateCustomTheme(themeName, theme)
	return true
end

return ThemeManager