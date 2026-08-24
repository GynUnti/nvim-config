-- ============================================================================
-- LUASNIP + FRIENDLY-SNIPPETS
-- ============================================================================
-- LuaSnip is the snippet engine; friendly-snippets is the actual collection
-- of snippets (HTML boilerplate, React components, Python defs, etc.).
-- NOTE: lsp.lua already lists LuaSnip as a dependency of blink.cmp.
-- lazy.nvim merges duplicate specs, so this file just adds dependencies
-- and the snippet loader config.
-- ============================================================================

return {
	"L3MON4D3/LuaSnip",
	dependencies = { "rafamadriz/friendly-snippets" },
	config = function()
		-- Load all VS Code-style snippets from friendly-snippets
		require("luasnip.loaders.from_vscode").lazy_load()

		-- Optional: load your own custom snippets from ~/.config/nvim/snippets/
		-- require("luasnip.loaders.from_vscode").lazy_load({ paths = { vim.fn.stdpath("config") .. "/snippets" } })
	end,
}
