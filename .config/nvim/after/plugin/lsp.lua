-- LSP on the built-in vim.lsp (nvim 0.11+): Mason installs the servers and mason-lspconfig enables every
-- installed one; nvim-lspconfig supplies their base configs, merged with the overrides below.
-- IO: Mason downloads missing servers and mihailo_mason_tools on interactive start (UIEnter);
-- bootstrap.sh installs the tools headless with :MasonInstall.
-- Neovim already maps K, [d, ]d, grn, gra, grr, gri, grt, gO and <C-s> on attach; the rest is in LspAttach.
require('mason').setup({
	registries = {
		'lua:mihailo.mason-registry',
		'github:mason-org/mason-registry',
	},
})
require('mason-lspconfig').setup({
	ensure_installed = {
		'pyright', 'rust_analyzer', 'yamlls', 'dockerls', 'bashls', 'terraformls', 'terragrunt_ls',
		'gopls', 'html', 'htmx', 'ts_ls', 'jsonls', 'sqls', 'lua_ls',
	},
})

-- Non-LSP Mason packages: bashls runs shellcheck and shfmt; pre-commit hooks also use tflint and yamllint.
-- bootstrap.sh checks the same list.
vim.g.mihailo_mason_tools = { 'shellcheck', 'shfmt', 'tflint', 'yamllint' }
vim.api.nvim_create_autocmd('UIEnter', {
	once = true,
	callback = function()
		local registry = require('mason-registry')
		registry.refresh(function()
			for _, name in ipairs(vim.g.mihailo_mason_tools) do
				local pkg = registry.get_package(name)
				if not pkg:is_installed() then pkg:install() end
			end
		end)
	end,
})

vim.lsp.config('*', {
	capabilities = require('cmp_nvim_lsp').default_capabilities(),
})

vim.lsp.config('terraformls', {
	init_options = {
		experimentalFeatures = {
			prefillRequiredFields = true,
		},
	},
})

vim.lsp.config('sqls', {
	cmd = { 'sqls', '-config', './.sqls.yaml' },
})

vim.lsp.config('yamlls', {
	settings = {
		yaml = {
			schemaStore = {
				enable = true,
			},
			schemas = {
				["http://json.schemastore.org/github-workflow"] = ".github/workflows/*",
				["http://json.schemastore.org/github-action"] = ".github/action.{yml,yaml}",
				["http://json.schemastore.org/ansible-stable-2.9"] = "roles/tasks/*.{yml,yaml}",
				["http://json.schemastore.org/prettierrc"] = ".prettierrc.{yml,yaml}",
				["http://json.schemastore.org/kustomization"] = "kustomization.{yml,yaml}",
				["http://json.schemastore.org/ansible-playbook"] = "*play*.{yml,yaml}",
				["http://json.schemastore.org/chart"] = "Chart.{yml,yaml}",
				["https://json.schemastore.org/dependabot-v2"] = ".github/dependabot.{yml,yaml}",
				["https://raw.githubusercontent.com/OAI/OpenAPI-Specification/main/schemas/v3.1/schema.json"] =
				"*api*.{yml,yaml}",
				["https://raw.githubusercontent.com/compose-spec/compose-spec/master/schema/compose-spec.json"] =
				"*docker-compose*.{yml,yaml}",
				["https://raw.githubusercontent.com/argoproj/argo-workflows/master/api/jsonschema/schema.json"] =
				"*flow*.{yml,yaml}",
				["https://raw.githubusercontent.com/josa42/jsonschema-bitbucket-pipelines/master/schema/bitbucket-pipeline.schema.json"] =
				"*bitbucket*.{yml,yaml}",
				kubernetes = "**/k8s/**/*.{yml,yaml}",
			},
		},
	},
})

vim.api.nvim_create_autocmd('LspAttach', {
	group = vim.api.nvim_create_augroup('mihailo_lsp_attach', { clear = true }),
	callback = function(ev)
		local map = function(mode, lhs, rhs, desc)
			vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
		end
		map('n', 'gd', vim.lsp.buf.definition, 'Go to definition')
		map('n', 'gD', vim.lsp.buf.declaration, 'Go to declaration')
		map('n', 'gi', vim.lsp.buf.implementation, 'Go to implementation')
		map('n', 'go', vim.lsp.buf.type_definition, 'Go to type definition')
		map('n', 'gr', vim.lsp.buf.references, 'Go to references')
		map('n', 'gs', vim.lsp.buf.signature_help, 'Signature help')
		map('n', 'gl', vim.diagnostic.open_float, 'Show diagnostic')
		map('n', '<F2>', vim.lsp.buf.rename, 'Rename symbol')
		map({ 'n', 'x' }, '<F3>', function() vim.lsp.buf.format({ async = true }) end, 'Format')
		map({ 'n', 'x' }, '<F4>', vim.lsp.buf.code_action, 'Code action')
		map('n', '<leader>vws', vim.lsp.buf.workspace_symbol, 'Workspace symbol')
		map('n', '<leader>vd', vim.diagnostic.open_float, 'Show diagnostic')
		map('n', '<leader>vca', vim.lsp.buf.code_action, 'Code action')
		map('n', '<leader>vrr', vim.lsp.buf.references, 'References')
		map('n', '<leader>vrn', vim.lsp.buf.rename, 'Rename symbol')
		map('i', '<C-h>', vim.lsp.buf.signature_help, 'Signature help')
	end,
})

vim.diagnostic.config({
	virtual_text = true
})
