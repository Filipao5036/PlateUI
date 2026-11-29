local ui = {}

local w,h = love.window.getMode()
ui.plates = {}
ui.debug = {
	-- [1] for total proccess; [2] for deepest proccess; [3] for max depth.
	draw = {0,0,32},
	update = {0,0,32},
}
ui._root = {
	pos = {0,0},
	size = {w,h}, -- By default is the screen size
	children = {}, -- All Plates must have their oldest parent as "_root" to be iterated
	parent = false, -- "false" for root and "nil" for lost Plates
	bpos = {0,0}, -- Baked position
}

-- // LIBRARY FUNCTIONS //
-- Those are the main functions you need to learn.

ui.update = function(dt)
	dt = dt or 1
	
	local D = ui.debug.update

	D[1] = 0
	
	ui.hook_update("_root",0,dt)
	
	for _,v in ipairs(ui._root.children) do
		ui._update(v,1,dt)
	end
end

ui.draw = function()
	local D = ui.debug.draw

	D[1] = 0
	ui.hook_draw("_root",0)

	for _,v in ipairs(ui._root.children) do
		ui._draw(v,1)
	end
end

ui.plateupdate = function(id,dt)
	local w = ui.getplate(id)
	if not w then return end
	if not w.update then return end

	if ui.hook_plateupdate(id,dt) then return end -- In case you want to block the draw of a specific Plate

	w.update(id,dt)
end

ui.platedraw = function(id)
	local w = ui.getplate(id)
	if not w then return end
	if not w.draw then return end

	if ui.hook_platedraw(id) then return end -- In case you want to block the update of a specific Plate

	w.draw(id)
end

ui.getplate = function(id)
	if id == "_root" then return ui._root end
	
	return ui.plates[id]
end

ui.addplate = function(parent,id,tbl)	
	if type(id) == "table" then
		-- Reorder the variables
		tbl = id
		id = parent
		parent = "_root"
	end
	
	if ui.plates[id] then error("ADDPLATE FUNCTION\n--> Plate ID already exists: "..id, 2) end
	
	local t
	
	local hook = ui.hook_addplate(parent,id,tbl)
	
	if hook then
		t = hook
	elseif hook == false then 
		return
	else
		local VAR = {} -- This is to avoid reference into a single table
		
		if tbl.var then
			for k,v in pairs(tbl.var) do
				VAR[k] = v
			end
		end
	
		t = { -- Formats the data
			pos = tbl.pos or {0,0},
			size = tbl.size or {0,0}, -- "size" is not used anywhere in the library, but its a important value.
			children = {},
			parent = false,
			bpos = {}, -- Baked position, already calculates from _root and several parent offsets, useful to avoid unecessary operations on static Plates
			draw = tbl.draw or nil, -- A function to use in draw
			update = tbl.update or nil, -- A function to use in update
			var = VAR or nil, -- Storaged values
		}
		
		if ui.plateextra then 
			for k,v in ipairs(ui.plateextra) do
				t[v] = tbl[v] or nil
			end
		end
	end

	t.parent = parent
	ui.plates[id] = t
	
	local w = ui.getplate(parent)
	
	if not w then error("ADDPLATE FUNCTION\n--> Parent doesn't exist: "..parent,2) end
	
	table.insert(ui.getplate(parent).children,	id)
end

ui.removeplate = function(id,force,root)
	local w = ui.getplate(id)
	
	if ui.hook_removeplate(id,"init",force,root) then return end
	if id == "_root" and not (force and root) then error("REMOVEPLATE FUNCTION\n--> Attempt to remove _root",2) end
	if w.children[1] and not force then error("REMOVEPLATE FUNCTION\n--> Plate has childs: "..id,2) end

	if id == "_root" then
		for _,v in ipairs(w.children) do
			ui._removeplate(v)
		end
	else
		ui._removeplate(id)
	end
end

ui.setpos = function(id, x, y)
	local w = ui.getplate(id)
	
	if not ui.hook_setpos(id, "init") then
		
		local p = ui.getplate(w.parent)
		
		if not x then x = w.pos[1] or 0 end
		if not y then y = w.pos[2] or 0 end
		
		w.pos = {x,y}
		if id == "_root" then
			w.bpos = {x,y}
		else
			w.bpos = {w.pos[1]+p.bpos[1],w.pos[2]+p.bpos[2]}
		end
		
	end
	
	if not w.children[1] then return end
	
	for _,v in ipairs(w.children) do
		ui._setpos(v)
	end
