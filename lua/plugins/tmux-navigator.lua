-- ============================================================================
-- VIM-TMUX-NAVIGATOR
-- ============================================================================

return {
	"christoomey/vim-tmux-navigator",
	event = "VeryLazy",
	keys = {
		{ "<C-h>", "<cmd>TmuxNavigateLeft<CR>", desc = "Move to left window/pane" },
		{ "<C-j>", "<cmd>TmuxNavigateDown<CR>", desc = "Move to bottom window/pane" },
		{ "<C-k>", "<cmd>TmuxNavigateUp<CR>", desc = "Move to top window/pane" },
		{ "<C-l>", "<cmd>TmuxNavigateRight<CR>", desc = "Move to right window/pane" },
	},
}
