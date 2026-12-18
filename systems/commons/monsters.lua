-- commons.monsters: a basic monster in one call. Its attack lines, arrival and death lines,
-- random names and ASK greeting are written from a few words, and each is defined as the
-- message or text block the monster names.
--
--   local monsters = sm.require('packs.commons.commons').monsters
--
--   monsters.build_monster {
--     pack = 'old_trade_road',
--     id = 'goblin_tribesman', name = 'goblin tribesman', level = 3, ...,
--     attacks = {
--       { name = 'stab', verb = 'stabs', miss_verb = 'lunges at',
--         pct = 80, accuracy = 35, min = 2, max = 9, energy = 350 },
--     },
--     arrive = '%s arrives from %s.',
--     death = 'The goblin tribesman collapses into a heap and expires!',
--     names = { before = { 'small', 'cowardly' }, keep = true },
--     greeting = 'The goblin tribesman grins at you.',
--   }
--   monsters.attack_texts(verb, miss_verb)   -- an attack's three messages
--   monsters.name_list(names)                -- a namelist text block's text
--
-- Everything here runs at load, as sm.define does. README.md beside this file has each
-- function's fields.
--
-- `pack` is the calling pack's name, and required. The server names a record by the pack of
-- the file that calls sm.define, which here is commons, so the builder writes each name in
-- full (`old_trade_road:goblin_tribesman`) to make the records the calling pack's own.

local M = {}

-- The fields build_monster reads itself; every other field goes to sm.define.monster as it is.
local BUILDER_FIELDS = {
  pack = true, attacks = true, arrive = true, death = true, names = true, greeting = true,
  answers = true,
}
-- The fields of an attack the builder reads itself.
local ATTACK_FIELDS = { name = true, verb = true, miss_verb = true }

-- The three messages of an attack, from its verbs: `verb` for a hit, `miss_verb` (`verb`
-- when nil) for a blow the armour turns or a miss. Each is a list of three texts, laid out
-- as the game reads them: hit (to the player, to the room, unused), turned (to the player,
-- to the room, a dodge to the player) and missed (a dodge to the room, a miss to the
-- player, a miss to the room).
function M.attack_texts(verb, miss_verb)
  miss_verb = miss_verb or verb
  return {
    hit = {
      ('%%s %s you for %%d damage!'):format(verb),
      ('%%s %s %%s for %%d damage!'):format(verb),
      '',
    },
    turned = {
      ('%%s %s you, but your armor turns the blow!'):format(miss_verb),
      ('%%s %s %%s%%s, but their armor turns the blow!'):format(miss_verb),
      ('%%s %s you, but you dodge!'):format(miss_verb),
    },
    missed = {
      ('%%s %s %%s%%s, who dodges!'):format(miss_verb),
      ('%%s %s you and misses!'):format(miss_verb),
      ('%%s %s %%s%%s, but they dodge!'):format(miss_verb),
    },
  }
end

