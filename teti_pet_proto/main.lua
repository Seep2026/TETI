local Config = require("config")
local State = require("state")
local Bridge = require("bridge")
local Sky = require("sky")
local Weather = require("weather")
local Scene = require("scene")
local Pet = require("pet")
local Hud = require("hud")
local Effects = require("effects")
local LogPanel = require("log_panel")
local UiBubbles = require("ui_bubbles")

function _config()
  return {
    name = "teti_pet_proto",
    game_id = "com.teti.usagi.pet_proto",
    game_width = Config.screen.w,
    game_height = Config.screen.h,
    pixel_perfect = true,
    sprite_size = 16,
  }
end

function _init()
  math.randomseed(20260607)

  if input and input.set_mouse_visible then
    input.set_mouse_visible(true)
  end

  World = State.new()
  Sky.init(World)
  Weather.init(World)
  Scene.init(World)
  Effects.init(World)
  Pet.init(World)
  LogPanel.init(World)
  Bridge.init(World)
end

local function ensure_world()
  if World == nil then
    _init()
  end
end

function _update(dt)
  ensure_world()
  Bridge.update(World, dt)
  State.update(World, dt)
  Sky.update(World, dt)
  Weather.update(World, dt)
  Scene.update(World, dt)
  Effects.update(World, dt)
  Pet.update(World, dt)
  LogPanel.update(World, dt)
  State.clear_events(World)
end

function _draw(dt)
  ensure_world()

  if Config.view.pet_only then
    gfx.clear(Config.view.pet_only_bg)
    Pet.draw_only(World, dt)
    return
  end

  Sky.draw(World, dt)
  Weather.draw(World, dt)
  Scene.draw(World, dt)
  Pet.draw(World, dt)
  Effects.draw(World, dt)
  UiBubbles.draw(World, Config.scene.pet.x, Config.scene.pet.y)
  LogPanel.draw_panel(World, dt)
  Hud.draw(World, dt)
end
