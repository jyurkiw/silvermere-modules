-- Commands for operators (the sysop or a game operator), nobody else:
--
--   #ROOM (or #R)   the map and room number you stand in
--
-- To anyone else the words are the stock game's, which doesn't know them.

local function operator(p) return p.sysop == true end

sm.command{
  word = '#room', min = 2,
  allow = operator,
  run = function(p)
    p:tell('Map ' .. p.map .. ', Room ' .. p.room)
    return true
  end,
}
