-- SyntaxChecker Module
-- Validates Lua syntax and provides error checking

local SyntaxChecker = {}

function SyntaxChecker:Init()
	print("SyntaxChecker initialized")
end

function SyntaxChecker:CheckSyntax(code)
	local success, err = loadstring(code)
	if success then
		return true, nil
	else
		return false, self:ParseError(err)
	end
end

function SyntaxChecker:ParseError(errorMessage)
	-- Parse Lua error message to extract line number and description
	local lineNum = errorMessage:match(":(%d+):")
	local description = errorMessage:match(":%d+:%s*(.+)")
	
	return {
		line = tonumber(lineNum) or 1,
		message = description or errorMessage,
		type = "syntax"
	}
end

function SyntaxChecker:CheckFile(filePath)
	-- TODO: Read file content and check syntax
	-- For now, return mock result
	return true, nil
end

function SyntaxChecker:GetErrorsInRange(code, startLine, endLine)
	local errors = {}
	local lines = self:SplitLines(code)
	
	for i = startLine, math.min(endLine, #lines) do
		local line = lines[i]
		-- Basic checks
		if line:match("end%s*$") and not self:IsValidEnd(line, i, lines) then
			table.insert(errors, {
				line = i,
				message = "Unexpected 'end'",
				type = "structure"
			})
		end
		
		if line:match("function%s+[%w_]+%s*%(") and not line:match("end%s*$") then
			-- Check if function has corresponding end later
			local hasEnd = false
			for j = i + 1, #lines do
				if lines[j]:match("^%s*end%s*$") then
					hasEnd = true
					break
				end
			end
			if not hasEnd then
				table.insert(errors, {
					line = i,
					message = "Function missing 'end'",
					type = "structure"
				})
			end
		end
	end
	
	return errors
end

function SyntaxChecker:IsValidEnd(line, lineNum, allLines)
	-- Simple check for balanced ends
	local indent = line:match("^(%s*)")
	local indentLevel = #indent / 4 -- Assuming 4 spaces per indent
	
	-- Count previous blocks that could need this end
	local blockCount = 0
	for i = 1, lineNum - 1 do
		local prevLine = allLines[i]
		if prevLine:match("function%s+[%w_]+%s*%(") or 
		   prevLine:match("if%s+.+then%s*$") or 
		   prevLine:match("for%s+.+do%s*$") or 
		   prevLine:match("while%s+.+do%s*$") then
			blockCount = blockCount + 1
		elseif prevLine:match("^%s*end%s*$") then
			blockCount = blockCount - 1
		end
	end
	
	return blockCount > 0
end

function SyntaxChecker:SplitLines(content)
	local lines = {}
	for line in content:gmatch("[^\r\n]+") do
		table.insert(lines, line)
	end
	return lines
end

return SyntaxChecker