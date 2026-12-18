-- Pink Partner
--
-- Your partner is Clefairy.  Since engine 0.4.18, Yellow asks the
-- partner.species hook which species is the partner (the follower,
-- happiness and mood, the PC refusals, surfing, the recorded cries, the
-- evolution-stone refusal, the Oak's Lab gift and the Pallet Town grass
-- battle), so this answers CLEFAIRY and every species keeps its own id: a
-- Pikachu from Pink or from another mod is a real Pikachu.  The engine
-- still checks the original trainer, so only the Clefairy Oak gives you is
-- the partner.
--
-- Saves from pink_partner 0.3.4 and earlier stored the partner under the
-- PIKACHU id; migrate.lua renames them once as they load.
--
-- Nothing here is copied out of the ROM.

-- Pink only runs inside the Pokémon Pink cart.  With the cart installed,
-- choosing plain Yellow (or another cart) leaves the game as it is.  A loose
-- install with no Pink cart still plays Pink.
local function inPink()
  local ok, SaveData = pcall(require, "src.core.SaveData")
  if not ok then return true end
  local cart = SaveData.getCart()
  if cart then return cart == "pokepink" end
  local okStore, CartStore = pcall(require, "src.carts.CartStore")
  if not okStore then return true end
  local okGet, pink = pcall(CartStore.get, "pokepink")
  return not (okGet and pink)
end

return function(mod)
  if not inPink() then return end
  local function own(name)
    return assert(load(assert(mod:read(name), name .. " is missing"), "@" .. name))()
  end

  -- the answer replaces Yellow's PIKACHU outright, so next isn't asked
  -- (engine docs/modding.md, "Yellow's partner species")
  mod.hooks:wrap("partner.species", function(next, ctx)
    return "CLEFAIRY"
  end)

  -- saves written before the hook: rename the swapped ids before the
  -- engine checks or uses the save
  local migrate = own("migrate.lua")
  mod.events:on("save.loading", function(ev)
    local raw = ev and ev.raw
    if type(raw) ~= "table" or not migrate.needed(raw) then return end
    local n = migrate.run(raw)
    mod.log:info("save from pink_partner %s: renamed %d Pokémon and %d Pokédex marks to their own species",
      tostring(migrate.writtenWith(raw)), n.mons, n.dex)
  end)

  -- Yellow voices the partner with its recorded Pikachu clips.  pink_voice
  -- turns this back on with Pink's Clefairy clips; without it, Clefairy
  -- keeps her normal cry rather than Pikachu's voice.
  mod.content.audio:override("pikaCries", false)

  -- Oak's speech shows off your partner, as Pink does.  The speech reads
  -- field.oakSpeech when it opens; the field registry has no key for it,
  -- so it's set on the loaded data.
  mod.events:on("game.ready", function(ev)
    local field = ev and ev.game and ev.game.data and ev.game.data.field
    if type(field) == "table" and type(field.oakSpeech) == "table" then
      field.oakSpeech.demoSpecies = "CLEFAIRY"
    end
  end)

  -- overworld follower: Clefairy walking frames by Anima_nel (purchased for
  -- this project; not covered by the repo's MIT license).  Six 16x16 frames
  -- in the engine's walker order: stand down, stand up, stand left, walk
  -- down, walk up, walk left (right is drawn mirrored).  trueColor keeps the
  -- sheet's own colours in full-colour mode: pink, recoloured from the
  -- artist's tan by changing only green and blue.  In the Game Boy palette
  -- modes the engine shades sprites by the red channel (>83% is transparent),
  -- so each colour's red value was lowered just enough to land on the right
  -- shade, and the recolour leaves red alone.
  -- Pink's maps swap the two overworld sheets: SPRITE_CLEFAIRY (the Fan Club
  -- pet, and the Pikachu Pink puts in Celadon and the beach house) shows
  -- Pikachu, and SPRITE_PIKACHU, the follower's sheet, shows Clefairy.
  -- That art is the game's own, so point at the player's imported Pikachu
  -- sheet (read before the follower override below replaces the record).
  -- Yellow's SPRITE_CLEFAIRY has three standing frames; the Pikachu sheet's
  -- first three are the same three facings.
  local vanillaPikachu = mod.content.sprites:get("SPRITE_PIKACHU")
  if vanillaPikachu and vanillaPikachu.image then
    mod.content.sprites:override("SPRITE_CLEFAIRY", {
      id = "SPRITE_CLEFAIRY",
      image = vanillaPikachu.image,
      frames = 3,
      walker = false,
      -- ADVANCED colours want the ROM sprite-table slot, not a sprite id
      paletteSource = vanillaPikachu.source or "ROM:SpriteSheetPointerTable[60]",
    })
  end

  mod.content.sprites:override("SPRITE_PIKACHU", {
    id = "SPRITE_PIKACHU",
    image = mod.assets:path("assets/clefairy_follower.png"),
    frames = 6,
    walker = true,
    trueColor = true,
  })

  -- Tester option, off by default: turn it on in the mod manager to get one
  -- Moon Stone per save (the first time you enter a map), for checking that
  -- the partner refuses to evolve.
  mod.options:define({
    { key = "test_moon_stone", type = "toggle",
      label = "TEST: GIVE MOON STONE", default = false },
  })

  mod.events:on("map.entered", function()
    if not mod.options:get("test_moon_stone") then return end
    if not mod.world then return end
    if mod.save:get("got_test_moon_stone", false) then return end
    mod.save:set("got_test_moon_stone", true)
    mod.world:queueScript({
      { "give_item", "MOON_STONE", 1 },
    })
  end)
end
