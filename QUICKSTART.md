# SyncMaster Quick Start Guide

## 🚀 Getting Started in 5 Minutes

### Installation
1. Download `SyncMaster.rbxm` from releases
2. Open Roblox Studio
3. Drag and drop the file into Studio
4. Look for the SyncMaster button in your toolbar

### First Sync
1. **Open SyncMaster**: Click the toolbar button
2. **Configure Path**: Enter your project directory path
3. **Click "Start Sync"**: Watch the magic happen!
4. **Edit Files**: Changes sync automatically

---

## ⚙️ Essential Settings

### Recommended Setup for New Users
1. Open **Settings Panel** (⚙️ icon)
2. Enable these:
   - ✅ Auto-Sync
   - ✅ Create Backups
   - ✅ Smart Merge (conflict strategy)
3. Choose your theme (Dark recommended)
4. Click **Save Settings**

### For Git Users
1. In Settings, find **Git Integration**
2. Enter your repository path
3. Enable **Auto-Commit** (optional)
4. Set your preferred branch

---

## 🎯 Common Workflows

### Basic File Sync
```
1. Edit file on disk → Auto-syncs to Roblox
2. Edit in Studio → Auto-syncs to disk
3. Conflicts? → Smart merge handles it!
```

### Working with Git
```
1. Make changes → Files sync
2. Auto-commit (if enabled)
3. Push when ready
4. Pull updates from team
```

### Handling Conflicts
```
1. Conflict detected → Notification appears
2. Open Diff Viewer → See changes
3. Choose strategy:
   - Smart Merge (AI resolves)
   - Prefer Local (use your version)
   - Prefer Remote (use their version)
4. Done! → Changes applied
```

---

## 🎨 Customization

### Change Theme
1. Open Settings
2. Click **Theme** dropdown
3. Choose: Dark, Light, Nord, or Dracula
4. Theme applies instantly

### Add Filters
Create `.syncignore` in project root:
```
# Ignore these
*.log
temp/
node_modules/
.git/
```

---

## 🧪 Testing Your Code

### Run Built-in Tests
1. Open SyncMaster
2. Click **Tests** tab
3. Click **Run All Tests**
4. View results

### Add Custom Tests
```lua
TestRunner:RegisterTest("MyTest", function()
	-- Your test code
	assert(1 + 1 == 2, "Math works!")
end)
```

---

## 🔌 Extending SyncMaster

### Create a Simple Plugin
```lua
local MyPlugin = {
	name = "HelloWorld",
	version = "1.0.0"
}

function MyPlugin.init(api)
	api.on("sync:complete", function()
		api.notify("Sync done!", "success")
	end)
end

return MyPlugin
```

Register it:
```lua
PluginAPI:RegisterPlugin(require(MyPlugin))
```

---

## ⌨️ Keyboard Shortcuts (Coming Soon)

| Shortcut | Action |
|----------|--------|
| `Ctrl+S` | Force Sync |
| `Ctrl+Shift+S` | Sync All |
| `Ctrl+D` | Open Diff Viewer |
| `Ctrl+T` | Run Tests |
| `Ctrl+,` | Open Settings |

---

## 🆘 Troubleshooting

### Sync Not Working?
1. Check project path is correct
2. Verify files exist on disk
3. Check filters (.syncignore)
4. Look at logs for errors

### Conflicts Keep Happening?
1. Switch to "Prefer Local" or "Prefer Remote"
2. Enable Auto-Commit in Git
3. Check for multiple editors

### Performance Issues?
1. Enable Compression (Settings)
2. Increase Batch Size (Settings)
3. Use Lazy Loading for large projects
4. Add filters to skip unnecessary files

---

## 📚 Learn More

- **Full Documentation**: See README.md
- **All Features**: See FEATURES.md
- **API Reference**: Check PluginAPI.lua
- **Examples**: Browse the code!

---

## 💡 Pro Tips

1. **Use Smart Merge**: It's really smart! Let AI handle conflicts
2. **Enable Backups**: Safety first! You can always restore
3. **Filter Wisely**: Skip logs, temp files, large assets
4. **Check Logs**: LogManager tracks everything
5. **Customize Themes**: Make it YOUR tool
6. **Write Tests**: Catch issues before they ship
7. **Use Git**: Version control is your friend
8. **Batch Operations**: Faster than one-by-one

---

## 🎉 You're Ready!

SyncMaster is now your ultimate Roblox development companion. Enjoy the power, speed, and beauty of modern development tools!

**Questions?** Check the docs or open an issue on GitHub.

**Happy Coding! 🚀**
