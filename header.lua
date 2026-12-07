--[[
	DexMinus
	Version 3.0
	
	Made by trustwis-h (wish)
	https://github.com/trustwis-h/DexMinus
	
	Based on Dex++ by Chillz, a revival of Moon's Dex.
	Copyright (c) 2025 Chillz, MIT License (see LICENSE)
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
