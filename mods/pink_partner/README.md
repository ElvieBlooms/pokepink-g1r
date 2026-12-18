# Pink Partner

The Pokémon Pink port for Gen1Recomp (Yellow only): your partner is Clefairy.

Since gen1recomp 0.4.18 Yellow asks which species is the partner, through
the `partner.species` hook, and this mod answers `CLEFAIRY`. The engine's
partner behaviour all follows it: the follower, happiness and mood, the PC
refusals, surfing, the recorded cries and PIKACHU VOL, refusing the Moon
Stone, Oak's Lab gift and the Pallet Town grass battle. Every species keeps
its own id, so a Pikachu from Pink or from another mod is a real Pikachu,
and a Clefairy that someone else gives you is an ordinary Clefairy: only the
one Oak gives you, with you as its original trainer, is your partner.

Oak's speech shows off Clefairy too. Yellow's recorded Pikachu clips are
switched off here; `pink_voice` brings Pink's Clefairy clips in their place.

Everything else is read from your own imported game at load time; the mod
ships no ROM data or ROM art. It needs gen1recomp 0.4.18 or newer.

## Saves from 0.3.4 and earlier

Up to 0.3.4, Pink stored your partner under the `PIKACHU` id and a real
Pikachu under `CLEFAIRY` (and Clefable and Raichu the same way), because the
engine only knew Pikachu as the partner. A save last written with one of
those versions is moved over once, as it loads: the party, the boxes, the
Day-Care, the lost-and-found box, the Hall of Fame and the Pokédex get each
Pokémon's own id. Nicknames, stats and moves are untouched, since they were
already Clefairy's or Pikachu's. Other mods' own data is left as they wrote
it.

## Credits

- Clefairy overworld walking sprite (`assets/clefairy_follower.png`) by
  **Anima_nel**, purchased for use in this project, recoloured pink by
  ElvieBlooms (green and blue only, so the Game Boy shades are unchanged).
  It is not covered by the MIT license and may not be reused outside this mod
  without the artist's permission.
