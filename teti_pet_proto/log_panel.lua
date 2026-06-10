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
