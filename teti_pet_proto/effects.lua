local Config = require("config")

local Effects = {}

local function rand_range(min_value, max_value)
  return min_value + math.random() * (max_value - min_value)
end

local function draw_star(x, y, r, color)
  gfx.line(x - r, y, x + r, y, color)
  gfx.line(x, y - r, x, y + r, color)
  gfx.line(x - r * 0.7, y - r * 0.7, x + r * 0.7, y + r * 0.7, color)
  gfx.line(x - r * 0.7, y + r * 0.7, x + r * 0.7, y - r * 0.7, color)
end

function Effects.init(root)
  root.effects.confetti = {}
end

function Effects.spawn_confetti(root, x, y)
  local conf = Config.effects.confetti
  local colors = {
    Config.color.yellow,
    Config.color.green,
    Config.color.pink,
    Config.color.orange,
    Config.color.blue,
    Config.color.white,
  }

  for _ = 1, conf.count do
    root.effects.confetti[#root.effects.confetti + 1] = {
      x = x + rand_range(-12, 12),
      y = y + rand_range(-8, 4),
      vx = rand_range(conf.min_vx, conf.max_vx),
      vy = rand_range(conf.min_vy, conf.max_vy),
      spin = rand_range(-8, 8),
      age = 0,
      ttl = conf.ttl + rand_range(-0.3, 0.35),
      color = colors[math.random(1, #colors)],
    }
  end
end

local function handle_events(root)
  for _, event in ipairs(root.events) do
    if event.name == "state_changed" and event.to == "rate_limited" then
      if effect and effect.hitstop then
        effect.hitstop(0.08)
      end
      if effect and effect.screen_shake then
        effect.screen_shake(0.28, 3)
      end
      if effect and effect.flash then
        effect.flash(0.06, Config.color.red)
      end
    elseif event.name == "rate_limit_recovered" then
      Effects.spawn_confetti(root, Config.scene.pet.x, Config.scene.pet.y - 30)
      if sfx and sfx.play then
        pcall(sfx.play, "recover")
      end
      if effect and effect.flash then
        effect.flash(0.12, Config.color.white)
      end
      if effect and effect.screen_shake then
        effect.screen_shake(0.18, 2)
      end
    end
  end
end

function Effects.update(root, dt)
  handle_events(root)

  local conf = Config.effects.confetti
  local particles = root.effects.confetti
  for i = #particles, 1, -1 do
    local p = particles[i]
    p.age = p.age + dt
    p.vy = p.vy + conf.gravity * dt
    p.x = p.x + p.vx * dt
    p.y = p.y + p.vy * dt
    if p.age > p.ttl or p.y > Config.screen.h then
      table.remove(particles, i)
    end
  end
end

function Effects.draw_crash_stars(root)
  if root.main ~= "rate_limited" then
    return
  end

  local c = Config.color
  local count = Config.effects.rate_limit.crash_star_count
  local radius = Config.effects.rate_limit.crash_star_radius
  local cx = Config.scene.pet.x
  local cy = Config.scene.pet.y - 31

  for i = 1, count do
    local angle = root.elapsed * 2.4 + i * 6.28 / count
    local wobble = math.sin(root.elapsed * 5 + i) * 3
    local x = cx + math.cos(angle) * (radius + wobble)
    local y = cy + math.sin(angle) * (radius * 0.45 + wobble)
    draw_star(x, y, 3 + (i % 2), i % 2 == 0 and c.yellow or c.white)
  end
end

function Effects.draw(root, _dt)
  for _, p in ipairs(root.effects.confetti) do
    local x = math.floor(p.x)
    local y = math.floor(p.y)
    gfx.rect_fill(x, y, 2, 2, p.color)
  end

  Effects.draw_crash_stars(root)
end

return Effects
