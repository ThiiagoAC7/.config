local M = {}

local state = ya.sync(function()
	return cx.active.current.cwd
end)

function M:entry()
	local cwd = state()
	if cwd.spec.is_virtual then
		return ya.notify {
			title = "Title search",
			content = "Not supported under virtual filesystems",
			timeout = 5,
			level = "warn",
		}
	end

	local permit = ui.hide()
	local child, err = Command("fzf")
		:arg({ "--walker=file,hidden", "--ignore-case" })
		:env("FZF_DEFAULT_COMMAND", "")
		:cwd(tostring(cwd))
		:stdin(Command.INHERIT)
		:stdout(Command.PIPED)
		:spawn()

	local output
	if child then
		output, err = child:wait_with_output()
	end
	permit:drop()

	if not output then
		return ya.notify { title = "Title search", content = tostring(err), timeout = 5, level = "error" }
	elseif not output.status.success and output.status.code ~= 130 then
		return ya.notify {
			title = "Title search",
			content = tostring(Err("`fzf` exited with error code %s", output.status.code)),
			timeout = 5,
			level = "error",
		}
	end

	local line = output.stdout:gsub("[\r\n]+$", "")
	if line == "" then
		return
	end

	local url = Url(line)
	ya.emit("reveal", { url.is_absolute and url or cwd:resolve(url), raw = true })
end

return M
