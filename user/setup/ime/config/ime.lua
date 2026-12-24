-- SETUP: Configure input method environment
hl.env("XMODIFIERS", "@im=fcitx")

-- SETUP: Launch input method daemon on startup
hl.on("hyprland.start", function()
	hl.exec_cmd("fcitx5 -d -r")
end)
