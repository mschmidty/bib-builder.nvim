local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local conf = require("telescope.config").values
local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")
local utils = require("bib-builder.utils")
local bib_builder = require("bib-builder")

local M = {}

function M.search()
  local source_bib = bib_builder.opts.source_bib
  if source_bib then
    source_bib = vim.fn.expand(source_bib)
  end

  if not source_bib or vim.fn.filereadable(source_bib) == 0 then
    vim.notify("bib-builder: source_bib file not found or not specified: " .. (source_bib or "nil"), vim.log.levels.ERROR)
    return
  end

  local entries = utils.parse_bib_file(source_bib)

  if #entries == 0 then
    vim.notify("bib-builder: No bib entries found in " .. source_bib, vim.log.levels.INFO)
    return
  end

  pickers.new({}, {
    prompt_title = "Bib Entries",
    finder = finders.new_table({
      results = entries,
      entry_maker = function(entry)
        local author_raw = entry.fields.author or "Unknown Author"
        local title_raw = entry.fields.title or "No Title"
        local year = entry.fields.year or "n.d."
        
        -- Clean up Title (remove nested braces like {{Word}} or {W}ord)
        local title = title_raw:gsub("{", ""):gsub("}", "")

        -- Process author to "LastName et al" or "LastName"
        local author_display = author_raw
        if author_raw ~= "Unknown Author" then
          -- Simple logic to get first author's last name
          -- BibTeX formats: "First Last", "Last, First", "{Last}, First"
          local first_author = vim.split(author_raw, " and ", { plain = true })[1]
          local last_name = ""
          
          if first_author:find(",") then
            -- "Last, First" format
            last_name = first_author:match("^([^,]+)")
          else
            -- "First Last" format - take the last word
            last_name = first_author:match(".*%s+(.*)$") or first_author
          end
          
          -- Clean up braces if any
          last_name = last_name:gsub("{", ""):gsub("}", "")
          
          if author_raw:find(" and ") then
            author_display = last_name .. " et al"
          else
            author_display = last_name
          end
        end

        local display = string.format("%s, %s, %s", author_display, year, title)

        return {
          value = entry,
          display = display,
          ordinal = entry.key .. " " .. author_raw .. " " .. title,
        }
      end,
    }),
    sorter = conf.generic_sorter({}),
    attach_mappings = function(prompt_bufnr, map)
      actions.select_default:replace(function()
        local picker = action_state.get_current_picker(prompt_bufnr)
        local selections = picker:get_multi_selection()
        
        if #selections == 0 then
          table.insert(selections, action_state.get_selected_entry())
        end

        actions.close(prompt_bufnr)

        local dest_path = utils.get_destination_path()
        local added_count = 0
        local keys_to_insert = {}

        for _, selection in ipairs(selections) do
          if selection and selection.value then
            local entry = selection.value
            table.insert(keys_to_insert, "@" .. entry.key)
            if utils.append_to_bib(dest_path, entry.raw, entry.key) then
              added_count = added_count + 1
            end
          end
        end

        -- Insert citation keys into the document at cursor position
        if #keys_to_insert > 0 then
          local citation_str = table.concat(keys_to_insert, ", ")
          vim.api.nvim_put({ citation_str }, "c", false, true)
        end

        if added_count > 0 then
          vim.notify(string.format("bib-builder: Added %d entries to %s", added_count, dest_path))
        end
      end)
      return true
    end,
  }):find()
end

return M
