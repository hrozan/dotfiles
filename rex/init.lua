-- Rex configuration, migrated from kitty (~/.config/kitty/kitty.conf)
-- and Ghostty (~/.config/ghostty/config).

-- kitty.conf:74  map cmd+9 goto_tab 9
rex.bind("cmd+9", "client.tab.goto", { index = 9 })

-- kitty.conf:81  map ctrl+shift+t launch --type=tab --cwd=current --location=after
rex.bind("ctrl+shift+t", "client.tab.new")

-- kitty.conf:88  map cmd+shift+left move_tab_backward
rex.bind("shift+cmd+left", "client.tab.move", { direction = "backward" })

-- kitty.conf:89  map cmd+shift+right move_tab_forward
rex.bind("shift+cmd+right", "client.tab.move", { direction = "forward" })

-- kitty.conf:111 map cmd+shift+t combine : goto_layout splits : launch --location=vsplit --cwd=current
rex.bind("shift+cmd+t", "pane.split", { direction = "right" })
