-- Treesitter via nvim-treesitter `main`: makes sure the tree-sitter CLI is there (from Mason), installs
-- the base parsers, and on every FileType installs a missing parser and starts highlighting.
-- IO: Mason download of tree-sitter-cli; downloads and compiles parsers into stdpath('data')/site.
-- Out: vim.g.mihailo_ts_ready turns true once the base parsers are installed (bootstrap.sh waits on it).
-- Runs after lsp.lua (after/plugin loads alphabetically), which calls mason.setup and puts Mason's bin on PATH.
local ts = require('nvim-treesitter')

local base_parsers = {
  'c', 'lua', 'luadoc', 'vim', 'vimdoc', 'query',
  'javascript', 'python', 'markdown', 'markdown_inline',
  'terraform', 'hcl',
}

-- Calls done() once `tree-sitter` is executable, installing Mason's tree-sitter-cli first if needed.
local function with_cli(done)
  if vim.fn.executable('tree-sitter') == 1 then return done() end
  local registry = require('mason-registry')
  registry.refresh(function()
    local pkg = registry.get_package('tree-sitter-cli')
    if pkg:is_installing() then
      pkg:once('install:success', vim.schedule_wrap(done))
    else
      pkg:install({}, vim.schedule_wrap(function(ok, err)
        if ok then
          done()
        else
          vim.notify('tree-sitter-cli install failed: ' .. tostring(err), vim.log.levels.ERROR)
        end
      end))
    end
  end)
end

local function start(buf, lang)
  if vim.api.nvim_buf_is_valid(buf) then
    pcall(vim.treesitter.start, buf, lang)
  end
end

local function is_missing(lang)
  return vim.tbl_contains(ts.get_available(), lang) and not vim.tbl_contains(ts.get_installed(), lang)
end

local function mark_ready() vim.g.mihailo_ts_ready = true end

local missing_base = vim.tbl_filter(is_missing, base_parsers)
if #missing_base == 0 then
  mark_ready()
else
  vim.g.mihailo_ts_ready = false
  with_cli(function() ts.install(missing_base):await(vim.schedule_wrap(mark_ready)) end)
end

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('mihailo_treesitter', { clear = true }),
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(args.match)
    if not lang then return end
    if is_missing(lang) then
      with_cli(function()
        ts.install(lang):await(vim.schedule_wrap(function() start(args.buf, lang) end))
      end)
    else
      start(args.buf, lang)
    end
  end,
})
