-- Minimal mode (remote machines, old nvim): core editing only, no LSP, completion,
-- treesitter or notes. On by default off macOS or on nvim < 0.10; NVIM_MINIMAL=1/0 forces it.
if vim.env.NVIM_MINIMAL then
  vim.g.minimal = vim.env.NVIM_MINIMAL == "1"
else
  vim.g.minimal = vim.fn.has("mac") == 0 or vim.fn.has("nvim-0.10") == 0
end

require("config.options")
require("config.mappings")
require("config.lazy")
