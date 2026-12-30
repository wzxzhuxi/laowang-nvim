local M = {}

local text_art = {
  "│  │ ┌─── │    │    ╭──╮    ┌─── ┌──╮ ┌─┐ ┌─── │  │ ┌──┐",
  "│  │ │    │    │    │  │    │    │  │  │  │    │╲ │ │  │",
  "├──┤ ├──  │    │    │  │    ├──  ├──┘  │  ├──  │ ╲│ │  │",
  "│  │ │    │    │    │  │    │    │ ╲   │  │    │  │ │  │",
  "│  │ └─── └─── └─── ╰──╯ ,  │    │  ╲ └─┘ └─── │  │ └──┘ •",
}

local text_glitch_art = {
  {
    "│  │ ───┐ │    │    ┌──┐    ┌─── ┌──╮  ─╮ ───┐ │  │ ┌──┐",
    "│  │    │ │    │    │ ╱│    │    │  │   │    │ │╲ │ │  │",
    "├──┤  ──┤ │    │    │╱ │    ├──  ├──┘   │  ──┤ │ ╲│ │  │",
    "│  │    │ │    │    │  │    │    │ ╲    │    │ │  │ │  │",
    "│  │ ───┘ └─── └─── └──┘ ,  │    │  ╲ ──┴ ───┘ │  │ └──┘ •",
  },
  {
    "│  │  │ │ │    │    ┌──┐    ┌─── ┌──╮  ─╮ │  │ │  │ ┌──┐",
    "│  │ ─┼─┤ │    │    │ ╱│    │    │  │   │ │  │ │╲ │ │  │",
    "├──┤  │ │ │    │    │╱ │    ├──  ├──┘   │ └──┤ │ ╲│ │  │",
    "│  │ ─┼─┤ │    │    │  │    │    │ ╲    │    │ │  │ │  │",
    "│  │  │ │ └─── └─── └──┘ ,  │    │  ╲ ──┴    │ │  │ └──┘ •",
  },
  {
    "│  │ ╭╮ ╱ │    │    ┌──┐    ┌─── ┌──╮  ─╮ ┌──┐ │  │ ┌──┐",
    "│  │ ╰╯╱  │    │    │ ╱│    │    │  │   │    │ │╲ │ │  │",
    "├──┤  ╱   │    │    │╱ │    ├──  ├──┘   │  ──┘ │ ╲│ │  │",
    "│  │ ╱ ╭╮ │    │    │  │    │    │ ╲    │      │  │ │  │",
    "│  │   ╰╯ └─── └─── └──┘ ,  │    │  ╲ ──┴  •   │  │ └──┘ •",
  },
}

local function parse_art(art)
  local rows = {}
  local width = 0
  for r, line in ipairs(art) do
    local chars = {}
    local n = vim.fn.strchars(line)
    for c = 1, n do
      chars[c] = vim.fn.strcharpart(line, c - 1, 1)
    end
    width = math.max(width, n)
    rows[r] = chars
  end
  return rows, width
end

local text_cells, text_width = parse_art(text_art)
local glitch_cells = {}
for i, art in ipairs(text_glitch_art) do
  glitch_cells[i] = (parse_art(art))
end

local TEXT_X = 1
local CANVAS_W = text_width + 2
local ROWS = 5

local ns = vim.api.nvim_create_namespace("start_page")
local saved_chrome = nil

local function valid_buf(buf)
  return buf ~= nil and vim.api.nvim_buf_is_valid(buf)
end

local function chrome_hide()
  if saved_chrome then
    return
  end
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local bg = normal.bg or 0
  saved_chrome = {
    laststatus = vim.o.laststatus,
    showtabline = vim.o.showtabline,
    guicursor = vim.o.guicursor,
    cursor_hl = vim.api.nvim_get_hl(0, { name = "Cursor" }),
  }
  vim.o.laststatus = 0
  vim.o.showtabline = 0
  vim.o.guicursor = "a:block-Cursor"
  vim.api.nvim_set_hl(0, "Cursor", { fg = bg, bg = bg })
end

local function chrome_restore()
  if not saved_chrome then
    return
  end
  vim.o.laststatus = saved_chrome.laststatus
  vim.o.showtabline = saved_chrome.showtabline
  vim.o.guicursor = saved_chrome.guicursor
  vim.api.nvim_set_hl(0, "Cursor", saved_chrome.cursor_hl)
  saved_chrome = nil
