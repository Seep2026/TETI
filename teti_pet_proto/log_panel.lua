local Config = require("config")

local LogPanel = {}

local function point_in_rect(px, py, rect)
  return px >= rect.x and px <= rect.x + rect.w and py >= rect.y and py <= rect.y + rect.h
end

local function short_text(text, max_len)
  if #text <= max_len then
    return text
  end
  return string.sub(text, 1, max_len - 1) .. "."
end

function LogPanel.init(root)
  root.ui.log_open = false
  root.ui.monitor_hover = false
end

function LogPanel.update(root, _dt)
  if not input or not input.mouse then
    return
  end

  local mx, my = input.mouse()
  if mx == nil or my == nil then
    return
  end

  local monitor = Config.scene.monitor
  root.ui.monitor_hover = point_in_rect(mx, my, monitor)

  local left_button = input.MOUSE_LEFT or 1
  if input.mouse_pressed and input.mouse_pressed(left_button) then
    if root.ui.monitor_hover then
      root.ui.log_open = not root.ui.log_open
    elseif root.ui.log_open then
      local panel = Config.log_panel
      if not point_in_rect(mx, my, panel) then
        root.ui.log_open = false
      end
    end
  end
end

function LogPanel.draw_monitor(root, _dt)
  local c = Config.color
  local m = Config.scene.monitor
  local screen_color = c.dark_blue

  if root.main == "working" then
    screen_color = math.sin(root.elapsed * 8) > 0 and c.dark_green or c.dark_blue
  elseif root.main == "rate_limited" then
    screen_color = c.red
  elseif root.main == "sleeping" then
    screen_color = c.black
  end

  gfx.rect_fill(m.x + 3, m.y + 4, m.w, m.h, c.dark_gray)
  gfx.rect_fill(m.x, m.y, m.w, m.h, c.dark_purple)
  gfx.rect_fill(m.x + 4, m.y + 4, m.w - 8, m.h - 8, screen_color)

  for i = 1, 3 do
    local y = m.y + 8 + i * 6
    local line_w = 10 + i * 6
    gfx.line(m.x + 9, y, m.x + 9 + line_w, y, c.light_gray)
  end

  if root.ui.monitor_hover then
    gfx.rect(m.x - 2, m.y - 2, m.w + 4, m.h + 4, c.yellow)
  end

  gfx.rect_fill(m.x + 19, m.y + m.h, 10, 9, c.dark_purple)
  gfx.rect_fill(m.x + 9, m.y + m.h + 9, 30, 5, c.dark_purple)
end

function LogPanel.draw_panel(root, _dt)
  if not root.ui.log_open then
    return
  end

  local c = Config.color
  local panel = Config.log_panel
  gfx.rect_fill(panel.x + 3, panel.y + 3, panel.w, panel.h, panel.shadow)
  gfx.rect_fill(panel.x, panel.y, panel.w, panel.h, panel.paper)
  gfx.rect(panel.x, panel.y, panel.w, panel.h, panel.ink)
  gfx.text("activity", panel.x + 8, panel.y + 7, panel.ink)
  gfx.line(panel.x + 8, panel.y + 18, panel.x + panel.w - 8, panel.y + 18, c.orange)

  if #root.logs.entries == 0 then
    gfx.text("no notes yet", panel.x + 8, panel.y + 30, c.dark_gray)
    return
  end

  for i, entry in ipairs(root.logs.entries) do
    local y = panel.y + 24 + (i - 1) * 10
    if y + 8 > panel.y + panel.h - 4 then
      break
    end
    local label = short_text(entry.time .. " " .. entry.text, 18)
    gfx.text(label, panel.x + 8, y, panel.ink)
  end
end

return LogPanel
