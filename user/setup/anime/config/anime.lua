-- UI: Route qbittorrent to silent special workspace
hl.window_rule({ match = { class = "(?i).*qbittorrent.*" }, workspace = "special:silent silent" })

-- SETUP: Launch anime background services on startup
hl.on("hyprland.start", function()
	hl.exec_cmd("qbittorrent")
	hl.exec_cmd("seanime")
end)