end

local function set_highlights()
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local bg = normal.bg or 0x1e222a
  vim.api.nvim_set_hl(0, "StartPageText", { fg = 0xf0eadf, bg = bg })
  vim.api.nvim_set_hl(0, "StartPageCyanEdge", { fg = 0x4b8c9b, bg = bg })
  vim.api.nvim_set_hl(0, "StartPagePinkEdge", { fg = 0x9b4f65, bg = bg })
  vim.api.nvim_set_hl(0, "StartPageCyan", { fg = 0x35e0ff, bg = bg, bold = true })
  vim.api.nvim_set_hl(0, "StartPagePink", { fg = 0xff3d6e, bg = bg, bold = true })
  vim.api.nvim_set_hl(0, "StartPageGreen", { fg = 0x3aff8f, bg = bg, bold = true })
end

local function render_frame(buf, win, glitch, jolts)
  if not valid_buf(buf) or not vim.api.nvim_win_is_valid(win) then
    return
  end
  if vim.api.nvim_win_get_buf(win) ~= buf then
    return
  end

  local width = vim.api.nvim_win_get_width(win)
  local height = vim.api.nvim_win_get_height(win)
  local pad = math.max(0, math.floor((width - CANVAS_W) / 2))
  local top = math.max(0, math.floor((height - ROWS) / 2))

  vim.bo[buf].modifiable = true
  if vim.api.nvim_buf_line_count(buf) ~= height then
    local empty = {}
    for i = 1, height do
      empty[i] = ""
    end
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, empty)
  end

  local glitch_hl = ({ [1] = "StartPageCyan", [2] = "StartPagePink", [3] = "StartPageGreen" })[glitch]

  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

  for r = 1, math.min(ROWS, height - top) do
    local cells = {}
    for x = 0, CANVAS_W - 1 do
      cells[x] = { ch = " ", hl = nil }
    end

    local shift = glitch ~= 0 and (jolts[r] or 0) or 0
    local art_cells = glitch ~= 0 and glitch_cells[glitch] or text_cells
    local trow = art_cells[r] or {}
    if glitch ~= 0 then
      for c = 1, text_width do
        local ch = trow[c] or " "
        if ch ~= " " then
          local x = TEXT_X + shift + (c - 1)
          if x >= 0 and x < CANVAS_W then
            cells[x] = { ch = ch, hl = glitch_hl }
          end
        end
      end
    else
      local c = 1
      while c <= text_width do
        if (trow[c] or " ") == " " then
          c = c + 1
        else
          local start_c = c
          while c <= text_width and (trow[c] or " ") ~= " " do
            c = c + 1
          end
          local end_c = c - 1
          for k = start_c, end_c do
            local ch = trow[k] or " "
            local hl = "StartPageText"
            if end_c > start_c then
              if k == start_c then
                hl = "StartPageCyanEdge"
              elseif k == end_c then
                hl = "StartPagePinkEdge"
              end
            end
            local x = TEXT_X + (k - 1)
            cells[x] = { ch = ch, hl = hl }
          end
        end
      end
    end

    local parts = { string.rep(" ", pad) }
    local runs = {}
    local byte_col = pad
    local cur_hl, run_start = nil, nil
    for x = 0, CANVAS_W - 1 do
      local cell = cells[x]
      local ch = cell.ch or " "
      local hl = cell.hl
      if ch ~= " " and hl then
        if cur_hl ~= hl then
          if cur_hl then
            table.insert(runs, { run_start, byte_col, cur_hl })
          end
          cur_hl = hl
          run_start = byte_col
        end
      elseif cur_hl then
        table.insert(runs, { run_start, byte_col, cur_hl })
        cur_hl = nil
      end
      parts[#parts + 1] = ch
      byte_col = byte_col + #ch
    end
    if cur_hl then
      table.insert(runs, { run_start, byte_col, cur_hl })
    end

    local row_idx = top + r - 1
    vim.api.nvim_buf_set_lines(buf, row_idx, row_idx + 1, false, { table.concat(parts) })
    for _, run in ipairs(runs) do
      vim.api.nvim_buf_set_extmark(buf, ns, row_idx, run[1], {
        end_col = run[2],
        hl_group = run[3],
      })
    end
  end

  vim.bo[buf].modified = false
  vim.bo[buf].modifiable = true
end

local function open()
  local current = vim.api.nvim_get_current_buf()
  if vim.api.nvim_buf_get_name(current) ~= "" or vim.bo[current].modified or vim.bo[current].buftype ~= "" then
    return
  end

  set_highlights()

  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(win, buf)

  if valid_buf(current) and current ~= buf then
    pcall(vim.api.nvim_buf_delete, current, { force = true })
  end

  vim.bo[buf].buflisted = false
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].modifiable = true
  vim.bo[buf].readonly = false

  local wo = vim.wo[win]
  wo.number = false
  wo.relativenumber = false
  wo.signcolumn = "no"
  wo.foldcolumn = "0"
  wo.list = false
  wo.wrap = false
  wo.spell = false
  wo.cursorline = false
  wo.winbar = ""
  wo.colorcolumn = ""

  local start_ns = vim.uv.hrtime()
  local last_key = nil

  local function draw()
    if not valid_buf(buf) then
      return
    end
    local target_win = nil
    if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf then
      target_win = win
    else
      for _, w in ipairs(vim.api.nvim_list_wins()) do
        if vim.api.nvim_win_get_buf(w) == buf then
          target_win = w
          break
        end
      end
    end
    if not target_win then
      return
    end

    local now = (vim.uv.hrtime() - start_ns) / 1e6
    local phase = now % 7000
    local pct = phase / 7000 * 100

    local glitch = 0
    local window_start = 0
    if pct >= 13 and pct < 17 then
      glitch = 1
      window_start = 13 * 70
    elseif pct >= 46 and pct < 50 then
      glitch = 2
      window_start = 46 * 70
    elseif pct >= 78 and pct < 82 then
      glitch = 3
      window_start = 78 * 70
    end

    local jolts = { 0, 0, 0, 0, 0 }
    if glitch ~= 0 then
      local seqs = {
        [1] = { -1, 1, -1, 0 },
        [2] = { 1, -1, 0 },
        [3] = { -1, 1, 0 },
      }
      local seq = seqs[glitch]
      local step = math.floor((phase - window_start) / 100) % #seq + 1
      local j = seq[step]
      jolts = { j, -j, j, -j, j }
    end

    local key = table.concat({ glitch, jolts[1], jolts[2], jolts[3], jolts[4], jolts[5] }, ":")
    if key == last_key then
      return
    end
    last_key = key

    render_frame(buf, target_win, glitch, jolts)
  end

  draw()

  local timer = vim.uv.new_timer()
  timer:start(100, 100, function()
    vim.schedule(function()
      if not valid_buf(buf) then
        pcall(function()
          timer:stop()
          timer:close()
        end)
        chrome_restore()
        return
      end
      draw()
    end)
  end)

  chrome_hide()

  local group = vim.api.nvim_create_augroup("StartPage", { clear = true })

  vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "BufEnter", "TabEnter" }, {
    group = group,
    callback = function()
      if vim.api.nvim_get_current_buf() == buf then
        chrome_hide()
      end
    end,
  })

  vim.api.nvim_create_autocmd({ "BufWinLeave", "WinLeave", "BufLeave", "TabLeave" }, {
    group = group,
    callback = function()
      if vim.api.nvim_get_current_buf() == buf then
        chrome_restore()
      end
    end,
  })

  vim.api.nvim_create_autocmd({ "BufWipeout", "VimLeavePre" }, {
    group = group,
    callback = function()
      pcall(function()
        timer:stop()
        timer:close()
      end)
      chrome_restore()
    end,
  })

  vim.api.nvim_create_autocmd({ "WinResized", "VimResized" }, {
    group = group,
    callback = function()
      if valid_buf(buf) then
        last_key = nil
        draw()
      end
    end,
  })
end

local function try_open()
  if vim.fn.argc() > 0 then
    return
  end
  open()
end

function M.setup()
  if vim.v.vim_did_enter == 1 then
    try_open()
  else
    vim.api.nvim_create_autocmd("VimEnter", {
      once = true,
      callback = try_open,
    })
  end
end

return M
