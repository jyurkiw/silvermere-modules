-- The world the reference's examples run in: a yard, where Ann stands, a den north of it,
-- each holding two monsters at most, and a harmless rat with 12 hit points to put there.
local MAP = sm.id.map('practice')

sm.define.room{ id = 'yard', map = MAP, name = 'The Practice Yard',
  desc = 'A fenced yard of trampled earth. A gate opens to the north.',
  exits = { north = 'den' }, light = 500, maxlevel = 0, maxmonsters = 2 }
sm.define.room{ id = 'den', map = MAP, name = 'The Den',
  desc = 'A low den, its floor thick with straw.',
  exits = { south = 'yard' }, light = 500, maxlevel = 0, maxmonsters = 2 }

sm.define.monster{ id = 'rat', name = 'giant rat', level = 1, exp = 9, maxhp = 12 }
sm.define.monster{ id = 'wolf', name = 'grey wolf', level = 1, exp = 20, maxhp = 30 }