-- A namelist text block from { before = {...}, after = {...}, replace = {...}, keep = true }:
-- `B:` lines put a word before the name, `A:` after it, `F:` replace it, and `keep` ends with
-- `N:`, the plain name. The game stops at each line with a 1-in-10 chance, so the last line
-- is the likeliest.
function M.name_list(names)
  local lines = {}
  for _, part in ipairs({ { 'before', 'B' }, { 'after', 'A' }, { 'replace', 'F' } }) do
    for _, word in ipairs(names[part[1]] or {}) do
      lines[#lines + 1] = part[2] .. ':' .. word
    end
  end
  if names.keep then lines[#lines + 1] = 'N:' end
  return table.concat(lines, '\n')
end

-- Defines a monster and the records it names. `opts` holds sm.define.monster's fields, and:
--   pack      the calling pack's name (required): every name below is in its namespace
--   attacks   each with `name` and `verb` (and `miss_verb`) gets its three messages,
--             `<id>_<name>`, `<id>_<name>_turned` and `<id>_<name>_missed`, except any of
--             `hitmsg`, `defmsg` and `missmsg` it gives itself. An attack with no `verb`
--             keeps its own, or the game's lines.
--   arrive    the arrival line, two %s: `<id>_arrives`. With `names` the name comes first,
--             then where it came from; without, the game gives where it came from first
--             ('From %s, %s shuffles in.')
--   death     the death line: `<id>_dies`
--   names     a name list for M.name_list: `<id>_names`
--   greeting  what it says to GREET: `<id>_greeting`, the link of its talk block `<id>_talk`
--   answers   its ASK answers, { { 'KEYWORD', 'answer' }, ... }, matched in that order:
--             `<id>_answer_<n>`, listed in `<id>_talk`. An answer with `clause = 'name'`
--             runs that sm.clause after its text (`<id>_answer_<n>_lua`)
-- Returns the monster's number.
function M.build_monster(opts)
  local pack = opts.pack
  if type(pack) ~= 'string' or pack == '' then
    error("commons.monsters.build_monster: pack is the calling pack's name, so the monster "
      .. 'and its messages are its own', 2)
  end
  if type(opts.id) ~= 'string' then error('commons.monsters.build_monster: id is required', 2) end
  local id = opts.id:find(':', 1, true) and opts.id or (pack .. ':' .. opts.id)
  local def = {}
  for k, v in pairs(opts) do
    if not BUILDER_FIELDS[k] then def[k] = v end
  end
  def.id = id

  if opts.attacks then
    def.attacks = {}
    for i, attack in ipairs(opts.attacks) do
      local a = {}
      for k, v in pairs(attack) do
        if not ATTACK_FIELDS[k] then a[k] = v end
      end
      if attack.verb then
        local name = ('%s_%s'):format(id, attack.name or tostring(i))
        local texts = M.attack_texts(attack.verb, attack.miss_verb)
        -- only the messages the attack doesn't give itself
        for _, m in ipairs({ { 'hitmsg', name, texts.hit },
                             { 'defmsg', name .. '_turned', texts.turned },
                             { 'missmsg', name .. '_missed', texts.missed } }) do
          if a[m[1]] == nil then
            sm.define.message { id = m[2], texts = m[3] }
            a[m[1]] = sm.id.message(m[2])
          end
        end
      end
      def.attacks[i] = a
    end
  end

  if opts.arrive then
    sm.define.message { id = id .. '_arrives', texts = { opts.arrive, '', '' } }
    def.arrivemsg = sm.id.message(id .. '_arrives')
  end
  if opts.death then
    sm.define.message { id = id .. '_dies', texts = { '', '', opts.death } }
    def.deathmsg = sm.id.message(id .. '_dies')
  end
  if opts.names then
    sm.define.text { id = id .. '_names', text = M.name_list(opts.names) }
    def.namelist = sm.id.text(id .. '_names')
  end
  if opts.greeting or opts.answers then
    local lines = {}
    for i, answer in ipairs(opts.answers or {}) do
      local keyword, text = answer[1], answer[2]
      if type(keyword) ~= 'string' or type(text) ~= 'string' then
        error(("commons.monsters.build_monster: answers[%d] is { 'KEYWORD', 'answer' }"):format(i), 2)
      end
      local answer_id = ('%s_answer_%d'):format(id, i)
      local answer_text = { id = answer_id, text = text }
      if answer.clause ~= nil then
        -- the answer's text links to a script block of one line, `lua <clause>`: ASK shows
        -- the text, then runs the block
        if type(answer.clause) ~= 'string' or not answer.clause:match('^[%w_]+$') then
          error(("commons.monsters.build_monster: answers[%d].clause is the name sm.clause gave "
            .. "a function (letters, digits and _)"):format(i), 2)
        end
        sm.define.text { id = answer_id .. '_lua', text = 'lua ' .. answer.clause }
        answer_text.link = sm.id.text(answer_id .. '_lua')
      end
      sm.define.text(answer_text)
      lines[i] = keyword:upper() .. ':' .. sm.id.text(answer_id)
    end
    local talk = { id = id .. '_talk', text = table.concat(lines, '\n') }
    if opts.greeting then
      sm.define.text { id = id .. '_greeting', text = opts.greeting }
      talk.link = sm.id.text(id .. '_greeting')
    end
    sm.define.text(talk)
    def.talktext = sm.id.text(id .. '_talk')
  end

  sm.define.monster(def)
  return sm.id.monster(id)
end

return M
