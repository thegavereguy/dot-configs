-- Only the settings that differ from cmake-tools' defaults
-- (see lua/cmake-tools/const.lua in the plugin for the full list).
return {
	{
		"Civitasv/cmake-tools.nvim",
		opts = {
			cmake_regenerate_on_save = false,
			cmake_build_directory = "build/${variant:buildType}",
			-- Build and run in a horizontal toggleterm split instead of the
			-- quickfix list / builtin terminal.
			cmake_executor = { name = "toggleterm", opts = { direction = "horizontal" } },
			cmake_runner = { name = "toggleterm", opts = { direction = "horizontal" } },
			cmake_notifications = {
				runner = { enabled = false },
				executor = { enabled = false },
			},
		},
	},
}
