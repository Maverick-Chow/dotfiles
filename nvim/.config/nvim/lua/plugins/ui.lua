-- rose pine moon (dark) / rose pine dawn (light), shared by auto-dark-mode and the manual toggle
local function set_theme(mode)
  vim.o.background = mode
  vim.cmd.colorscheme(mode == "dark" and "rose-pine-moon" or "rose-pine-dawn")
end

vim.api.nvim_create_user_command("ToggleTheme", function()
  set_theme(vim.o.background == "dark" and "light" or "dark")
end, { desc = "Toggle light/dark colourscheme" })
vim.keymap.set("n", "<leader>ub", "<cmd>ToggleTheme<CR>", { desc = "Toggle light/dark theme" })

return {
  {
    "rose-pine/neovim",
    name = "rose-pine",
    priority = 1000,
    config = function()
      require("rose-pine").setup({ dark_variant = "moon" })
      -- default until auto-dark-mode picks moon/dawn from the system appearance
      vim.cmd.colorscheme "rose-pine-moon"
    end,
  },
  {
    -- follow macOS appearance: rose pine moon (dark) / rose pine dawn (light).
    -- over ssh it would read the remote's theme, so only run it on the Mac
    "f-person/auto-dark-mode.nvim",
    cond = vim.fn.has("mac") == 1 and not vim.g.minimal,
    lazy = false,
    opts = {
      set_dark_mode = function() set_theme("dark") end,
      set_light_mode = function() set_theme("light") end,
      update_interval = 3000,
      fallback = "dark",
    },
  },
  {
    "j-hui/fidget.nvim",
    cond = not vim.g.minimal,
    opts = {},
  },
  {
    "nvim-lualine/lualine.nvim",
    config = function()
      -- theme defaults to "auto", which follows the active colorscheme
      require('lualine').setup({})
    end
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    cond = not vim.g.minimal,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    config = function()
      vim.keymap.set('n', '<C-t>', ':Neotree toggle float<CR>')
    end
  },
  {
    "folke/which-key.nvim",
    cond = not vim.g.minimal,
    event = "VeryLazy",
    opts = {
      preset = "helix",
      spec = {
        { "<leader>g", group = "Git" },
        { "<leader>s", group = "Search and Find" },
        { "<leader>u", group = "Toggles" },
        { "<leader>w", group = "Window management" },
        { "[", group = "Previous ..." },
      }
    },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer Local Keymaps (which-key)",
      },
    },
  }
}