end

-- // INTERNAL FUNCTIONS //
-- Use their main functions instead, unless you know what you're doing.

ui._update = function(id,layer,dt)
	local D = ui.debug.update
	D[1] = D[1] + 1
	if layer > D[2] then D[2] = layer end
	if layer > D[3] then error("_UPDATE FUNCTION\n--> Depth exceeded:"..id,2) end
	
	ui.hook_update(id,layer,dt)

	ui.plateupdate(id,dt)
	
	for _,v in ipairs(ui.plates[id].children) do
		ui._update(v,layer+1,dt)
	end
end

ui._draw = function(id,layer)
	local D = ui.debug.draw
	D[1] = D[1] + 1
	if layer > D[2] then D[2] = layer end
	if layer > D[3] then error("_DRAW FUNCTION\n--> Depth exceeded:"..id,2) end
	
	ui.hook_draw(id,layer)

	ui.platedraw(id)
	
	for _,v in ipairs(ui.plates[id].children) do
		ui._draw(v,layer+1)
	end
end

ui._removeplate = function(id)
	if ui.hook_removeplate(id,"run") then return end
	
	local w = ui.getplate(id)
	local p = ui.getplate(w.parent)
	
	for k,v in ipairs(p.children) do
		if v == id then p.children[k] = nil break end
	end
	
	for _,v in ipairs(w.children) do
		ui._removeplate(v)
	end
	
	ui.plates[id] = nil
end

ui._setpos = function(id)
	local w = ui.getplate(id)

	if not ui.hook_setpos(id, "run") then
		local p = ui.getplate(w.parent)
		
		w.bpos = {w.pos[1]+p.bpos[1],w.pos[2]+p.bpos[2]}
		
	end
	
	if not w.children[1] then return end
	
	for _,v in ipairs(w.children) do
		ui._setpos(v)
	end
end

-- // HOOK FUNCTIONS //
--[[
In summary these are dummy functions that runs on the context, you can replace them with your own function with same parameters.

The hooks concept i took them from Garry's Mod addons when i been making weapons with ARC9 base and SNPC's with DrVrej, it is a really cool thing that it took more a long time to understand these hooks are simply dummy functions for you to modify. For usage here can be really useful for debug or even control the functions behavior without changing the Library main code
]]

-- Those two are technically the same, they go through all Plates, just for the case you ignore the graphical functions.
ui.hook_update = function(id,layer,dt) end
ui.hook_draw = function(id,layer) end

ui.hook_plateupdate = function(id,dt) end -- Return "true" to block plate update function
ui.hook_platedraw = function(id) end -- Return "true" to block plate draw function

ui.hook_addplate = function(parent,id,tbl) end -- Return "false" to block plate creation; Return a table for the function use it instead of creating a new one.
ui.hook_removeplate = function(id,state,force,root) end -- Return "true" to block plate removal; state: "init" "run"

ui.hook_setpos = function(id,state) end -- Return "true" to block setpos function; state: "init" "run"

-- // New functions //
ui.plateextra = nil -- This is a table for the "ui.addplate" to add extra variables to the plate when creating

ui.run = function(funcname, ...) -- Behaves like "ui.draw" and "ui.update", but runs "funcname" function storaged on the plate, meaning you can expand into functions like "love.mousepressed()" without having to modify the library to have "ui.mousepressed()"
	ui.hook_run(funcname,0)

	if not ui.debug[funcname] then ui.debug[funcname] = {0,0,32} end
	
	ui.debug[funcname][1] = 0

	for _,v in ipairs(ui._root.children) do
		ui._run(v,0,funcname,...)
	end
end

ui._run = function(id, layer, funcname, ...)
	local D = ui.debug[funcname]
	D[1] = D[1] + 1
	if layer > D[2] then D[2] = layer end
	if layer > D[3] then error("_RUN FUNCTION\n--> Depth exceeded:"..id,2) end
	
	ui.hook_run(id,layer,funcname,...)

	ui.platerun(id,funcname,...)
	
	for _,v in ipairs(ui.plates[id].children) do
		ui._run(v,layer+1,funcname,...)
	end
end

ui.platerun = function(id, funcname, ...)
	
	local w = ui.getplate(id)
	if not w then return end
	if not w[funcname] then return end

	if ui.hook_platerun(id,funcname,...) then return end

	w[funcname](id,...)
	
end

ui.hook_run = function(id, layer, funcname, ...) end

ui.hook_platerun = function(id, funcname, ...) end

return ui
