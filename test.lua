-- Mock Neovim environment if necessary, or just run with nvim -l
package.path = "lua/?.lua;lua/?/init.lua;" .. package.path
local utils = require("bib-builder.utils")
local bib_builder = require("bib-builder")

-- Set up mock configuration
bib_builder.setup({
  source_bib = "test_source.bib",
  default_dest = "references.bib"
})

-- Test 1: Extract Einstein1905
local einstein = utils.extract_entry("test_source.bib", "Einstein1905")
print("Extracted Einstein:")
print(einstein)

-- Test 2: Get destination path for test_document.md
-- We'll load the document into a buffer.
vim.cmd("edit test_document.md")
local dest = utils.get_destination_path()
print("Destination path for test_document.md:")
print(dest)

-- Test 4: Parse bib file
local entries = utils.parse_bib_file("test_source.bib")
print("Parsed entries:")
for _, entry in ipairs(entries) do
  print(string.format("Key: %s, Author: %s, Year: %s, Title: %s", 
    entry.key, 
    entry.fields.author or "nil", 
    entry.fields.year or "nil", 
    entry.fields.title or "nil"))
end
