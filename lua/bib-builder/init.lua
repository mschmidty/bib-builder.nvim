local M = {}

M.opts = {
  source_bib = nil, -- Path to the source .bib file (required)
  default_dest = "references.bib", -- Default destination filename
  keymaps = true, -- Whether to create default keymaps
}

function M.setup(opts)
  M.opts = vim.tbl_deep_extend("force", M.opts, opts or {})

  if M.opts.source_bib then
    M.opts.source_bib = vim.fn.expand(M.opts.source_bib)
  end

  if M.opts.default_dest then
    M.opts.default_dest = vim.fn.expand(M.opts.default_dest)
  end

  if not M.opts.source_bib then
    vim.notify("bib-builder.nvim: source_bib must be specified in opts", vim.log.levels.ERROR)
    return
  end

  -- Create commands if needed
  vim.api.nvim_create_user_command("BibBuilderSearch", function()
    require("bib-builder.picker").search()
  end, {})

  -- Create keymaps if enabled
  if M.opts.keymaps then
    local search_fn = function()
      require("bib-builder.picker").search()
    end
    
    local group = vim.api.nvim_create_augroup("BibBuilderKeymaps", { clear = true })
    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      pattern = { "markdown", "rmd", "quarto", "tex", "typst" },
      callback = function()
        vim.keymap.set("n", "<leader>fb", search_fn, { buffer = true, desc = "Bib Builder: Find Citation", silent = true })
        vim.keymap.set("i", "!!", search_fn, { buffer = true, desc = "Bib Builder: Find Citation", silent = true })
      end,
    })
  end
end

return M
