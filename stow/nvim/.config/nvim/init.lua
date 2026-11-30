-- Must set global leader before plugins
require("config.core")

-- Must load plugins before lsp configuration
require("config.lazy")

require("config.lsp.diagnostics")
require("config.lsp.keymaps")
