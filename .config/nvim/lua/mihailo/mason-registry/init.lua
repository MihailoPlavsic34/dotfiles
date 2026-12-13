-- Local Mason registry (listed before mason-org's in lsp.lua, so it wins on a name clash).
-- Out: package name -> module returning its registry spec.
return {
  ['terragrunt-ls'] = 'mihailo.mason-registry.terragrunt-ls',
}
