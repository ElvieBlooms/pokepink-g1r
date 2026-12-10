-- Pink's lines that call the player or the rival a boy, worded for the
-- looks chosen in Emerald Lens.  Emerald Lens rewords the game's own lines
-- (its TEXT option), but finds each by its exact words, so it leaves these
-- alone: Pink wrote or rewrote them.  Each entry is the label, whose look
-- it follows, and the girl and enby wording of the whole line.  Only the
-- gendered words differ from Pink's (Pokemon Pink by jcferggy).
-- ------------------

return {
  -- the S.S. Anne captain, after the Champion
  _SSAnneCaptainsRoomCaptainReturn = {
    who = "player",
    girl = "CAPTAIN: Woah!\nLook at Miss\vfamous over here.\fI've been doing\ngood. Staying\vhealthy at least.{DONE}",
    enby = "CAPTAIN: Woah!\nLook who's\vfamous over here.\fI've been doing\ngood. Staying\vhealthy at least.{DONE}",
  },

  -- the sailor at Vermilion's dock, after the Champion
  _PinkVermilionReturningChapText = {
    who = "player",
    girl = "Excuse me, are\nyou the POKéMON\nleague champion?\fNo ticket needed.\nPlease miss,\ncome on abord!",
    enby = "Excuse me, are\nyou the POKéMON\nleague champion?\fNo ticket needed.\nPlease,\ncome on abord!",
  },

  -- the Busybody in the Safari Zone, on the rival
  _SafariZoneWestChiefWaitedHereText = {
    who = "rival",
    girl = "Hah hah.\nI'm, out, of,\vbreath. Just.\vone second...\fAHHGH! I have\nstitch in my side\vfrom running for\vso long.\fI ran into your\nrival gal\vthe other day.\fI noticed that\nshe copied me with\vowning a HAUNTER.\fWell too bad, I\nwas able to trade\vback-and-forth\vwith someone.\fLet's see if you\ncan take on my\vGENGAR right here\vand now!{DONE}",
    enby = "Hah hah.\nI'm, out, of,\vbreath. Just.\vone second...\fAHHGH! I have\nstitch in my side\vfrom running for\vso long.\fI ran into your\nrival\vthe other day.\fI noticed that\nthey copied me\vwith owning a\vHAUNTER.\fWell too bad, I\nwas able to trade\vback-and-forth\vwith someone.\fLet's see if you\ncan take on my\vGENGAR right here\vand now!{DONE}",
  },
}
