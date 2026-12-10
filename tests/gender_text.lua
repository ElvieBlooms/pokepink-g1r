-- Pink's gendered lines follow Emerald Lens's looks.  Loads pink_world_tweaks
-- against a stub mod object and a stub Commands.show_text, then shows each
-- line with Emerald Lens giving girl, boy, enby, TEXT OFF, or not installed.
--
--   luajit tests/gender_text.lua
-- ------------------

local here = arg[0]:match("^(.*)/tests/") or "."
local root = here .. "/mods/pink_world_tweaks/"

package.loaded["src.core.SaveData"] = { getCart = function() return "pokepink" end }
local shown
local Commands = { show_text = function(_, textId) shown = textId end }
package.loaded["src.script.Commands"] = Commands

local registered, genders = {}, nil
local function registry(name)
  return setmetatable({
    get = function() return nil end,
    register = function(_, id, value) if name == "text" then registered[id] = value end end,
  }, { __index = function() return function() end end })
end
local lens = { exports = { textGenders = function() return genders end } }
local installed = true
local mod = {
  content = setmetatable({}, { __index = function(t, k) t[k] = registry(k) return t[k] end }),
  read = function(_, path)
    local f = io.open(root .. path)
    if not f then return nil end
    local s = f:read("*a") f:close() return s
  end,
  find = function(id) return id == "emerald_lens" and installed and lens or nil end,
  hooks = { wrap = function() end },
  events = { on = function() end, once = function() end },
  options = { define = function() end, get = function() end },
  log = { warn = function() end, info = function() end },
  assets = { path = function(_, p) return p end },
}
local f = assert(io.open(root .. "main.lua"))
assert(load(f:read("*a"), "@pink_world_tweaks/main.lua"))()(mod)
f:close()

local checks, failed = 0, 0
local function check(cond, what)
  checks = checks + 1
  if not cond then failed = failed + 1 print("FAIL " .. what) end
end
local function show(label) shown = nil Commands.show_text({}, label) return shown end

local alts = assert(load(mod:read("gender_text.lua")))()
for label, alt in pairs(alts) do
  for _, mode in ipairs({ "girl", "enby" }) do
    check(registered[label .. "_Pink_" .. mode] == alt[mode], label .. " " .. mode .. " is registered")
  end
  local other = alt.who == "player" and "rival" or "player"
  genders = { [alt.who] = "girl", [other] = "boy" }
  check(show(label) == label .. "_Pink_girl", label .. " girl")
  genders = { [alt.who] = "enby", [other] = "girl" }
  check(show(label) == label .. "_Pink_enby", label .. " enby")
  genders = { [alt.who] = "boy", [other] = "girl" }
  check(show(label) == label, label .. " boy keeps Pink's")
  genders = nil
  check(show(label) == label, label .. " TEXT OFF keeps Pink's")
  installed = false
  check(show(label) == label, label .. " without Emerald Lens keeps Pink's")
  installed = true
end
check(show("_OaksLabReceivedText") == "_OaksLabReceivedText", "other lines pass through")
print(("%d checks, %d failed"):format(checks, failed))
os.exit(failed == 0 and 0 or 1)
