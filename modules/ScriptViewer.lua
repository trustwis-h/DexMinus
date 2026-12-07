--[[
	Script Viewer App Module
	
	A script viewer that is basically a notepad
]]
-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, Notebook -- Major Apps
local API,RMD,env,service,plr,create,createSimple -- Main Locals

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	Notebook = Apps.Notebook
end

local executorName = "Unknown"
local executorVersion = "???"
if identifyexecutor then
	local name,ver = identifyexecutor()
	executorName = name
	executorVersion = ver or "???"
elseif game:GetService("RunService"):IsStudio() then
	executorName = "Studio"
	executorVersion = version()
end

local function getPath(obj)
	if obj.Parent == nil then
		return "Nil parented"
	else
		return Explorer.GetInstancePath(obj)
	end
end

local function main()
	local ScriptViewer = {}
	local window, codeFrame
	
	local execute, clear, dumpbtn

	-- Each tab keeps its own text, cursor and scroll position; one CodeFrame shows the active one
	local tabs, activeTab = {}, nil
	local tabList
	local untitledCount, tabOrder = 0, 0

	local function saveTab(tab)
		tab.Lines = table.clone(codeFrame.Lines)
		tab.ViewX, tab.ViewY = codeFrame.ViewX, codeFrame.ViewY
		tab.CursorX, tab.CursorY = codeFrame.CursorX, codeFrame.CursorY
	end

	local function loadTab(tab)
		codeFrame:ResetSelection(true)
		codeFrame.ViewX, codeFrame.ViewY = tab.ViewX, tab.ViewY
		codeFrame.CursorX, codeFrame.CursorY = tab.CursorX, tab.CursorY
		codeFrame.FloatCursorX = tab.CursorX

		if tab.Lines then
			-- the CodeFrame holds on to its Lines table, so refill it instead of replacing it
			table.clear(codeFrame.Lines)
			table.move(tab.Lines, 1, #tab.Lines, 1, codeFrame.Lines)
			codeFrame:ProcessTextChange()
		else
			codeFrame:SetText(tab.Text)
		end
		codeFrame:UpdateCursor()
	end

	local function setTabText(tab, text)
		tab.Text, tab.Lines = text, nil
		tab.ViewX, tab.ViewY, tab.CursorX, tab.CursorY = 0, 0, 0, 0
		if tab == activeTab then loadTab(tab) end
	end

	local function setTabTitle(tab, title)
		tab.Title = title
		tab.Label.Text = title
		local textWidth = service.TextService:GetTextSize(title, 14, Enum.Font.SourceSans, Vector2.new(1000, 20)).X
		tab.Width = math.clamp(math.ceil(textWidth) + 30, 60, 160)
		tab.Frame.Size = UDim2.new(0, tab.Width, 1, 0)
	end

	local function refreshTabs()
		local offset, activeOffset = 0, 0
		for _,tab in ipairs(tabs) do
			local active = tab == activeTab
			if active then activeOffset = offset end
			tab.Frame.BackgroundColor3 = active and Settings.Theme.Syntax.Background or Settings.Theme.Main2
			tab.Label.TextColor3 = active and Settings.Theme.Text or Color3.fromRGB(150,150,150)
			offset = offset + tab.Width + 1
		end
		tabList.CanvasSize = UDim2.new(0, offset, 0, 0)

		-- scroll the active tab into view
		local visible = tabList.AbsoluteSize.X
		if activeTab and visible > 0 then
			local position = tabList.CanvasPosition.X
			if activeOffset < position then
				position = activeOffset
			elseif activeOffset + activeTab.Width > position + visible then
				position = activeOffset + activeTab.Width - visible
			end
			tabList.CanvasPosition = Vector2.new(math.max(0, position), 0)
		end

		local canDump = env.getgc and activeTab and activeTab.Script and not activeTab.Failed and not activeTab.Loading
		dumpbtn.TextColor3 = canDump and Color3.new(1,1,1) or Color3.new(0.5,0.5,0.5)
	end

	local function selectTab(tab)
		if tab ~= activeTab then
			if activeTab then
				codeFrame:SetEditing(false)
				saveTab(activeTab)
			end
			activeTab = tab
			loadTab(tab)
		end
		refreshTabs()
	end

	local closeTab

	local function createTab(title)
		if not title then
			untitledCount = untitledCount + 1
			title = untitledCount == 1 and "Untitled" or "Untitled "..untitledCount
		end
		tabOrder = tabOrder + 1

		local tab = {Text = "", ViewX = 0, ViewY = 0, CursorX = 0, CursorY = 0}
		tab.Frame = createSimple("Frame", {BorderSizePixel = 0, LayoutOrder = tabOrder, Parent = tabList})
		tab.Label = createSimple("TextButton", {
			Name = "Title", BackgroundTransparency = 1, Position = UDim2.new(0,6,0,0), Size = UDim2.new(1,-24,1,0),
			Font = Enum.Font.SourceSans, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd, Parent = tab.Frame
		})
		local close = createSimple("TextButton", {
			Name = "Close", BackgroundTransparency = 1, Position = UDim2.new(1,-18,0,0), Size = UDim2.new(0,18,1,0),
			Font = Enum.Font.SourceSans, TextSize = 16, Text = "x", TextColor3 = Color3.fromRGB(150,150,150), Parent = tab.Frame
		})

		tab.Label.MouseButton1Click:Connect(function() selectTab(tab) end)
		close.MouseButton1Click:Connect(function() closeTab(tab) end)
		tab.Label.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton3 then closeTab(tab) end
		end)

		tabs[#tabs+1] = tab
		setTabTitle(tab, title)
		return tab
	end

	closeTab = function(tab)
		local index = table.find(tabs, tab)
		if not index then return end

		table.remove(tabs, index)
		tab.Closed = true
		tab.Frame:Destroy()

		if tab == activeTab then
			activeTab = nil
			selectTab(tabs[index] or tabs[index-1] or createTab())
		else
			refreshTabs()
		end
	end

	ScriptViewer.Tabs = tabs
	ScriptViewer.SelectTab = selectTab
	ScriptViewer.CloseTab = closeTab
	ScriptViewer.NewTab = function()
		local tab = createTab()
		selectTab(tab)
		return tab
	end

	ScriptViewer.DumpFunctions = function(scr)
		-- the dump is appended to the script's own tab
		local tab = ScriptViewer.ViewScript(scr)
		while tab.Loading do task.wait() end
		-- thanks King.Kevin#6025 you'll obviously be credited (no discord tag since that can easily be impersonated)
		local getgc = getgc or get_gc_objects
		local getupvalues = (debug and debug.getupvalues) or getupvalues or getupvals
		local getconstants = (debug and debug.getconstants) or getconstants or getconsts
		local getinfo = (debug and (debug.getinfo or debug.info)) or getinfo
		local original = ("\n-- // Function Dumper made by King.Kevin\n-- // Script Path: %s\n\n--[["):format(getPath(scr))
		local dump = original
		local functions, function_count, data_base = {}, 0, {}
		function functions:add_to_dump(str, indentation, new_line)
			local new_line = new_line or true
			dump = dump .. ("%s%s%s"):format(string.rep("		", indentation), tostring(str), new_line and "\n" or "")
		end
		function functions:get_function_name(func)
			local n = getinfo(func).name
			return n ~= "" and n or "Unknown Name"
		end
		function functions:dump_table(input, indent, index)
			local indent = indent < 0 and 0 or indent
			functions:add_to_dump(("%s [%s] %s"):format(tostring(index), tostring(typeof(input)), tostring(input)), indent - 1)
			local count = 0
			for index, value in pairs(input) do
				count = count + 1
				if type(value) == "function" then
					functions:add_to_dump(("%d [function] = %s"):format(count, functions:get_function_name(value)), indent)
				elseif type(value) == "table" then
					if not data_base[value] then
						data_base[value] = true
						functions:add_to_dump(("%d [table]:"):format(count), indent)
						functions:dump_table(value, indent + 1, index)
					else
						functions:add_to_dump(("%d [table] (Recursive table detected)"):format(count), indent)
					end
				else
					functions:add_to_dump(("%d [%s] = %s"):format(count, tostring(typeof(value)), tostring(value)), indent)
				end
			end
		end
		function functions:dump_function(input, indent)
			functions:add_to_dump(("\nFunction Dump: %s"):format(functions:get_function_name(input)), indent)
			functions:add_to_dump(("\nFunction Upvalues: %s"):format(functions:get_function_name(input)), indent)
			for index, upvalue in pairs(getupvalues(input)) do
				if type(upvalue) == "function" then
					functions:add_to_dump(("%d [function] = %s"):format(index, functions:get_function_name(upvalue)), indent + 1)
				elseif type(upvalue) == "table" then
					if not data_base[upvalue] then
						data_base[upvalue] = true
						functions:add_to_dump(("%d [table]:"):format(index), indent + 1)
						functions:dump_table(upvalue, indent + 2, index)
					else
						functions:add_to_dump(("%d [table] (Recursive table detected)"):format(index), indent + 1)
					end
				else
					functions:add_to_dump(("%d [%s] = %s"):format(index, tostring(typeof(upvalue)), tostring(upvalue)), indent + 1)
				end
			end
			functions:add_to_dump(("\nFunction Constants: %s"):format(functions:get_function_name(input)), indent)
			for index, constant in pairs(getconstants(input)) do
				if type(constant) == "function" then
					functions:add_to_dump(("%d [function] = %s"):format(index, functions:get_function_name(constant)), indent + 1)
				elseif type(constant) == "table" then
					if not data_base[constant] then
						data_base[constant] = true
						functions:add_to_dump(("%d [table]:"):format(index), indent + 1)
						functions:dump_table(constant, indent + 2, index)
					else
						functions:add_to_dump(("%d [table] (Recursive table detected)"):format(index), indent + 1)
					end
				else
					functions:add_to_dump(("%d [%s] = %s"):format(index, tostring(typeof(constant)), tostring(constant)), indent + 1)
				end
			end
		end
		for _, _function in pairs(env.getgc()) do
			if typeof(_function) == "function" and getfenv(_function).script and getfenv(_function).script == scr then
				functions:dump_function(_function, 0)
				functions:add_to_dump("\n" .. ("="):rep(100), 0, false)
			end
		end
		if tab.Closed then return end
		selectTab(tab)
		local source = codeFrame:GetText()

		if dump ~= original then source = source .. dump .. "]]" end
		codeFrame:SetText(source)
		
		window:Show()
	end

	ScriptViewer.Init = function()
		window = Lib.Window.new()
		window:SetTitle("Notepad")
		window:Resize(500,400)
		ScriptViewer.Window = window

		codeFrame = Lib.CodeFrame.new()
		codeFrame.Frame.Position = UDim2.new(0,0,0,40)
		codeFrame.Frame.Size = UDim2.new(1,0,1,-60)
		codeFrame.Frame.Parent = window.GuiElems.Content

		tabList = createSimple("ScrollingFrame", {
			Name = "Tabs", BackgroundTransparency = 1, BorderSizePixel = 0,
			Position = UDim2.new(0,0,0,20), Size = UDim2.new(1,-20,0,20),
			CanvasSize = UDim2.new(0,0,0,0), ScrollingDirection = Enum.ScrollingDirection.X,
			ScrollBarThickness = 2, Parent = window.GuiElems.Content
		})
		createSimple("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0,1), Parent = tabList
		})

		local newTab = createSimple("TextButton", {
			Name = "NewTab", BackgroundTransparency = 1, Position = UDim2.new(1,-20,0,20), Size = UDim2.new(0,20,0,20),
			Font = Enum.Font.SourceSans, TextSize = 18, Text = "+", TextColor3 = Color3.new(1,1,1),
			Parent = window.GuiElems.Content
		})
		newTab.MouseButton1Click:Connect(function() ScriptViewer.NewTab() end)
		
		local copy = Instance.new("TextButton",window.GuiElems.Content)
		copy.BackgroundTransparency = 1
		copy.Size = UDim2.new(0.33,0,0,20)
		copy.Position = UDim2.new(0,0,0,0)
		copy.Text = "Copy to Clipboard"
		
		if env.setclipboard then
			copy.TextColor3 = Color3.new(1,1,1)
			copy.Interactable = true
		else
			copy.TextColor3 = Color3.new(0.5,0.5,0.5)
			copy.Interactable = false
		end

		copy.MouseButton1Click:Connect(function()
			local source = codeFrame:GetText()
			env.setclipboard(source)
		end)

		local save = Instance.new("TextButton",window.GuiElems.Content)
		save.BackgroundTransparency = 1
		save.Size = UDim2.new(0.33,0,0,20)
		save.Position = UDim2.new(0.33,0,0,0)
		save.Text = "Save to File"
		save.TextColor3 = Color3.new(1,1,1)
		
		if env.writefile then
			save.TextColor3 = Color3.new(1,1,1)
			save.Interactable = true
		else
			save.TextColor3 = Color3.new(0.5,0.5,0.5)
			--save.Interactable = false
		end

		save.MouseButton1Click:Connect(function()
			local source = codeFrame:GetText()
			local filename = "Place_"..game.PlaceId.."_"..env.parsefile(activeTab.Title).."_"..os.time()..".txt"

			Lib.SaveAsPrompt(filename,source)
			--env.writefile(filename,source)
		end)
		
		dumpbtn = Instance.new("TextButton",window.GuiElems.Content)
		dumpbtn.BackgroundTransparency = 1
		dumpbtn.Position = UDim2.new(0.7,0,0,0)
		dumpbtn.Size = UDim2.new(0.3,0,0,20)
		dumpbtn.Text = "Dump Functions"
		dumpbtn.TextColor3 = Color3.new(0.5,0.5,0.5)
		
		if env.getgc then
			dumpbtn.TextColor3 = Color3.new(1,1,1)
			dumpbtn.Interactable = true
		else
			dumpbtn.TextColor3 = Color3.new(0.5,0.5,0.5)
			dumpbtn.Interactable = false
		end

		dumpbtn.MouseButton1Click:Connect(function()
			if activeTab.Script then
				pcall(ScriptViewer.DumpFunctions, activeTab.Script)
			end
		end)
		
		-- Buttons below the editor
		
		
		execute = Instance.new("TextButton",window.GuiElems.Content)
		execute.BackgroundTransparency = 1
		execute.Size = UDim2.new(0.5,0,0,20)
		execute.Position = UDim2.new(0,0,1,-20)
		execute.Text = "Execute"
		execute.TextColor3 = Color3.new(1,1,1)
		
		if env.loadstring then
			execute.TextColor3 = Color3.new(1,1,1)
			execute.Interactable = true
		else
			execute.TextColor3 = Color3.new(0.5,0.5,0.5)
			execute.Interactable = false
		end

		execute.MouseButton1Click:Connect(function()
			local source = codeFrame:GetText()
			local func, err = env.loadstring(source)
			if not func then return warn(err) end
			func()
		end)

		clear = Instance.new("TextButton",window.GuiElems.Content)
		clear.BackgroundTransparency = 1
		clear.Size = UDim2.new(0.5,0,0,20)
		clear.Position = UDim2.new(0.5,0,1,-20)
		clear.Text = "Clear"
		clear.TextColor3 = Color3.new(1,1,1)

		clear.MouseButton1Click:Connect(function()
			setTabText(activeTab, "")
		end)

		selectTab(createTab())
	end
	
	ScriptViewer.ViewScript = function(scr)
		local tab
		for _,other in ipairs(tabs) do
			if other.Script == scr then tab = other break end
		end

		-- an open tab keeps its edits; only a failed one is decompiled again
		if tab and not tab.Failed then
			selectTab(tab)
			window:Show()
			return tab
		end

		if not tab then
			local blank = activeTab and not activeTab.Script and #codeFrame.Lines == 1 and codeFrame.Lines[1] == ""
			tab = blank and activeTab or createTab()
		end

		tab.Script, tab.Loading, tab.Failed = scr, true, false
		setTabTitle(tab, scr.Name)
		setTabText(tab, "-- Decompiling...")
		selectTab(tab)
		window:Show()

		local oldtick = tick()
		local s,source,succeeded = pcall(env.decompile or function() end,scr)
		tab.Loading = false
		tab.Failed = not s or not source or succeeded == false

		if not s or not source then
			source = "-- Unable to view source.\n"
			
			if Settings.ScriptViewer.ShowMoreInfo then
				source = source .. "-- Script Path: "..getPath(scr).."\n"
				if not env.isViableDecompileScript(scr) then
					source = source .. "-- Reason: The script is not running on client. (attempt to decompile ServerScript or 'Script' with RunContext Server)\n"
				elseif not env.isdecompile() then
					source = source .. "-- Reason: Your executor does not support decompiler. (missing 'decompile' function and 'getscriptbytecode' function as fallback)\n"
				else
					source = source .. "-- Reason: Unknown Error.\n"
				end
				source = source .. "-- Executor: "..executorName.." ("..executorVersion..")"
			end
		else
			local decompiled = source

			source = "-- Script Path: "..getPath(scr).."\n"
			
			if Settings.ScriptViewer.ShowMoreInfo then
				source = source .. "-- Took "..tostring(math.floor( (tick() - oldtick) * 100) / 100).."s to decompile.\n"
				source = source .. "-- Executor: "..executorName.." ("..executorVersion..")\n\n"
			end
			
			source = source .. decompiled
		end

		-- the tab may have been closed while the decompiler was working
		if not tab.Closed then
			setTabText(tab, source)
			refreshTabs()
		end
		return tab
	end

	return ScriptViewer
end

-- TODO: Remove when open source
if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end