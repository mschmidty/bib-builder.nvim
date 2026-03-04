# bib-builder.nvim

A Neovim plugin to build a `.bib` file by picking entries from a source `.bib` file using Telescope.

## Features

- Search and pick BibTeX entries from a master source file.
- Automatically determines the destination `.bib` file:
  - Checks YAML frontmatter for a `bibliography:` field (e.g., in Markdown/LaTeX/Quarto/Typst).
  - Falls back to a default filename in the project root.
- Supports multi-selection in Telescope to add multiple entries at once.
- Prevents duplicate entries in the destination file.
- Clean display in Telescope: `Author, Year, Title`.

## Requirements

- [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim)

## Installation

Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "mschmidty/bib-builder.nvim",
  dependencies = { "nvim-telescope/telescope.nvim" },
  opts = {
    source_bib = "~/Documents/library.bib",
    default_dest = "references.bib"
  }
}
```

## Usage

By default, the plugin provides two keybindings for **Markdown, R Markdown, Quarto, LaTeX, and Typst** files:

- **Normal mode:** `<leader>fb` (Find Bibliography)
- **Insert mode:** `!!`

You can also run the search command manually:

```vim
:BibBuilderSearch
```

In the Telescope picker:

- Use `<Tab>` to multi-select entries.
- Use `<CR>` (Enter) to append selected entries to your bibliography file and insert the citation keys at your cursor.

## Configuration

| Option         | Description                                                             | Default            |
| -------------- | ----------------------------------------------------------------------- | ------------------ |
| `source_bib`   | **Required**. Path to your source BibTeX file (supports `~`).           | `nil`              |
| `default_dest` | Default filename for the bibliography if not specified in the document. | `"references.bib"` |
| `keymaps`      | Whether to create default keymaps (`<leader>fb` and `!!`).              | `true`             |

## Custom Keybindings

If you want to change the default keys, you can disable them in the `opts` and define your own:

```lua
require("bib-builder").setup({
  source_bib = "~/path/to/your/master.bib",
  keymaps = false, -- Disable default <leader>fb and !!
})

-- Define your own anywhere in your config
vim.keymap.set("n", "<leader>cx", ":BibBuilderSearch<CR>", { desc = "Search Citations" })
```
