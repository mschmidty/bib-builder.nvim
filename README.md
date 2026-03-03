# bib-builder.nvim

A Neovim plugin to build a `.bib` file by picking entries from a source `.bib` file using Telescope.

## Features
- Search and pick BibTeX entries from a master source file.
- Automatically determines the destination `.bib` file:
  - Checks YAML frontmatter for a `bibliography:` field (e.g., in Markdown/LaTeX).
  - Falls back to a default filename in the project root.
- Supports multi-selection in Telescope to add multiple entries at once.
- Prevents duplicate entries in the destination file.

## Requirements
- [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim)

## Installation

Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "your-username/bib-builder.nvim",
  dependencies = { "nvim-telescope/telescope.nvim" },
  opts = {
    source_bib = "/path/to/your/master.bib",
    default_dest = "references.bib"
  }
}
```

## Usage

Run the following command to search for entries:

```vim
:BibBuilderSearch
```

In the Telescope picker:
- Use `<Tab>` to multi-select entries.
- Use `<CR>` (Enter) to append selected entries to your bibliography file.

## Configuration

| Option | Description | Default |
| --- | --- | --- |
| `source_bib` | **Required**. Path to your source BibTeX file. | `nil` |
| `default_dest` | Default filename for the bibliography if not specified in the document. | `"references.bib"` |
| `keymaps` | Whether to create default keymaps (`<leader>fb`). | `true` |
