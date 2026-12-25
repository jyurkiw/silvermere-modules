-- Every buff can be cast again before it runs out.
--
-- The stock game renews most lasting spells when they're cast again: valour, bless, the
-- armour spells. The ones that raise a stat or maximum hit points (song of might), or give a
-- spell, fail instead while they're still on, and take their mana. With this pack they're
-- renewed like the rest: the time starts over, and the stat stays what one cast gives.
sm.on('cast', function(_, _, _, c)
  c.renew = true
end)
