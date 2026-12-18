-- Pink Partner: moving a save from the slot swap to the partner hook.
--
-- Up to pink_partner 0.3.4 the partner Clefairy was stored under the
-- PIKACHU id and a real Pikachu under CLEFAIRY (Clefable and Raichu the
-- same way), because the engine only knew PIKACHU as the partner.  Since
-- engine 0.4.18 the partner.species hook names the partner, so every
-- species is stored under its own id.  A save last written by 0.3.4 or
-- earlier has its ids renamed once, as it loads: the party, the boxes, the
-- Day-Care, the lost-and-found box, the Hall of Fame and the Pokédex.
--
-- Nothing else is touched: other mods' own data is left as they wrote it,
-- and a mon's stats, moves and nickname are already Clefairy's or
-- Pikachu's, since the swap moved the whole species record.
-- ------------------

local M = {}

M.RENAME = {
  PIKACHU = "CLEFAIRY", CLEFAIRY = "PIKACHU",
  RAICHU = "CLEFABLE", CLEFABLE = "RAICHU",
}

-- the last pink_partner that stored the swapped ids
M.LAST_SWAPPED = "0.3.4"

local function parts(v)
  local out = {}
  for n in tostring(v):gmatch("%d+") do out[#out + 1] = tonumber(n) end
  return out
end

local function atOrBefore(v, limit)
  local a, b = parts(v), parts(limit)
  for i = 1, math.max(#a, #b) do
    local x, y = a[i] or 0, b[i] or 0
    if x ~= y then return x < y end
  end
  return true
end

-- the pink_partner version this save was last written with, if any
function M.writtenWith(save)
  local mods = type(save) == "table" and type(save.meta) == "table" and save.meta.mods
  if type(mods) ~= "table" then return nil end
  for _, entry in ipairs(mods) do
    if type(entry) == "table" and entry.id == "pink_partner" then return entry.version end
  end
  return nil
end

function M.needed(save)
  local v = M.writtenWith(save)
  return v ~= nil and atOrBefore(v, M.LAST_SWAPPED)
end

local function renameMon(mon, count)
  if type(mon) == "table" and M.RENAME[mon.species] then
    mon.species = M.RENAME[mon.species]
    count.mons = count.mons + 1
  end
end

local function renameList(list, count)
  if type(list) ~= "table" then return end
  for _, mon in ipairs(list) do renameMon(mon, count) end
end

local function renameKeys(set, count)
  if type(set) ~= "table" then return end
  local before = {}
  for id in pairs(M.RENAME) do before[id] = set[id] end
  -- each id takes its partner's old mark, cleared where there was none
  for from, to in pairs(M.RENAME) do
    set[to] = before[from]
    if before[from] ~= nil then count.dex = count.dex + 1 end
  end
end

-- renames in place; returns how many mons and Pokédex marks changed
function M.run(save)
  local count = { mons = 0, dex = 0 }
  renameList(save.party, count)
  for _, box in ipairs(type(save.boxes) == "table" and save.boxes or {}) do
    renameList(box, count)
  end
  if type(save.daycare) == "table" then renameMon(save.daycare.mon, count) end
  if type(save.orphaned) == "table" then renameList(save.orphaned.mons, count) end
  for _, team in ipairs(type(save.hallOfFame) == "table" and save.hallOfFame or {}) do
    renameList(team, count)
  end
  if type(save.pokedex) == "table" then
    renameKeys(save.pokedex.seen, count)
    renameKeys(save.pokedex.owned, count)
  end
  return count
end

return M
