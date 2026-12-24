-- SETUP: Launch GNOME keyring daemon on startup
hl.on("hyprland.start", function()
	hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
end)
