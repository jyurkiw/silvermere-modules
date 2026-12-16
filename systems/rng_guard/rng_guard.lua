-- RNG_guard: every pack's scripts draw from a random stream of their own.
--
-- Without it, scripts share the server's random stream: a script's math.random, and the
-- rolls the game makes for it (an extra blow, a walk's checks), take numbers the stock game
-- would have used, so a seeded run comes out differently with mods installed. With it, the
-- server's stream sees only the stock game's draws. Installing this pack turns it on;
-- removing it turns it off. Scripts can't tell which stream they have.
local seed = sm.settings().seed
if seed ~= nil and math.type(seed) ~= 'integer' then
  error('rng_guard: the seed setting is a whole number, or left out for one from the OS')
end
-- nil while the definitions are collected; false on a server built without it
if sm.rng_guard{ seed = seed } == false then
  print('rng_guard: this server was built without RNG_guard (the rng_guard feature),'
    .. ' so scripts share the server\'s random stream')
end
