Hello and welcome to the Plate Ui documentation file, this is where i will explain in depth about the code and why i took decision for it.

# 1. Basic knowledge about Plate UI functions
For a simple hello world example we only gonna need 4 functions `addplate(parent,id,tbl)` `getplate(id)` `setpos(id,x,y)` `draw()` and basic knowledge about a Plate.
### Hello World
```lua
ui = require("plateuilib")

function love.load()
	ui.addplate("_root","example",{
		draw = function(id)
			local p = ui.getplate(id)
			local x,y = p.bpos
			love.graphics.print("Hello world",x,y)
		end,
	})

	ui.setpos("_root")
end

function love.draw()
	ui.draw()
end
```
The first step is using `ui.addplate` adding into parent `"_root"` a plate called `"example"` with a table. The table in question has only `draw` with a function, on which is called on `ui.draw()`, the `id` is the name of the Plate on which you use `ui.getplate(id)` to get its table that will call it as `p`, then we pick from `p.bpos` the baked position values, on which are all position offsets from `_root` and through all parents and then `love.graphics.print("Hello world",x,y)`

The `ui.setpos("_root")` is working as initializer, its a recursive function that only update baked position from Plate children, you can add the other arguments `x` `y` as position and you can place `_` or `nil` to not replace the position. And finally `ui.draw()` that iterates on `"_root"` children and recursively go through each one and run their draw function, anything outside of `"_root"` will be ignored.

---

This one example we gonna use a template plate **:D**, the plate `var` and `size`, `ui.addplate()` with parents and `ui.setpos()` with position values.
### Boxes
```lua
ui = require("plateuilib")

function love.load()
	local box = {
		pos = {0,0},
		size = {64,64},
		var = {
			color = {1,0,0}
		},
		draw = function(id)
			local p = ui.getplate(id)
			local x,y = p.bpos[1],p.bpos[2]
			local X,Y = p.size[1],p.size[2]

			love.graphics.setColor(p.var.color)
			love.graphics.rectangle("fill",x,y,X,Y)
		end,
	}

	ui.addplate("_root","box1",box)

	box.pos = {128,0}
	box.size = {32,64}
	box.var.color = {0,1,0}
	ui.addplate("_root","box2",box)

	box.pos = {0,128}
	box.size = {64,32}
	box.var.color = {0,0,1}
	ui.addplate("_root","box3",box)

	ui.setpos("_root",32,32)
end

function love.draw()
	ui.draw()
end
```
This time we gonna use a template, meaning that we can add a plate, modify the template values and add a plate with the modified template and both will have diferent values. The table `size` despite being its own thing, its not necessary anywhere in the library code but its an important value. The `var` table is optional but is used to storage values, it could be lifetime, color, text, etc...

Now theres a `ui.addplate()` with a parent, now we should learn about the `parent` `children` values of a plate, a plate only has only one parent that is a string, example:`"_root"`, but can have as many children, that is a sequentional table with each index holding a string value. With both of those values, you could path your way into anywhere that is connected to the plate.

About the `ui.setpos()` for short, first argument is the plate id, the second and third argument are `x` `y` position where you can leave it as `nil` to not override the position.

---

This example is about the usage of `ui.update()`.
### Timing box

```lua
ui = require("plateuilib")

function love.load()
	local clock = {
		var = {
			t = 0,
			T = 1
		},
		update = function(id,dt)
			local p = ui.getplate(id)
			
			p.var.t = p.var.t + p.var.T*dt
			
			if p.var.t <= 0 then p.var.t = 0.0; p.update = nil end
		end,
		draw = function(id)
			local p = ui.getplate(id)
			local x,y = p.bpos[1], p.bpos[2]
			
			if p.update then love.graphics.setColor(1,1,1) else love.graphics.setColor(1,0,0) end
			
			love.graphics.rectangle("line",x,y,86,16)
			love.graphics.print(p.var.t,x+2,y)
			
		end,
	}

	clock.pos = {32,32}
	ui.addplate("clock",clock)
	
	clock.pos = {32,64}
	clock.var.t = 10
	clock.var.T = -2
	ui.addplate("bomb",clock)

	ui.setpos("_root")
end

function love.update(dt)
	ui.update(dt)
end

function love.draw()
	ui.draw()
end
```
This case is like the same from `ui.draw()` and the plate draw function, but requiring a extra argument for `dt`.

