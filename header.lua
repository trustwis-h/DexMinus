--[[
	Dex++
	Version 3.0
	
	Developed by Chillz
	
	Dex++ is a revival of Moon's Dex, made to fulfill Moon's Dex prophecy.
]]

local selection
local nodes = {}

-- Executors without cloneref use the original reference
cloneref = cloneref or function(ref)
	return ref
end

local oldgame = cloneref(game)
-- Not cloneref'd: a clone is never equal to, or the same table key as, the references the engine
-- returns for parents, so the Explorer tree would stay empty
local game = workspace.Parent
