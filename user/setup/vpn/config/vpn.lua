-- SETUP: Enable VPN on startup
hl.on("hyprland.start", function() hl.exec_cmd("vpn on --wait") end)

-- UI: Toggle VPN connection
hl.bind("SUPER + SHIFT + V", hl.dsp.exec_cmd("vpn toggle"))
