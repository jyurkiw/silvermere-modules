-- realm.story: a zone's quests, one after another, with a person who gives and pays them.
--
--   local story = realm.story('red_valley')
--   story:quest{
--     key = 'weir', name = 'The Broken Weir', short = 'Broken weir',
--     description = 'The miller of Redford wants the weir looked at, and ten of what broke it killed.',
--     level = 10, after = { 'miller', 'west_wood:charcoal' }, not_yet = '"Not today," says the miller.',
--     ask = '"Go and look at the weir."',
--     objectives = { { id = 'eels', kind = 'kill', count = 10, monsters = { EEL }, text = 'Mud eels killed' } },
--     places = { { id = 'weir', room = zone:room('weir'), text = 'The weir' } },
--     bring = { { item = TOOTH, count = 3, text = 'an eel\'s tooth' } },
--     done = '"So that\'s what broke it."',
--     pay = { exp = 4000, gold = 60, items = { RING } }, mark = 'weir',
--   }
--   story:giver{ clause = 'red_valley_miller', quests = { 'miller', 'weir' }, idle = '"Mind the eels."' }
--
-- README.md has each field. The quests are the quest tracker's, so QUESTS shows them.

local sm = sm or require('tools.mock_sm.mock_sm')
local tracker = sm.require('packs.quest_tracker.tracker')
local atlas = sm.require('packs.realm.atlas')

local M = {}

-- ---------------------------------------------------------------- marks: what the zones know of a character

local own = tracker.for_pack('realm')
own.define{ key = 'marks', name = 'The realm past Fourways', ui_tracking = { opt_out = true },
    description = 'What the people past Fourways have heard of a character. Never shown.' }

--- Whether the player has a mark ('red_valley:weir').
function M.has(p, mark)
    if own.state(p, 'marks') == nil then return false end
    return (own.data(p, 'marks') or {})[mark] == true
end

--- Gives the player a mark, for good.
function M.mark(p, mark)
    if type(mark) ~= 'string' or not mark:match('^[a-z0-9_]+:[a-z0-9_]+$') then
        error("realm.mark: a mark is 'pack:word', not " .. tostring(mark), 2)
    end
    own.start(p, 'marks')
    local data = own.data(p, 'marks') or {}
    if data[mark] then return end
    data[mark] = true
    own.set_data(p, 'marks', data)
end

-- ---------------------------------------------------------------- quests

local FIELDS = {}
for f in ('key name short description series step level after not_yet ask waiting objectives places deeds bring done pay '
    .. 'mark on_start on_finish again'):gmatch('%S+') do FIELDS[f] = true end

local function tell(p, text)
    if type(text) == 'function' then text = text(p) end
    if text == nil then return end
    if type(text) == 'string' then return p:tell(text) end
    for _, line in ipairs(text) do p:tell(line) end
end

