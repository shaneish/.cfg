local M = {}

M._node_level = 0

local function same_start(node1, node2)
  local start_row1, start_col1 = node1:start()
  local start_row2, start_col2 = node2:start()

  return start_row1 == start_row2 and start_col1 == start_col2
end

local function contains(outer, inner)
  local start_row1, start_col1, end_row1, end_col1 = outer:range()
  local start_row2, start_col2, end_row2, end_col2 = inner:range()

  local start_fits = start_row1 < start_row2 or (start_row1 == start_row2 and start_col1 <= start_col2)
  local end_fits = end_row1 > end_row2 or (end_row1 == end_row2 and end_col1 >= end_col2)

  return start_fits and end_fits
end

local function is_comment(node)
  local type = node:type()
  return type == 'comment' or type == 'line_comment' or type == 'block_comment'
end

local function set_node_level(path)
  M._node_level = 0

  local last_node = path[#path]
  for i = #path - 1, 2, -1 do
    local node = path[i]
    if same_start(node, last_node) then
      M._node_level = M._node_level + 1
    end
  end
end

local function move_cursor_to_node(node)
  local start_row, start_col = node:start()
  vim.api.nvim_win_set_cursor(0, { start_row + 1, start_col })
end

local function get_cursor()
  local cursor = vim.api.nvim_win_get_cursor(0)
  cursor.start = function()
    return cursor[1] - 1, cursor[2]
  end
  cursor.range = function()
    return cursor[1] - 1, cursor[2], cursor[1] - 1, cursor[2] + 1
  end
  return cursor
end

local function get_node_selection_range(node)
  local start_row, start_col, end_row, end_col = node:range()
  if end_col == 0 then
    -- Use the value of the last col of the previous row instead.
    end_col = #vim.api.nvim_buf_get_lines(0, end_row - 1, end_row, false)[1]
    end_row = end_row - 1
  end

  start_row = start_row + 1
  end_row = end_row + 1
  end_col = end_col - 1

  return start_row, start_col, end_row, end_col
end

local function get_root(parser, cursor)
  for _, tree in ipairs(parser:trees()) do
    local root = tree:root()
    if root and contains(root, cursor) then
      return root
    end
  end
end

local function get_connector(node, parser)
  for _, subparser in pairs(parser:children()) do
    for _, tree in ipairs(subparser:trees()) do
      local subroot = tree:root()
      if subroot and contains(node, subroot) then
        return subroot, subparser
      end
    end
  end
end

local function valid_children(node, options)
  local children = {}
  for child, _ in node:iter_children() do
    if child:named() and not (options and options.skip_comments and is_comment(child)) then
      table.insert(children, child)
    end
  end
  return children
end

local function is_valid_type(node, options)
  local valid_types = options and options.valid_types
  if not valid_types or not node then
    return false
  end
  local t = node:type()
  for _, vt in ipairs(valid_types) do
    if vt == t then
      return true
    end
  end
  return false
end

-- Outermost-first valid node in node's subtree, in document order.
local function find_first_valid_descendant(node, options)
  if is_valid_type(node, options) then
    return node
  end
  for _, child in ipairs(valid_children(node, options)) do
    local found = find_first_valid_descendant(child, options)
    if found then
      return found
    end
  end
end

-- Outermost-last valid node in node's subtree, in document order.
local function find_last_valid_descendant(node, options)
  if is_valid_type(node, options) then
    return node
  end
  local children = valid_children(node, options)
  for i = #children, 1, -1 do
    local found = find_last_valid_descendant(children[i], options)
    if found then
      return found
    end
  end
end

local function get_current_valid_node(options)
  local cursor = get_cursor()
  local main_parser = vim.treesitter.get_parser(0, nil, { error = false })
  if not main_parser then
    return
  end
  local root = get_root(main_parser, cursor)
  if not root then
    return
  end
  local row, col = cursor.start()
  local node = root:named_descendant_for_range(row, col, row, col)
  while node and not is_valid_type(node, options) do
    node = node:parent()
  end
  return node
end

-- Does `node` have no preceding real sibling with any valid content?
local function is_first_valid_content_child(node, options)
  local sibling = node:prev_named_sibling()
  while sibling do
    if find_first_valid_descendant(sibling, options) then
      return false
    end
    sibling = sibling:prev_named_sibling()
  end
  return true
end

local function is_last_valid_content_child(node, options)
  local sibling = node:next_named_sibling()
  while sibling do
    if find_first_valid_descendant(sibling, options) then
      return false
    end
    sibling = sibling:next_named_sibling()
  end
  return true
end

-- Undo a potential forward descent (find_first_valid_descendant) before searching backward.
local function get_rewind_pivot_for_prev(node, options)
  local n = node
  while true do
    local parent = n:parent()
    if not parent or is_valid_type(parent, options) then
      break
    end
    if not is_first_valid_content_child(n, options) then
      break
    end
    n = parent
  end
  return n
end

-- Undo a potential backward descent (find_last_valid_descendant) before searching forward.
local function get_rewind_pivot_for_next(node, options)
  local n = node
  while true do
    local parent = n:parent()
    if not parent or is_valid_type(parent, options) then
      break
    end
    if not is_last_valid_content_child(n, options) then
      break
    end
    n = parent
  end
  return n
end

local function get_next_valid_sibling(node, options)
  local n = get_rewind_pivot_for_next(node, options)
  while n do
    local sibling = n:next_named_sibling()
    while sibling do
      local found = find_first_valid_descendant(sibling, options)
      if found then
        return found
      end
      sibling = sibling:next_named_sibling()
    end

    if is_valid_type(n, options) then
      return nil
    end

    local parent = n:parent()
    if parent and is_valid_type(parent, options) then
      return nil
    end
    n = parent
  end
end

local function get_prev_valid_sibling(node, options)
  local n = get_rewind_pivot_for_prev(node, options)
  while n do
    local sibling = n:prev_named_sibling()
    while sibling do
      local found = find_last_valid_descendant(sibling, options)
      if found then
        return found
      end
      sibling = sibling:prev_named_sibling()
    end

    if is_valid_type(n, options) then
      return nil
    end

    local parent = n:parent()
    if parent and is_valid_type(parent, options) then
      return nil
    end
    n = parent
  end
end

local function get_valid_child(node, options)
  for _, child in ipairs(valid_children(node, options)) do
    local found = find_first_valid_descendant(child, options)
    if found then
      return found
    end
  end
end

local function get_valid_parent(node, options)
  local n = node:parent()
  while n do
    if is_valid_type(n, options) then
      return n
    end
    n = n:parent()
  end
end

local function goto_valid_with(node_getter, options)
  local current = get_current_valid_node(options)
  if not current then
    return
  end
  local new_node = node_getter(current, options)
  if not new_node then
    return
  end
  move_cursor_to_node(new_node)
  if options and options.highlight then
    require('tree-climber.highlight').highlight_node(new_node, options)
  end
end

local function collect_valid_nodes(node, options, acc)
  if is_valid_type(node, options) then
    table.insert(acc, node)
  end
  for _, child in ipairs(valid_children(node, options)) do
    collect_valid_nodes(child, options, acc)
  end
  return acc
end

local function get_valid_nodes_in_buffer(options)
  local cursor = get_cursor()
  local main_parser = vim.treesitter.get_parser(0, nil, { error = false })
  if not main_parser then
    return
  end
  local root = get_root(main_parser, cursor)
  if not root then
    return
  end
  return collect_valid_nodes(root, options, {})
end

-- Nearest valid node, by raw document position, after the cursor -- ignoring
-- tree depth entirely (unlike get_next_valid_sibling).
local function get_next_raw_valid_node(options)
  local nodes = get_valid_nodes_in_buffer(options)
  if not nodes then
    return
  end
  local row, col = get_cursor().start()
  for _, node in ipairs(nodes) do
    local sr, sc = node:start()
    if sr > row or (sr == row and sc > col) then
      return node
    end
  end
end

-- Nearest valid node, by raw document position, before the cursor -- ignoring
-- tree depth entirely (unlike get_prev_valid_sibling).
local function get_prev_raw_valid_node(options)
  local nodes = get_valid_nodes_in_buffer(options)
  if not nodes then
    return
  end
  local row, col = get_cursor().start()
  for i = #nodes, 1, -1 do
    local node = nodes[i]
    local sr, sc = node:start()
    if sr < row or (sr == row and sc < col) then
      return node
    end
  end
end

local function goto_raw_with(node_getter, options)
  if not (options and options.valid_types) then
    return
  end
  local new_node = node_getter(options)
  if not new_node then
    return
  end
  move_cursor_to_node(new_node)
  if options and options.highlight then
    require('tree-climber.highlight').highlight_node(new_node, options)
  end
end

local function find_next_nontrivial_parent(node, parser, options)
  local children = valid_children(node, options)

  if #children == 0 then
    local subroot, subparser = get_connector(node, parser)
    if not subroot or not subparser then
      return
    end
    return find_next_nontrivial_parent(subroot, subparser, options)
  end

  if #children == 1 then
    return find_next_nontrivial_parent(children[1], parser, options)
  end

  return node, parser
end

local function locate_node(path, parser, cursor, level, options)
  local next_parent, next_parser = find_next_nontrivial_parent(path[#path], parser, options)
  if not next_parent or not next_parser then
    return path, parser
  end

  for node, _ in next_parent:iter_children() do
    if node:named() and contains(node, cursor) and not (options and options.skip_comments and is_comment(node)) then
      table.insert(path, node)

      if same_start(node, cursor) then
        if level == 0 then
          return path, parser
        else
          return locate_node(path, parser, cursor, level - 1, options)
        end
      end

      return locate_node(path, parser, cursor, level, options)
    end
  end

  return path, parser
end

local function get_current_node_path(options)
  local cursor = get_cursor()
  local main_parser = vim.treesitter.get_parser(0, nil, { error = false })
  if not main_parser then
    return
  end

  local root = get_root(main_parser, cursor)
  if not root then
    return
  end

  return locate_node({ root }, main_parser, cursor, M._node_level, options)
end

local function get_next_sibling_path(path, parser, options)
  local node = path[#path]
  local next_sibling = node:next_named_sibling()

  if options and options.skip_comments then
    while next_sibling and is_comment(next_sibling) do
      next_sibling = next_sibling:next_named_sibling()
    end
  end

  if next_sibling then
    path[#path] = next_sibling
    return path
  end
end

local function get_prev_sibling_path(path, parser, options)
  local node = path[#path]
  local prev_sibling = node:prev_named_sibling()

  if options and options.skip_comments then
    while prev_sibling and is_comment(prev_sibling) do
      prev_sibling = prev_sibling:prev_named_sibling()
    end
  end

  if prev_sibling then
    path[#path] = prev_sibling
    return path
  end
end

local function get_parent_path(path, parser, options)
  if #path > 1 then
    path[#path] = nil
  end
  return path
end

local function get_child_path(path, parser, options)
  local next_parent, next_parser = find_next_nontrivial_parent(path[#path], parser, options)
  if not next_parent or not next_parser then
    return
  end

  path[#path + 1] = valid_children(next_parent, options)[1]
  return path
end

local function goto_with(new_path_getter, options)
  local path, parser = get_current_node_path(options)
  if not path or not parser then
    return
  end

  local new_path = new_path_getter(path, parser, options)
  if not new_path then
    return
  end

  set_node_level(new_path)

  local new_node = new_path[#new_path]
  move_cursor_to_node(new_node)
  if options and options.highlight then
    require('tree-climber.highlight').highlight_node(new_node, options)
  end
end

-- Swap the text of two nodes in the current buffer and put the cursor at the
-- start of `b`'s new location (replacement for nvim-treesitter's removed
-- ts_utils.swap_nodes).
local function swap_nodes(a, b)
  local bufnr = 0
  local a_text = vim.split(vim.treesitter.get_node_text(a, bufnr), '\n', { plain = true })
  local b_text = vim.split(vim.treesitter.get_node_text(b, bufnr), '\n', { plain = true })
  local ar = { a:range() }
  local br = { b:range() }

  local function replace(r, text)
    vim.api.nvim_buf_set_text(bufnr, r[1], r[2], r[3], r[4], text)
  end

  local row, col
  if ar[1] < br[1] or (ar[1] == br[1] and ar[2] < br[2]) then
    -- a comes first: edit the later node first so earlier positions stay valid
    replace(br, a_text)
    replace(ar, b_text)
    row, col = ar[1], ar[2]
  else
    replace(ar, b_text)
    replace(br, a_text)
    -- b's new text sits where a was, shifted by the size change of b's edit
    row, col = ar[1], ar[2]
    row = row + (#a_text - 1) - (br[3] - br[1])
    if ar[1] == br[3] then
      local last = a_text[#a_text]
      col = ar[2] - br[4] + #last + (#a_text == 1 and br[2] or 0)
    end
  end
  vim.api.nvim_win_set_cursor(0, { row + 1, col })
end

local function swap_with(new_path_getter, options)
  local path, parser = get_current_node_path(options)
  if not path or not parser then
    return
  end
  local node = path[#path]

  local new_path = new_path_getter(path, parser, options)
  if not new_path then
    return
  end
  local new_node = new_path[#new_path]

  set_node_level(new_path)
  swap_nodes(node, new_node)
end

M.goto_next = function(options)
  if options and options.valid_types then
    goto_valid_with(get_next_valid_sibling, options)
  else
    goto_with(get_next_sibling_path, options)
  end
end

M.goto_prev = function(options)
  if options and options.valid_types then
    goto_valid_with(get_prev_valid_sibling, options)
  else
    goto_with(get_prev_sibling_path, options)
  end
end

M.goto_parent = function(options)
  if options and options.valid_types then
    goto_valid_with(get_valid_parent, options)
  else
    goto_with(get_parent_path, options)
  end
end

M.goto_child = function(options)
  if options and options.valid_types then
    goto_valid_with(get_valid_child, options)
  else
    goto_with(get_child_path, options)
  end
end

M.goto_next_raw = function(options)
  goto_raw_with(get_next_raw_valid_node, options)
end

M.goto_prev_raw = function(options)
  goto_raw_with(get_prev_raw_valid_node, options)
end

M.swap_next = function(options)
  swap_with(get_next_sibling_path, options)
end

M.swap_prev = function(options)
  swap_with(get_prev_sibling_path, options)
end

M.select_node = function(options)
  local path, parser = get_current_node_path(options)
  if not path or not parser then
    return
  end
  local node = path[#path]

  local start_row, start_col, end_row, end_col = get_node_selection_range(node)
  vim.api.nvim_win_set_cursor(0, { start_row, start_col })

  local mode = vim.api.nvim_get_mode().mode
  if mode == 'v' or mode == 'V' or mode == '' then
    vim.cmd 'normal! o'
  else
    vim.cmd 'normal! v'
  end

  vim.api.nvim_win_set_cursor(0, { end_row, end_col })
end

M.highlight_node = function(options)
  local path, parser = get_current_node_path(options)
  if not path or not parser then
    return
  end
  local node = path[#path]
  require('tree-climber.highlight').highlight_node(node, options)
end

return M
