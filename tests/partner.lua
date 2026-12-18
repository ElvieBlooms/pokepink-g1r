-- Pink Partner: Clefairy through the partner.species hook, and old saves
-- moved off the slot swap.  Loads pink_partner against a stub mod object,
-- answers the hook, fires game.ready and save.loading the way Game.lua
-- does, and checks what changed.
--
--   luajit tests/partner.lua
-- ------------------

local here = arg[0]:match("^(.*)/tests/") or "."
local root = here .. "/mods/pink_partner/"

package.loaded["src.core.SaveData"] = { getCart = function() return "pokepink" end }

local hooks, events, overrides = {}, {}, {}
local function registry(name)
  return setmetatable({
    get = function() return nil end,
    override = function(_, id, value) overrides[name .. ":" .. id] = value end,
  }, { __index = function() return function() end end })
end
local mod = {
  content = setmetatable({}, { __index = function(t, k) t[k] = registry(k) return t[k] end }),
  read = function(_, path)
    local f = io.open(root .. path)
    if not f then return nil end
    local s = f:read("*a") f:close() return s
  end,
  hooks = { wrap = function(_, name, fn) hooks[name] = fn end },
  events = { on = function(_, name, fn) events[name] = fn end },
  options = { define = function() end, get = function() end },
  log = { warn = function() end, info = function() end },
  assets = { path = function(_, p) return p end },
  save = { get = function() end, set = function() end },
}
local f = assert(io.open(root .. "main.lua"))
assert(load(f:read("*a"), "@pink_partner/main.lua"))()(mod)
f:close()

local checks, failed = 0, 0
local function check(cond, what)
  checks = checks + 1
  if not cond then failed = failed + 1 print("FAIL " .. what) end
end

-- the partner
check(hooks["partner.species"] and hooks["partner.species"](function() return "PIKACHU" end, {}) == "CLEFAIRY",
  "partner.species answers CLEFAIRY")
check(overrides["audio:pikaCries"] == false, "Yellow's Pikachu clips are off (pink_voice brings Clefairy's)")
check(overrides["sprites:SPRITE_PIKACHU"] and overrides["sprites:SPRITE_PIKACHU"].trueColor,
  "the follower sheet is Clefairy's")

-- Oak's speech shows off Clefairy
local game = { data = { field = { oakSpeech = { demoSpecies = "PIKACHU" } } } }
events["game.ready"]({ game = game })
check(game.data.field.oakSpeech.demoSpecies == "CLEFAIRY", "Oak's demo is Clefairy")

-- saves
local function mon(species, nick) return { species = species, nickname = nick, level = 10 } end
local function oldSave(version)
  return {
    meta = { mods = { { id = "name_tags", version = "1.4.1" }, { id = "pink_partner", version = version } } },
    party = { mon("NIDORAN_M", "MRNIDO"), mon("PIKACHU", "BUN"), mon("CLEFAIRY", "XAVIER") },
    boxes = { { mon("RAICHU", "SPARKY") }, { mon("CLEFABLE", "MOON"), mon("ZUBAT") } },
    daycare = { mon = mon("PIKACHU", "TWO") },
    orphaned = { mons = { mon("CLEFAIRY") } },
    hallOfFame = { { mon("RAICHU"), mon("PIDGEOT") } },
    pokedex = { seen = { PIKACHU = true, CLEFAIRY = true, RAICHU = true }, owned = { PIKACHU = true } },
    modData = { catch_of_the_day = { swarm = { species = "PIKACHU" } } },
  }
end

local s = oldSave("0.3.4")
events["save.loading"]({ raw = s })
check(s.party[2].species == "CLEFAIRY" and s.party[2].nickname == "BUN", "the partner is a CLEFAIRY")
check(s.party[3].species == "PIKACHU" and s.party[3].nickname == "XAVIER", "a caught Pikachu is a PIKACHU")
check(s.party[1].species == "NIDORAN_M", "other species stay")
check(s.boxes[1][1].species == "CLEFABLE" and s.boxes[2][1].species == "RAICHU", "boxes: Clefable and Raichu")
check(s.boxes[2][2].species == "ZUBAT", "boxes: others stay")
check(s.daycare.mon.species == "CLEFAIRY", "Day-Care")
check(s.orphaned.mons[1].species == "PIKACHU", "lost-and-found box")
check(s.hallOfFame[1][1].species == "CLEFABLE" and s.hallOfFame[1][2].species == "PIDGEOT", "Hall of Fame")
check(s.pokedex.seen.CLEFAIRY and s.pokedex.seen.PIKACHU and s.pokedex.seen.CLEFABLE
  and s.pokedex.seen.RAICHU == nil, "Pokédex seen")
check(s.pokedex.owned.CLEFAIRY and s.pokedex.owned.PIKACHU == nil, "Pokédex owned")
check(s.modData.catch_of_the_day.swarm.species == "PIKACHU", "other mods' data is theirs")

local older = oldSave("0.2.0")
events["save.loading"]({ raw = older })
check(older.party[2].species == "CLEFAIRY", "a 0.2.0 save is moved too")

local new = oldSave("0.3.5")
events["save.loading"]({ raw = new })
check(new.party[2].species == "PIKACHU", "a save from 0.3.5 on is left alone")

local plain = oldSave("0.3.4")
plain.meta.mods = { { id = "name_tags", version = "1.4.1" } }
events["save.loading"]({ raw = plain })
check(plain.party[2].species == "PIKACHU", "a save never played with Pink is left alone")

local bare = oldSave("0.3.4")
bare.meta = nil
events["save.loading"]({ raw = bare })
check(bare.party[2].species == "PIKACHU", "a save with no meta is left alone")

print(("%d checks, %d failed"):format(checks, failed))
os.exit(failed == 0 and 0 or 1)
