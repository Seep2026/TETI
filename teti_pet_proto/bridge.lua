local Config = require("config")
local State = require("state")

local Bridge = {}

local function read_json(path)
  if not usagi or not usagi.read_json then
    return nil, "usagi.read_json unavailable"
  end

  local ok, data = pcall(usagi.read_json, path)
  if ok then
    return data, nil
  end
  return nil, tostring(data)
end

function Bridge.init(root)
  root.bridge.poll_timer = 0
  Bridge.poll(root)
end

function Bridge.poll(root)
  local status, status_err = read_json(Config.bridge.status_path)
  if status then
    State.apply_status(root, status)
    root.bridge.last_status_ok = true
    root.bridge.status_error = nil
  else
    root.bridge.last_status_ok = false
    root.bridge.status_error = status_err
  end

  local history, history_err = read_json(Config.bridge.history_path)
  if history then
    State.apply_history(root, history)
    root.bridge.last_history_ok = true
    root.bridge.history_error = nil
  else
    root.bridge.last_history_ok = false
    root.bridge.history_error = history_err
  end

  root.bridge.last_poll = root.elapsed
end

function Bridge.update(root, dt)
  root.bridge.poll_timer = root.bridge.poll_timer - dt
  if root.bridge.poll_timer > 0 then
    return
  end

  Bridge.poll(root)
  root.bridge.poll_timer = Config.bridge.poll_interval
end

return Bridge
