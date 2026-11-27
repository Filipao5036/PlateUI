# PlateUI
PlateUI is a minimun UI library, was intended for LÖVE framework but since the library is pure Lua, it could technically run everywhere that has graphics.

For a "hello world" for plate is simple:
```lua
ui = require("PlateUI")

function love.load()

	ui.addplate("name",{draw=function(id)
		local w = ui.getplate(id)
		local x,y = w.bpos
		love.graphics.print("Hello World",x,y)
	end})
	ui.setpos("_root")

end

function love.draw()
	ui.platedraw()
end
```

To explain the above code, we first use `ui.addplate(window,id,tbl)`, it will check and alocate the plate table into `ui.plates` as `ui.plates[id] = tbl` and add into the parent children table the `id` as a array to insure sequential order.

`ui.getplate(id)` returns a table with all the values of it.

Then `ui.setpos(id, x, y)` will set the plate position and update the baked position of all its children, in this case since all plates have "_root" as root, using the function is a way to initialize and update all baked positions.

And finally `ui.platedraw()` that iterates in ipairs the "_root" children and does a recursive internal function called `ui._platedraw(id, l)`, the `id` is a string and `l` is the current layer, normally used to catch a case of 2 plates mentioning eachother as child and creating a loop.
