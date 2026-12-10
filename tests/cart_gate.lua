-- Every Pink mod runs only inside the Pokémon Pink cart, or loose with no
-- Pink cart installed.  Loads each main.lua with stubbed SaveData and
-- CartStore and counts whether the entry got past its check.
--
--   luajit tests/cart_gate.lua
-- ------------------

local here = arg[0]:match("^(.*)/tests/") or "."
local checks, failed = 0, 0
love = love or { image = {} } -- pink_tilesets steps aside without one
local function check(cond, what)
  checks = checks + 1
  if not cond then failed = failed + 1 print("FAIL " .. what) end
end

local mods = {}
for line in io.popen("ls " .. here .. "/mods"):lines() do mods[#mods + 1] = line end

-- the entry got past the check if it touched anything on the mod object
local function ran(id, cart, installed)
  package.loaded["src.core.SaveData"] = { getCart = function() return cart end }
  package.loaded["src.carts.CartStore"] = {
    get = function(cartId) return installed and cartId == "pokepink" and {} or nil end,
  }
  local touched = false
  local mod = setmetatable({}, { __index = function() touched = true error("stop") end })
  local f = assert(io.open(here .. "/mods/" .. id .. "/main.lua"))
  local entry = assert(load(f:read("*a"), "@" .. id))()
  f:close()
  pcall(entry, mod)
  return touched
end

for _, id in ipairs(mods) do
  check(ran(id, "pokepink", true), id .. " runs in the Pink cart")
  check(not ran(id, nil, true), id .. " stays off in plain Yellow with the cart installed")
  check(not ran(id, "wild_green", true), id .. " stays off in another cart")
  check(ran(id, nil, false), id .. " runs loose with no Pink cart")
end
print(("%d checks, %d failed"):format(checks, failed))
os.exit(failed == 0 and 0 or 1)
