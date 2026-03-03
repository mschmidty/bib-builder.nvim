local M = {}

-- Find project root or current directory
local function get_project_root()
  local root_patterns = { ".git", "Makefile", "package.json", "references.bib" }
  local root = vim.fs.find(root_patterns, { upward = true, stop = vim.loop.os_homedir() })[1]
  if root then
    return vim.fs.dirname(root)
  end
  return vim.fn.getcwd()
end

-- Check YAML frontmatter for "bibliography: ..."
function M.get_destination_path()
  local lines = vim.api.nvim_buf_get_lines(0, 0, 50, false) -- Check first 50 lines
  local is_yaml = false
  local dest = nil

  for _, line in ipairs(lines) do
    if line:match("^---%s*$") then
      if is_yaml then
        break -- End of YAML block
      else
        is_yaml = true
      end
    elseif is_yaml then
      local bib_path = line:match("^bibliography:%s*[\"']?(.-)[\"']?%s*$")
      if bib_path then
        dest = bib_path
        break
      end
    end
  end

  if dest then
    dest = vim.fn.expand(dest)
    -- Handle relative path if it's not absolute
    if not dest:match("^/") and not dest:match("^%a+:") then -- not absolute (unix or windows)
      local buf_name = vim.api.nvim_buf_get_name(0)
      if buf_name ~= "" then
        local buf_dir = vim.fs.dirname(buf_name)
        return buf_dir .. "/" .. dest
      end
    end
    return dest
  end

  -- Fallback to default in root
  local bib_builder = require("bib-builder")
  local config = bib_builder.opts
  local default_dest = vim.fn.expand(config.default_dest)

  if default_dest:match("^/") or default_dest:match("^%a+:") then
    return default_dest
  end

  return get_project_root() .. "/" .. default_dest
end

-- Read the full entry from source_bib starting from the line where the key is found
function M.extract_entry(source_path, key)
  local file = io.open(source_path, "r")
  if not file then
    return nil
  end

  local entry = ""
  local found = false
  local brace_count = 0
  
  -- Escape special characters in key for pattern matching
  local escaped_key = key:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")

  for line in file:lines() do
    if not found then
      -- Search for the start of the entry e.g. @article{key,
      -- This matches @any_type{key, or @any_type{key}
      if line:match("^@%s*[%w_]+%s*{%s*" .. escaped_key .. "%s*[,}]") then
        found = true
        entry = entry .. line .. "\n"
        
        -- Count braces to find the end
        local _, open_count = line:gsub("{", "")
        local _, close_count = line:gsub("}", "")
        brace_count = brace_count + open_count - close_count
        
        if brace_count <= 0 and (line:match("}%s*$") or line:match("}%s*%%")) then
          break -- Single line entry?
        end
      end
    else
      entry = entry .. line .. "\n"
      local _, open_count = line:gsub("{", "")
      local _, close_count = line:gsub("}", "")
      brace_count = brace_count + open_count - close_count
      if brace_count <= 0 then
        break
      end
    end
  end

  file:close()
  return entry ~= "" and entry or nil
end

-- Parse the bib file and return a list of entries with key, title, author, etc.
function M.parse_bib_file(path)
  local file = io.open(path, "r")
  if not file then return {} end

  local entries = {}
  local current_entry = nil
  local brace_count = 0

  for line in file:lines() do
    if not current_entry then
      -- Start of a new entry
      local type, key = line:match("^@%s*([%w_]+)%s*{%s*([^,}%s]+)")
      if type and type:lower() ~= "comment" and type:lower() ~= "preamble" and type:lower() ~= "string" then
        current_entry = {
          type = type,
          key = key,
          raw = line .. "\n",
          fields = {}
        }
        
        local _, open_count = line:gsub("{", "")
        local _, close_count = line:gsub("}", "")
        brace_count = open_count - close_count
        
        if brace_count <= 0 and (line:match("}%s*$") or line:match("}%s*%%")) then
          table.insert(entries, current_entry)
          current_entry = nil
        end
      end
    else
      current_entry.raw = current_entry.raw .. line .. "\n"
      
      -- Simple field extraction: field = {value} or field = "value"
      local field, value = line:match("^%s*([%w_]+)%s*=%s*[{%\"'](.-)[}%\"']%s*,?%s*$")
      if field then
        current_entry.fields[field:lower()] = value
      end

      local _, open_count = line:gsub("{", "")
      local _, close_count = line:gsub("}", "")
      brace_count = brace_count + open_count - close_count
      if brace_count <= 0 then
        table.insert(entries, current_entry)
        current_entry = nil
      end
    end
  end

  file:close()
  return entries
end

function M.is_entry_in_file(dest_path, key)
  local file = io.open(dest_path, "r")
  if not file then
    return false
  end

  local escaped_key = key:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
  for line in file:lines() do
    if line:match("^@%s*[%w_]+%s*{%s*" .. escaped_key .. "%s*[,}]") then
      file:close()
      return true
    end
  end

  file:close()
  return false
end

function M.append_to_bib(dest_path, entry, key)
  if M.is_entry_in_file(dest_path, key) then
    vim.notify("bib-builder: Entry " .. key .. " already exists in " .. dest_path, vim.log.levels.WARN)
    return false
  end

  local file = io.open(dest_path, "a")
  if not file then
    -- Try to create parent directory if it doesn't exist
    local dir = vim.fs.dirname(dest_path)
    vim.fn.mkdir(dir, "p")
    file = io.open(dest_path, "a")
  end

  if file then
    file:write("\n" .. entry .. "\n")
    file:close()
    return true
  else
    vim.notify("bib-builder: Could not open " .. dest_path .. " for writing", vim.log.levels.ERROR)
    return false
  end
end

return M
