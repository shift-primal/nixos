return {
	mason = false,
	-- blink.cmp sends every server the character that started completion, even
	-- ones it never registered (like Tailwind's ":"). TypeScript 7 panics on
	-- those, so send them to tsc as a plain completion request instead.
	on_init = function(client)
		local triggers = vim.tbl_get(client.server_capabilities, "completionProvider", "triggerCharacters") or {}
		local request = client.request
		client.request = function(self, method, params, ...)
			local ctx = method == "textDocument/completion" and params and params.context
			if ctx and ctx.triggerCharacter and not vim.tbl_contains(triggers, ctx.triggerCharacter) then
				params.context = { triggerKind = vim.lsp.protocol.CompletionTriggerKind.Invoked }
			end
			return request(self, method, params, ...)
		end
	end,
	settings = {
		["js/ts"] = {
			format = { enabled = false },
			preferences = {
				importModuleSpecifier = "non-relative",
				autoImportFileExcludePatterns = {
					"**/node_modules/@base-ui/react/**",
				},
			},

			suggest = {
				autoImports = true,
				includeCompletionsForModuleExports = true,
			},

			inlayHints = {
				parameterNames = { enabled = "all" },
				parameterTypes = { enabled = false },
				variableTypes = { enabled = false },
				propertyDeclarationTypes = { enabled = true },
				functionLikeReturnTypes = { enabled = false },
				enumMemberValues = { enabled = true },
			},
		},
	},
}
