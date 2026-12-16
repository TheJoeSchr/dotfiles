local folder_sizes = {}
local folder_loading = {}

function Linemode:size_and_mtime()
	local s = tostring(self._file.cha.mtime or "")
	local label = ""

	-- "Di 29 Okt 2024 12:17:45" -> weekday, day, month, year, HH:MM(:SS)
	local day, mon, year, hm = s:match("^%S+ (%d+) (%S+) (%d%d%d%d) (%d%d:%d%d)")
	if year then
		if year == os.date("%Y") then
			label = string.format("%s %s %s", mon, day, hm) -- same year: with time
		else
			label = string.format("%s %s  %s", mon, day, year) -- other year: with year
		end
	end

	local size_str
	if self._file.cha.is_dir then
		local url = tostring(self._file.url)
		if folder_sizes[url] then
			size_str = ya.readable_size(folder_sizes[url]) or "0 B"
		elseif folder_loading[url] then
			local f = io.open(folder_loading[url], "r")
			if f then
				local content = f:read("*all")
				f:close()
				if content and content ~= "" then
					local bytes = tonumber(content:match("^%s*(%d+)")) or 0
					os.remove(folder_loading[url])
					folder_sizes[url] = bytes
					folder_loading[url] = nil
					size_str = ya.readable_size(bytes) or "0 B"
				else
					size_str = "..."
				end
			else
				size_str = "..."
			end
		else
			local out_file = os.tmpname()
			folder_loading[url] = out_file
			local cmd = string.format(
				"sh -c 'size=$(du -sb -- \"$1\" 2>/dev/null | cut -f1); echo \"${size:-0}\" > \"$2\" && (ya emit render 2>/dev/null || true)' _ %q %q &",
				url,
				out_file
			)
			os.execute(cmd)
			size_str = "..."
		end
	else
		local size = self._file:size()
		size_str = size and ya.readable_size(size) or "!"
	end

	return string.format("%s %s", size_str, label)
end

function Status:name()
	local h = self._tab.current.hovered
	if not h then
		return ui.Line({})
	end

	local linked = ""
	if h.link_to ~= nil then
		linked = " -> " .. tostring(h.link_to)
	end
	return ui.Line(" " .. h.name .. linked)
end

require("folder-rules"):setup()
require("full-border"):setup()

-- takes too long to load, and the features are not that useful
require("augment-command"):setup({
	prompt = true,
	default_item_group_for_prompt = "hovered",
	smart_enter = true,
	smart_paste = true,
	enter_archives = true,
	extract_retries = 3,
	must_have_hovered_item = true,
	skip_single_subdirectory_on_enter = false,
	skip_single_subdirectory_on_leave = true,
	wraparound_file_navigation = true,
})

require("relative-motions"):setup({ show_numbers = false, show_motion = true })
require("custom-shell"):setup({
	history_path = "default",
	save_history = true,
})

-- Show the status of Git file changes as linemode in the file list.
require("git"):setup()
