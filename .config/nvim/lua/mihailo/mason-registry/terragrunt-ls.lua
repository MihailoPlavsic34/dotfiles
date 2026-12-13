-- terragrunt-ls built from a pinned main commit: the v0.0.6 release (mason-org's package) lacks hover
-- docs and has a broken go-to-definition. Built in a clone because go.mod's module path and replace
-- directives make `go install …@commit` (Mason's golang source) fail. Bump `rev`, then :MasonInstall --force terragrunt-ls.
-- IO (at install): git clone from GitHub, go build (GOTOOLCHAIN=auto may download a newer Go toolchain).
local rev = '0ef14f1635c697399e88584e26474e7ab77778db'

return {
  name = 'terragrunt-ls',
  description = 'Language server for Terragrunt configuration files (built from main).',
  homepage = 'https://github.com/gruntwork-io/terragrunt-ls',
  licenses = { 'MPL-2.0' },
  languages = { 'HCL' },
  categories = { 'LSP' },
  source = {
    id = 'pkg:github/gruntwork-io/terragrunt-ls@' .. rev,
    build = {
      run = 'go build -trimpath -o terragrunt-ls .\n',
    },
  },
  bin = {
    ['terragrunt-ls'] = 'terragrunt-ls',
  },
  neovim = {
    lspconfig = 'terragrunt_ls',
  },
}