---
### ui.run

```lua
ui = require("plateuilib")

function love.load()
	ui.plateextra = {
		"mousepressed",
		"mousereleased"
	}

	local plate = {
		var = {
			mouse = {100,100},
			color = {1,1,1}
		},
		mousepressed = function(id,...)
			local x,y = ...
			local p = ui.getplate(id)
			
			p.var.mouse = {x,y}
			p.var.color = {1,0,0}
			
		end,
		mousereleased = function(id,...)
			local x,y = ...
			local p = ui.getplate(id)
			
			p.var.mouse = {x,y}
			p.var.color = {0,1,0}
			
		end,
		draw = function(id)
			local p = ui.getplate(id)
			local m = p.var.mouse
			
			love.graphics.setColor(p.var.color)
			
			love.graphics.print(m[1].."/"..m[2],16,16)
			love.graphics.circle("line",m[1],m[2],8)
		end
	}

	ui.addplate("main",plate)

	ui.setpos("_root")
end

function love.mousepressed(x,y)
	ui.run("mousepressed",x,y)
end

function love.mousereleased(x,y)
	ui.run("mousereleased",x,y)
end

function love.draw()
	ui.draw()
end
```

The `ui.run(funcname,...)` is the flexible version of `ui.draw()` and `ui.update(dt)`, you could make the equivalent of it as `ui.run("update",dt)` on which is acceptable but for other function names you need to insert into `ui.plateextra` table a string for the `ui.addplate()` to include on the plate creation.

This was made to avoid having to write every event of LÖVE into the library, on which solves this issue and at the same time give more options, like `ui.run("load")` could be made, or even a `ui.run("trigger")` on which can be set anywhere, also a `ui.platerun(id,funcname,...)` to run only the specified Plate and function.

# 2. Index
```lua

-- // _root STRUCTURE //
ui._root = {
	pos = {0,0},
	size = {w,h}, -- By default is the screen size
	children = {}, -- All Plates must have their oldest parent as "_root" to be iterated
	parent = false, -- "false" for root and "nil" for lost Plates
	bpos = {0,0}, -- Baked position
}

-- // PLATE STRUCTURE //
plate = { -- Formats the data
	pos = tbl.pos or {0,0},
	size = tbl.size or {0,0}, -- "size" is not used anywhere in the library, but its a important value.
	children = {},
	parent = false,
	bpos = {}, -- Baked position, already calculates from _root and several parent offsets, useful to avoid unecessary operations on static Plates
	draw = tbl.draw or nil, -- A function to use in draw
	update = tbl.update or nil, -- A function to use in update
	var = VAR or nil, -- Storaged values
}

-- // LIBRARY FUNCTIONS //
ui.update(dt)
ui.draw()
ui.plateupdate(id,dt)
ui.platedraw(id)
ui.getplate(id)
ui.addplate(parent,id,tbl)
ui.removeplate(id,force,root)
ui.setpos(id,x,y)

ui.run(funcname,...)
ui.platerun(id,funcname,...)

-- // INTERNAL FUNCTIONS //
ui._update(id,layer,dt)
ui._draw(id,layer)
ui._removeplate(id)
ui._setpos(id)

ui._run(id, layer, funcname, ...)

-- // HOOK FUNCTIONS //
ui.hook_update = function(id,layer,dt) end
ui.hook_draw = function(id,layer) end

ui.hook_plateupdate = function(id,dt) end -- Return "true" to block plate update function
ui.hook_platedraw = function(id) end -- Return "true" to block plate draw function

ui.hook_addplate = function(parent,id,tbl) end -- Return "false" to block plate creation; Return a table for the function use it instead of creating a new one.
ui.hook_removeplate = function(id,state,force,root) end -- Return "true" to block plate removal; state: "init" "run"

ui.hook_setpos = function(id,state) end -- Return "true" to block setpos function; state: "init" "run"

ui.hook_run = function(id, layer, funcname, ...) end
ui.hook_platerun = function(id, funcname, ...) end
```
---
*Theres still much more stuff to write here, but for now should be enough for a while*
