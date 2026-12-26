-- The stock bows, crossbows and slings, tagged 'ranged'. Stock has no ranged combat: these
-- fight as the melee items they are, and the tag only tells a class's can_use what they are.
-- (Javelins, throwing weapons and chakrams are tagged 'thrown' by armsman_weapons.)

local M = {}

M.RANGED = {
  208,  -- shortbow
  591,  -- longbow
  592,  -- composite bow
  610,  -- silvery longbow
  623,  -- crossbow
  624,  -- heavy crossbow
  625,  -- sling
  626,  -- staff-sling
  632,  -- double crossbow
  1201, -- sapling longbow
  1229, -- runed longbow
  1476, -- blackwood longbow
  1486, -- elven longbow
  1644, -- greatbow
  1907, -- bow of silver
  1913, -- dynamite longbow
}
for _, n in ipairs(M.RANGED) do
  sm.define.item{ change = n, tags = { 'ranged' } }
end

return M
