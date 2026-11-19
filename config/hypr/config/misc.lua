hl.config({
	render = {
		cm_auto_hdr = 0,
	},
	animations = {
		enabled = true,
	},
	general = {
		layout = "dwindle",
		gaps_in = 3,
		gaps_out = 4,
	},
	dwindle = {
		preserve_split = true,
	},
	scrolling = {
		direction = "right",
	},
	misc = {
		col = {
			splash = "rgb(ff0000)",
		},
		initial_workspace_tracking = 0,
		middle_click_paste = false,
		enable_swallow = true,
		swallow_regex = "(kitty|ghostty|[Kk]onsole|Alacritty|gnome-terminal|xfce[0-9]?-terminal)",
		vrr = 3,
	},
	xwayland = {
		force_zero_scaling = true,
	},
	ecosystem = {
		no_update_news = true,
		no_donation_nag = true,
	},
})