-- the killer, and whoever of their party is in the room
local function party(m, killer)
    if not killer then return {} end
    local out = {}
    for _, p in ipairs(killer:group()) do
        if p.map == m.map and p.room == m.room then out[#out + 1] = p end
    end
    return out
end

local function held(p, item)
    local n = 0
    for _, i in ipairs(p:carries()) do if i == item then n = n + 1 end end
    return n
end

local Story = {}
Story.__index = Story

--- The stories of one zone pack.
function M.for_pack(pack)
    return setmetatable({ pack = pack, quests = tracker.for_pack(pack), by_key = {} }, Story)
end

--- Defines a quest.
function Story:quest(q)
    for f in pairs(q) do
        if not FIELDS[f] then error(('realm.story %s: %s is no field of a quest'):format(tostring(q.key), f), 2) end
    end
    self.quests.define{ key = q.key, name = q.name, short_name = q.short, description = q.description,
        series = q.series, step = q.step, objectives = q.objectives, credit = party }
    self.by_key[q.key] = q
    q.todo = {}
    for _, place in ipairs(q.places or {}) do
        q.todo[#q.todo + 1] = place
        local rooms = place.rooms or { place.room }
        if #rooms == 0 then error(('realm.story %s: a place needs a room'):format(q.key), 2) end
        sm.room.on('after_enter', { map = sm.id.map(self.pack .. ':' .. self.pack), rooms = rooms, who = 'player' }, function(_, p)
            self:deed(p, q.key, place.id)
        end)
    end
    for _, deed in ipairs(q.deeds or {}) do q.todo[#q.todo + 1] = deed end
end

--- 'active', 'complete' or nil.
function Story:state(p, key) return self.quests.state(p, key) end

--- Whether a player on the quest has done the deed or seen the place `id`.
function Story:did(p, key, id)
    return ((self.quests.data(p, key) or {}).did or {})[id] == true
end

--- The player, on the quest, has done the deed `id`. Returns whether it's news.
function Story:deed(p, key, id)
    if self.quests.state(p, key) ~= 'active' then return false end
    local data = self.quests.data(p, key) or {}
    data.did = data.did or {}
    if data.did[id] then return false end
    data.did[id] = true
    self.quests.set_data(p, key, data)
    for _, d in ipairs(self.by_key[key].todo) do
        if d.id == id and d.text then p:tell(d.text .. ': done', 'yellow') end
    end
    return true
end

-- Whether what a quest comes after is behind the player. Another zone's mark counts only with that zone installed, so
-- a zone's own story can always be finished.
local function open_to(self, p, q)
    if q.level and p.level < q.level then return false end
    for _, a in ipairs(q.after or {}) do
        if type(a) == 'function' then
            if not a(p) then return false end
        elseif a:find(':', 1, true) then
            if atlas.installed(a:match('^[^:]+')) and not M.has(p, a) then return false end
        elseif self.quests.state(p, a) ~= 'complete' then
            return false
        end
    end
    return true
end

--- Whether everything the quest asks is done, and what it wants brought is carried.
function Story:ready(p, key)
    local q = self.by_key[key]
    if not self.quests.done(p, key) then return false end
    for _, d in ipairs(q.todo) do if not self:did(p, key, d.id) then return false end end
    for _, b in ipairs(q.bring or {}) do if held(p, b.item) < (b.count or 1) then return false end end
    return true
end

--- Starts the quest for the player, whoever gives it. False when they've been on it.
function Story:start(p, key)
    local q = self.by_key[key]
    if not self.quests.start(p, key) then return false end
    tell(p, q.ask)
    p:tell(('Quest started: %s. Type QUESTS to see it.'):format(q.name), 'yellow')
    if q.on_start then q.on_start(p) end
    return true
end

local function reward(p, pay)
    if pay.gold then
        if p:give{ gold = pay.gold } == 'floor' then
            p:tell(('You\'re given %d gold. You can\'t carry it all, and the rest falls at your feet.')
                :format(pay.gold), 'yellow')
        else
            p:tell(('You\'re given %d gold.'):format(pay.gold), 'yellow')
        end
    end
    for _, item in ipairs(pay.items or {}) do
        if type(item) == 'function' then item = item(p) end
        if item then p:give(item) end
    end
end

-- Pays for a quest that's ready. A character who has to train first is given no experience by the game, so they're sent
-- away with everything they brought, to come back.
local function finish(self, p, q, first)
    local pay = first and (q.pay or {}) or q.again
    tell(p, not first and q.again.done or q.done)
    if pay.exp and not p:add_exp(pay.exp) then
        p:tell('Train first, and then come back for your reward.', 'yellow')
        return
    end
    for _, b in ipairs(q.bring or {}) do
        if b.take ~= false then p:take(b.item, b.count or 1) end
    end
    if first then
        self.quests.finish(p, q.key)
        p:tell(('Quest complete: %s'):format(q.name), 'yellow')
        if q.mark then M.mark(p, self.pack .. ':' .. q.mark) end
    end
    reward(p, pay)
    if first and q.on_finish then q.on_finish(p) end
end

--- The clause of somebody who gives quests and pays for them, in the order of `quests`: the first that isn't finished
--- is the one they talk about. `starts` and `ends` are for a quest somebody else pays for, or gave. A pay-again quest
--- (`again`) is looked at once every quest is finished. Returns the function too: a person in JSON has it as an
--- answer's `run`, and then no `clause` is needed.
function Story:giver(o)
    local list, starts, ends = {}, {}, {}
    for _, key in ipairs(o.quests or {}) do list[#list + 1] = key; starts[key], ends[key] = true, true end
    for _, key in ipairs(o.ends or {}) do list[#list + 1] = key; ends[key] = true end
    for _, key in ipairs(o.starts or {}) do list[#list + 1] = key; starts[key] = true end
    for _, key in ipairs(list) do
        if not self.by_key[key] then error(('realm.story: %s gives %s, which is no quest'):format(o.clause or 'a giver', key), 2) end
    end
    local function run(p)
        local shut
        for _, key in ipairs(list) do
            local q, state = self.by_key[key], self.quests.state(p, key)
            if state == 'active' then
                if ends[key] and self:ready(p, key) then return finish(self, p, q, true) end
                if ends[key] or starts[key] then return tell(p, q.waiting or q.ask) end
            elseif state == nil and starts[key] then
                if open_to(self, p, q) then self:start(p, key); return end
                shut = shut or q.not_yet
            end
        end
        for _, key in ipairs(list) do
            local q = self.by_key[key]
            if q.again and ends[key] and self.quests.state(p, key) == 'complete' then
                local all = #(q.bring or {}) > 0
                for _, b in ipairs(q.bring or {}) do all = all and held(p, b.item) >= (b.count or 1) end
                if all then return finish(self, p, q, false) end
            end
        end
        tell(p, shut or o.idle)
    end
    if o.clause then sm.clause(o.clause, run) end
    return run
end

-- ---------------------------------------------------------------- what people in JSON are asked

local asked = {}     -- { pack, file, name }

--- For a zone's answers.lua: the functions that its people's JSON files `run`, found when somebody asks. The JSON loads
--- before the story does, so it can't name the story's own files. `files` = { main = { 'miller', ... } } is
--- story/main.lua, which returns a table with `miller` in it.
function M.answers(pack, files)
    local out = {}
    for file, names in pairs(files) do
        for _, name in ipairs(names) do
            if out[name] then error(('realm.answers: %s has %s twice'):format(pack, name), 2) end
            asked[#asked + 1] = { pack = pack, file = file, name = name }
            out[name] = function(p) return sm.require(('packs.%s.story.%s'):format(pack, file))[name](p) end
        end
    end
    return out
end

--- The answers that no story has, for tests.
function M.unanswered()
    local out = {}
    for _, a in ipairs(asked) do
        local file = sm.require(('packs.%s.story.%s'):format(a.pack, a.file))
        if type(file) ~= 'table' or type(file[a.name]) ~= 'function' then
            out[#out + 1] = ('%s: story/%s.lua returns no function %s'):format(a.pack, a.file, a.name)
        end
    end
    table.sort(out)
    return out
end

return M
