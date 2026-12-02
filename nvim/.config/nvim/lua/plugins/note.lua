-- Vault location comes from $OBSIDIAN_PATH; obsidian.nvim is skipped when it's unset
local vault = os.getenv("OBSIDIAN_PATH")

-- Pull the vault when nvim first opens a note, and auto commit and push 60s after the last
-- write. A lock keeps two nvim instances from running git at the same time; whichever fires
-- second usually finds nothing to commit.
if vault then
  local lock = [[
    lock=.git/vault-sync.lock
    shlock -f "$lock" -p $$ || exit 75
    trap 'rm -f "$lock"' EXIT
  ]]

  -- exit codes: 0 pulled changes, 3 already up to date, 75 another nvim holds the lock, else failure
  local pull_cmd = { "sh", "-c", lock .. [[
    before=$(git rev-parse HEAD)
    git pull -q --rebase --autostash || { git rebase --abort 2>/dev/null; exit 1; }
    [ "$(git rev-parse HEAD)" = "$before" ] && exit 3
    exit 0
  ]] }

  local function pull()
    vim.system(pull_cmd, { cwd = vault, text = true }, vim.schedule_wrap(function(res)
      if res.code == 0 then
        -- reload any note that was opened before the pull finished
        vim.cmd.checktime()
        vim.notify("Vault pulled", vim.log.levels.INFO)
      elseif res.code == 75 then
        vim.defer_fn(pull, 5000)
      elseif res.code ~= 3 then
        vim.notify("Vault pull failed:\n" .. res.stderr, vim.log.levels.ERROR)
      end
    end))
  end

  vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
    pattern = vault .. "/*",
    once = true,
    callback = pull,
  })

  -- exit codes: 0 pushed, 3 nothing to push, 75 another nvim holds the lock, else failure
  local script = lock .. [[
    if [ -n "$(git status --porcelain)" ]; then
      git add -A && git commit -qm "vault: $(date '+%F %T')" || exit 1
    fi
    [ -z "$(git rev-list @{u}..HEAD)" ] && exit 3
    git pull -q --rebase || { git rebase --abort; exit 1; }
    git push -q
  ]]
  local cmd = { "sh", "-c", script }
  local timer = vim.uv.new_timer()

  local function sync()
    vim.system(cmd, { cwd = vault, text = true }, vim.schedule_wrap(function(res)
      if res.code == 0 then
        vim.notify("Vault pushed", vim.log.levels.INFO)
      elseif res.code == 75 then
        -- the other nvim is mid-sync; retry so our write isn't missed
        timer:start(5000, 0, vim.schedule_wrap(sync))
      elseif res.code ~= 3 then
        vim.notify("Vault sync failed:\n" .. res.stderr, vim.log.levels.ERROR)
      end
    end))
  end

  vim.api.nvim_create_autocmd("BufWritePost", {
    pattern = vault .. "/*",
    callback = function()
      -- restart the countdown on every save so a burst of writes becomes one commit
      timer:stop()
      timer:start(60000, 0, vim.schedule_wrap(sync))
    end,
  })

  -- flush a pending commit on quit; nvim is closing, so report failures through macOS
  vim.api.nvim_create_autocmd("VimLeavePre", {
    callback = function()
      if not timer:is_active() then return end
      timer:stop()
      local res = vim.system(cmd, { cwd = vault, text = true }):wait()
      if res.code ~= 0 and res.code ~= 3 and res.code ~= 75 then
        vim.system({ "osascript", "-e", "on run argv", "-e",
          'display notification (item 1 of argv) with title "Vault sync failed"',
          "-e", "end run", res.stderr }):wait()
      end
    end,
  })
end

return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons", -- optional, for icons
    },
    opts = {
      latex = {
        enabled = true,
        converter = "latex2text",
        highlight = "RenderMarkdownMath",
        top_pad = 0,
        bottom_pad = 0,
      },
    },
  },
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*",
    cond = vault ~= nil,
    lazy = true,
    event = vault and {
      "BufReadPre " .. vault .. "/*.md",
      "BufNewFile " .. vault .. "/*.md",
    } or nil,
    opts = {
      legacy_commands = false, -- use :Obsidian <subcommand> instead of :ObsidianX
      picker = { name = "snacks.picker" },
      workspaces = {
        {
          name = "vault",
          path = vault,
        },
      },
      ui = { enable = false }, -- render-markdown.nvim handles rendering
      attachments = { folder = "assets/imgs" }, -- same folder as the Obsidian app's attachmentFolderPath
      -- note_id_func = function(title)
      --   -- Create note IDs in a Zettelkasten format with a timestamp and a suffix.
      --   -- In this case a note with the title 'My new note' will be given an ID that looks
      --   -- like '1657296016-my-new-note', and therefore the file name '1657296016-my-new-note.md'
      --   local suffix = ""
      --   if title ~= nil then
      --     -- If title is given, transform it into valid file name.
      --     suffix = title:gsub(" ", "-"):gsub("[^A-Za-z0-9-]", ""):lower()
      --   else
      --     -- If title is nil, just add 4 random uppercase letters to the suffix.
      --     for _ = 1, 4 do
      --       suffix = suffix .. string.char(math.random(65, 90))
      --     end
      --   end
      --   return tostring(os.time()) .. "-" .. suffix
      -- end,
    },
    keys = {
      { "<leader>ob", "<cmd>Obsidian backlinks<cr>", desc = "Obsidian Backlinks" },
      { "<leader>ol", ":Obsidian link<cr>", mode = "v", desc = "Obsidian Link" },
      { "<leader>on", "<cmd>Obsidian new<cr>", desc = "Obsidian New" },
      { "<leader>oe", ":Obsidian extract_note<cr>", mode = "v", desc = "Obsidian Extract" },
      { "<leader>oq", "<cmd>Obsidian quick_switch<cr>", desc = "Obsidian QuickSwitch" },
      { "<leader>os", "<cmd>Obsidian search<cr>", desc = "Obsidian Search" },
      { "<leader>ot", "<cmd>Obsidian tags<cr>", desc = "Obsidian Tags" },
      { "<leader>op", "<cmd>Obsidian paste_img<cr>", desc = "Obsidian Paste Image" },
    }
  },
  {
    "shortcuts/no-neck-pain.nvim",
    version = "*",
    opts = { width = 100 },
    keys = {
      { "<leader>z", "<cmd>NoNeckPain<cr>", desc = "Toggle centred mode" },
    },
  }
}

