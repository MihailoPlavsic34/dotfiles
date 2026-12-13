-- Plugins via the built-in vim.pack: installs any missing plugin at its nvim-pack-lock.json revision
-- (or `version` when not locked yet) and puts all of them on the runtimepath.
-- IO: git clones into stdpath('data')/site/pack/core/opt; reads and writes ~/.config/nvim/nvim-pack-lock.json.
-- The PackChanged hook must be registered before vim.pack.add, or it misses installs.
local gh = function(repo) return 'https://github.com/' .. repo end

vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('mihailo_pack_hooks', { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'nvim-treesitter' and (kind == 'install' or kind == 'update') then
      if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
      vim.cmd('TSUpdate')
    end
  end,
})

vim.pack.add({
  gh('nvim-lua/plenary.nvim'),
  gh('m4xshen/autoclose.nvim'),
  { src = gh('nvim-mini/mini.nvim'), version = vim.version.range('*') },
  { src = gh('nvim-telescope/telescope.nvim'), version = 'v0.2.2' },
  { src = gh('rose-pine/neovim'), name = 'rose-pine' },
  { src = gh('nvim-treesitter/nvim-treesitter'), version = 'main' },
  gh('ThePrimeagen/harpoon'),
  gh('mbbill/undotree'),
  gh('tpope/vim-fugitive'),
  gh('mason-org/mason.nvim'),
  gh('mason-org/mason-lspconfig.nvim'),
  gh('mfussenegger/nvim-lint'),

  gh('neovim/nvim-lspconfig'),
  gh('hrsh7th/nvim-cmp'),
  gh('hrsh7th/cmp-nvim-lsp'),
  gh('hrsh7th/cmp-buffer'),
  gh('hrsh7th/cmp-path'),
  gh('hrsh7th/cmp-cmdline'),
  gh('saadparwaiz1/cmp_luasnip'),
  gh('L3MON4D3/LuaSnip'),
  gh('rafamadriz/friendly-snippets'),

  gh('numToStr/Comment.nvim'),
}, { confirm = false })
