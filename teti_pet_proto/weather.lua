local Config = require("config")

local Weather = {}

local function rand_range(min_value, max_value)
  return min_value + math.random() * (max_value - min_value)
end

local function reset_particle(p, kind, from_top)
  p.x = math.random(0, Config.screen.w)
  p.y = from_top and math.random(-40, 0) or math.random(0, Config.scene.desk_y)
  p.size = math.random(1, 3)
  p.phase = rand_range(0, 6.28)

  if kind == "snow" then
    p.vx = rand_range(-8, 8)
    p.vy = rand_range(12, 28)
  elseif kind == "sun" then
    p.vx = rand_range(-4, 4)
    p.vy = rand_range(4, 10)
  else
    p.vx = rand_range(-8, 3)
    p.vy = rand_range(130, 210)
  end
end

local function ensure_particles(root, kind)
  local target = Config.weather.particle_count[kind] or 0
  local particles = root.weather.particles

  while #particles < target do
    local p = {}
    reset_particle(p, kind, false)
    particles[#particles + 1] = p
  end

  while #particles > target do
    table.remove(particles)
  end
end

function Weather.init(root)
  root.weather.particles = {}
  root.weather.current_kind = nil
  root.weather.lightning_timer = Config.weather.storm.lightning_min
  root.weather.lightning_flash = 0
end

function Weather.update(root, dt)
  local kind = root.weather.kind or "sun"

  if root.weather.current_kind ~= kind then
    root.weather.current_kind = kind
    root.weather.particles = {}
    ensure_particles(root, kind)
  end

  ensure_particles(root, kind)

  local wind = Config.weather.wind[kind] or 0
  local base_speed = Config.weather.speed[kind] or 0

  for _, p in ipairs(root.weather.particles) do
    if kind == "snow" then
      p.x = p.x + (wind + math.sin(root.elapsed * 1.4 + p.phase) * 12 + p.vx) * dt
      p.y = p.y + p.vy * dt
    elseif kind == "sun" then
      p.x = p.x + math.sin(root.elapsed + p.phase) * dt * 3
      p.y = p.y + base_speed * dt
    else
      p.x = p.x + (wind + p.vx) * dt
      p.y = p.y + base_speed * dt
    end

    if p.y > Config.scene.desk_y or p.x < -20 or p.x > Config.screen.w + 20 then
      reset_particle(p, kind, true)
    end
  end

  if kind == "storm" then
    root.weather.lightning_timer = root.weather.lightning_timer - dt
    if root.weather.lightning_timer <= 0 then
      root.weather.lightning_flash = Config.weather.storm.flash_seconds
      root.weather.lightning_timer = rand_range(
        Config.weather.storm.lightning_min,
        Config.weather.storm.lightning_max
      )
      if effect and effect.screen_shake then
        effect.screen_shake(0.08, 1.5)
      end
    end
  end

  if root.weather.lightning_flash > 0 then
    root.weather.lightning_flash = root.weather.lightning_flash - dt
  end
end

local function draw_sun_particle(p)
  local c = Config.color
  gfx.px(p.x, p.y, c.yellow)
  if p.size > 1 then
    gfx.px(p.x + 1, p.y, c.white)
  end
end

function Weather.draw(root, _dt)
  local kind = root.weather.kind or "sun"
  local c = Config.color

  for _, p in ipairs(root.weather.particles) do
    if kind == "rain" then
      gfx.line(p.x, p.y, p.x - 3, p.y + 9, c.blue)
    elseif kind == "storm" then
      gfx.line(p.x, p.y, p.x - 5, p.y + 12, c.indigo)
    elseif kind == "snow" then
      gfx.circ_fill(p.x, p.y, 1, c.white)
      if p.size > 2 then
        gfx.px(p.x + 1, p.y, c.light_gray)
      end
    else
      draw_sun_particle(p)
    end
  end

  if kind == "storm" then
    gfx.rect_fill(0, 0, Config.screen.w, 8, c.dark_purple)
    if root.weather.lightning_flash > 0 then
      gfx.line_ex(247, 0, 232, 24, 2, c.white)
      gfx.line_ex(232, 24, 242, 23, 2, c.white)
      gfx.line_ex(242, 23, 226, 55, 2, c.white)
    end
  elseif kind == "rain" then
    gfx.rect_fill(0, 0, Config.screen.w, 3, c.dark_blue)
  elseif kind == "snow" then
    gfx.rect_fill(0, Config.scene.desk_y - 2, Config.screen.w, 2, c.white)
  end
end

return Weather
