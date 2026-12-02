-- tmux bindings
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>r", "client.config.reload")
rex.bind("ctrl+a>shift+-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
-- Resize (5 cells)
rex.bind("ctrl+a>j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+a>k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+a>l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("ctrl+a>h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+a>m", "pane.zoom")

-- Command palette and pickers
rex.bind("ctrl+a>shift+;", "client.palette.toggle")
rex.bind("ctrl+a>s", "session.switch")       -- sessions
rex.bind("ctrl+a>f", "pane.view_activity")   -- agents

-- New tab
rex.bind("ctrl+a>c", "client.tab.new")

-- Tab navigation and management (tmux defaults)
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>w", "pane.go_to")           -- blocks (Go to Anything)
rex.bind("ctrl+a>,", "client.tab.rename")
rex.bind("ctrl+a>shift+7", "client.tab.close")
rex.bind("ctrl+a>shift+1", "pane.move_to_new_tab")

-- Tab switcher (1-9)
rex.bind("ctrl+a>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+a>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+a>3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+a>4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+a>5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+a>6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+a>7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+a>8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+a>9", "client.tab.goto", { index = 9 })

-- Pane management (tmux defaults)
rex.bind("ctrl+a>x", "pane.close")
rex.bind("ctrl+a>;", "pane.focus_previous")
rex.bind("ctrl+a>o", "pane.focus_next")
rex.bind("ctrl+a>shift+]", "pane.move", { direction = "right" })
rex.bind("ctrl+a>shift+[", "pane.move", { direction = "left" })

-- Session management (tmux defaults)
rex.bind("ctrl+a>shift+4", "session.rename")

-- Floating panes (minimize actions toggle: press again to show)
rex.bind("ctrl+a>t", "pane.new_floating")
rex.bind("ctrl+a>shift+t", "pane.float")
rex.bind("ctrl+a>z", "pane.minimize_floating")
rex.bind("ctrl+a>shift+z", "pane.minimize_all_floating")

-- Pane focus (vim-tmux-navigator style): in (n)vim, pass ctrl-hjkl through so it can move
-- between its own windows; nvim runs `rex focus <dir>` itself at its edge
local nav_keys = { left = "ctrl+h", down = "ctrl+j", up = "ctrl+k", right = "ctrl+l" }
rex.action{
  name  = "nav",
  title = "Navigate Pane or Vim Window",
  args  = { direction = "string" },
  run   = function(ctx, args)
    local p = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
    local name = p and p.foreground and p.foreground.name or ""
    if name == "nvim" or name == "vim" then
      rex.client.queue("pane.send_key", { key = nav_keys[args.direction] })
    else
      rex.client.queue("pane.focus", { direction = args.direction })
    end
  end,
}
for dir, key in pairs(nav_keys) do
  rex.bind(key, "nav", { direction = dir })
end
