-- SPDX-FileCopyrightText: © 2026, Serhii “GooRoo” Olendarenko
-- SPDX-License-Identifier: BlueOak-1.0.0

target("board")
	set_kind("object")
	set_languages("cxx17")

	add_files("souffle_bridge.cpp")
	add_files("$(builddir)/board.cpp", {always_added = true})

	add_defines("__EMBEDDED_SOUFFLE__")
	add_defines("RAM_DOMAIN_SIZE=64")

	on_load(function (target)
		local prefix = os.iorunv("brew", {
			"--prefix", "souffle"
		}):trim()

		target:add("includedirs", path.join(prefix, "include", "souffle"))
	end)

	before_build(function (target)
		import("core.project.config")

		local output = path.absolute(
			path.join(config.builddir(), "board.cpp"),
			os.projectdir()
		)

		local source = path.join(os.projectdir(), "board.dl")

		os.mkdir(path.directory(output))

		if not os.isfile(output)
			or os.mtime(source) > os.mtime(output) then
			os.vrunv("souffle", {"-g", output, source})
		end
	end)

target("day09")
	set_kind("binary")
	set_languages("cxx23")

	set_rundir("$(projectdir)")

	add_files("main.cpp")
	add_deps("board")
	add_syslinks("z", "sqlite3", "ncurses")
