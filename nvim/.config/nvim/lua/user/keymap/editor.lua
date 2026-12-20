local map = require("keymap.bind").map_cmd

return {
	["nx|<leader>+"] = map("<C-a>"):with_noremap():with_desc("edit: Increment number"),
	["nx|<leader>-"] = map("<C-x>"):with_noremap():with_desc("edit: Decrement number"),
}
