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

	local size = self._file:size()
	return string.format("%s %s", size and ya.readable_size(size) or "-", label)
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
