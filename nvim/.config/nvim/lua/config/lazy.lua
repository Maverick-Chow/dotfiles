local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

if vim.g.vscode then
  require("lazy").setup({
    spec = {
      { import = "plugins.treesitter" },
    },
  })
elseif vim.g.minimal then
  require("lazy").setup({
    spec = {
      -- specs in these files that need a full setup are skipped with `cond = not vim.g.minimal`
      { import = "plugins.ui" },
      { import = "plugins.telescope" },
      { import = "plugins.pane-management" },
    },
    -- the repo's lockfile pins versions for the full setup on the Mac; keep remote pins local
    lockfile = vim.fn.stdpath("data") .. "/lazy-lock.json",
  })
else
  require("lazy").setup({
    spec = {
      { import = "plugins" },
    },
  })
end
