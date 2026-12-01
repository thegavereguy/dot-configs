local dev = require("devkeys")

dev.run("XX", function(file, root)
	return ("gcc -g %s -o ./%s && ./%s"):format(file, root, root)
end, "Compile and run")
dev.run("XE", function(file, root)
	return ("mkdir -p bin && gcc -g %s -o ./bin/%s"):format(file, root)
end, "Compile into ./bin")
dev.dap()
