local Config = require("config")

local Sky = {}

local function rand_range(min_value, max_value)
  return min_value + math.random() * (max_value - min_value)
end

local function draw_cloud(x, y, color)
  gfx.circ_fill(x, y + 2, 5, color)
  gfx.circ_fill(x + 7, y, 7, color)
  gfx.circ_fill(x + 15, y + 2, 5, color)
  gfx.rect_fill(x - 1, y + 3, 18, 5, color)
end

function Sky.init(root)
  root.sky = {
    clouds = {
      { x = 22, y = 35, speed = 0.8 },
      { x = 150, y = 22, speed = 1.2 },
      { x = 260, y = 44, speed = 0.65 },
    },
    stars = {},
  }

  for i = 1, 22 do
    root.sky.stars[i] = {
      x = math.random(6, Config.screen.w - 8),
      y = math.random(6, 76),
      twinkle = rand_range(0.0, 1.0),
    }
  end
end

function Sky.update(root, dt)
  for _, cloud in ipairs(root.sky.clouds) do
    cloud.x = cloud.x + Config.sky.cloud_speed * cloud.speed * dt
    if cloud.x > Config.screen.w + 24 then
      cloud.x = -28
      cloud.y = math.random(20, 48)
    end
  end
end

local function draw_celestial(root, phase)
  local c = Config.color
  if phase.celestial == "moon" then
    gfx.circ_fill(270, 26, 9, c.light_gray)
    gfx.circ_fill(274, 23, 8, phase.top)
    return
  end

  local sun_y = 30
  if phase.celestial == "sunrise" then
    sun_y = 68
  elseif phase.celestial == "sunset" then
    sun_y = 72
  end

  gfx.circ_fill(270, sun_y, 10, c.yellow)
  gfx.circ(270, sun_y, 13 + math.sin(root.elapsed * 1.2) * 1, phase.light)
end

local function draw_stars(root, phase)
  local count = phase.star_count or 0
  local c = Config.color
  for i = 1, count do
    local star = root.sky.stars[i]
    local bright = math.sin(root.elapsed * 2 + star.twinkle * 6) > -0.2
    gfx.px(star.x, star.y, bright and c.white or c.light_gray)
  end
end

function Sky.draw(root, _dt)
  local c = Config.color
  local phase = Config.sky.phases[root.time.phase] or Config.sky.phases.day
  local glow = Config.sky.desk_glow

  gfx.clear(phase.top)
  gfx.rect_fill(0, 44, Config.screen.w, 44, phase.mid)
  gfx.rect_fill(0, 88, Config.screen.w, Config.scene.desk_y - 88, phase.horizon)

  draw_stars(root, phase)
  draw_celestial(root, phase)

  if root.time.phase ~= "night" then
    for _, cloud in ipairs(root.sky.clouds) do
      draw_cloud(cloud.x, cloud.y, c.white)
    end
  else
    draw_cloud(root.sky.clouds[1].x, root.sky.clouds[1].y, c.dark_blue)
  end

  if root.time.phase == "night" or root.main == "sleeping" then
    gfx.rect_fill(glow.x - 12, glow.y + 8, glow.w + 24, glow.h - 6, glow.warm)
    gfx.rect_fill(glow.x, glow.y, glow.w, glow.h, glow.hot)
    gfx.rect_fill(glow.x + 10, glow.y + 5, glow.w - 20, glow.h - 5, phase.horizon)
  end

  gfx.rect_fill(0, Config.scene.desk_y, Config.screen.w, Config.screen.h - Config.scene.desk_y, c.brown)
  gfx.rect_fill(0, Config.scene.desk_y, Config.screen.w, 3, c.orange)
  gfx.rect_fill(0, Config.scene.floor_y, Config.screen.w, 24, c.dark_purple)

  for x = 0, Config.screen.w, 24 do
    gfx.line(x, Config.scene.floor_y, x + 16, Config.screen.h, c.dark_blue)
  end
end

return Sky
