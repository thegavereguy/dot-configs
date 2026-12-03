local dev = require("devkeys")

dev.run("XX", function(file)
	return "python3 " .. file
end, "Run file")
dev.dap()
