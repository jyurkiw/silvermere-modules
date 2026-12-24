-- The palace (design/sub_zones.md, section 10): the great court, the state rooms along the middle, the galleries and the servants' passages
-- on either side, the gardens to the north and the kitchens to the south.

local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.palace')
sm.require('packs.royal_city.monsters.heights')
local N = c.named

local SAFE = { 'Protected' }

c.zone:area{
    id = 'palace', at = { 63, 65 }, z = 0,
    rows = {
        '              g-g-L-g-g',
        '              |       |',
        '              g   g   L   g-g',
        '              |   |   |     |',
        '              g-L-M-g-g-g-g L',
        '              |             |',
        '              g   g   g     g',
        '              |   |   |     |',
        '              g-g-L-g-g-g-L-g',
        '                  |',
        '                  g',
        '                  |',
        '                A-g-B',
        '                  |',
        '                  g',
        '                  |',
        '    r C r R   E   g   r F R   H',
        '    | | | |   |   |   | | |   |',
        '  n-n-n-N-n-n-n-N-n-n-n-N-n-n-n-N-n',
        '  |       |   |   |   |     | |   |',
        '  n       I   r   n   J     V R   n',
        '  |               |         |     |',
        '  c-c-c   k-k     n       r-r     N',
        '  | | |   | |     |               |',
        '  c-K-c   k-P     n     t-t-t     n',
        '  | | |     |     |     | | |     |',
        'G-c-c-c=D-h-h-S-h-h=O-Q=t-t-t-U   n',
        '  | | |           |     | | |     |',
        '  c-c-c   m-m     n     t-t-t     n',
        '  | | |   | |     |               |',
        '  c-c-c   m-W     n               N',
        '  |       |       |               |',
        '  w   r   Y   r   w   R   r   Z   w',
        '  |   |   |   |   |   |   |   |   |',
        '  w-w-w-x-w-w-w-w-x-w-w-w-x-w-w-w-w',
        '    |     | |   |   |   |   |   |',
        '    r     b R   d   r   e   r   R',
        '          |',
        '        y-y-y',
        '          | |',
        '        y-f-y-y',
        '              |',
        '          y-y-i',
    },
    ways = { ['='] = rb.door{ bonus = 20 } },
    legend = {
        c = { name = 'The Lion Court', spawn = c.FOLK, flags = SAFE, texts = {
            [[A great paved court, with a lion laid out in black and white stones from side to side. You're standing on its paw. Clerks go round it. Nobody walks over the face.]],
            [[Guards drill in the court in four ranks. The front rank's young. The back's painted on boards, so as to look like more from upstairs.]],
            [[Petitioners used to sleep in the court. There's a row of little brass numbers in the ground where they lay. Moss has filled in the one to a hundred.]],
            [[A fountain with a bronze heron in it. It's got a fish in its beak. Somebody's put a small knitted hat on the fish.]],
            } },
        h = { name = 'The State Rooms', spawn = c.FOLK, flags = SAFE, texts = {
            [[Red damask, white marble, and doors the height of a house. Footsteps are swallowed by the carpet. Everybody you see is walking quickly, with an empty folder.]],
            [[A painted ceiling shows the king opening a gate. It's been gone over. He's now opening a sort of large cupboard.]],
            [[Maps of the realm hung all along here, on silk. They've been turned round. You can see the hills through the back of the cloth, the wrong way about.]],
            } },
        t = { name = 'The Throne Hall', spawn = c.FOLK, flags = SAFE, texts = {
            [[White pillars go up into the dimness, and between them hang forty banners, each with a white lion on it. There's a Lion missing from under each. There used to be a man there.]],
            [[The floor's a map in coloured marble, with the city in the middle and six roads going out from it in gold. A carpet's been laid over the roads. It doesn't quite reach.]],
            [[Long windows let in a light like milk. They've been painted over, on the outside, up to the height of a tall man.]],
            [[A row of gilt chairs for the council stands along the side. Five of them. They've all been moved a little nearer to the throne than they ought to be.]],
            } },
        g = { name = 'The Palace Gardens', spawn = c.hunt(4702, 4703), texts = {
            [[Gravel walks run between clipped hedges, as straight as a rule. The gardeners stopped coming. The hedges have been keeping themselves up.]],
            [[A long canal lies here with swans on it. The swans are wood. They're wound up on Sundays, when the king walks.]],
            [[White peacocks go along the terrace, with their tails cut off. The feathers are for hats.]],
            [[A summerhouse with a table, and a game of draughts, half played. There's a card on it: "Your move. C.A." The dust on the pieces is as thick as felt.]],
            [[A row of plum trees has been planted by hand, crooked. ALDRIC AND CORVANE, says a slate, in a child's writing, OUR ORCARD.]],
            [[The box here's been clipped into soldiers, a company of them, with spears. They were facing the house.]],
            }, details = { 'Snip.', 'A window goes dark in the upper floor.', 'There\'s a glove in the hedge, and it\'s waving.', 'Something walks alongside, on the other side of the yew.' } },
        L = { like = 'g', spawn = c.lair(4702, 4704, 2, 5) },
        n = { name = 'The Long Gallery', spawn = c.hunt(4800, 4803), texts = {
            [[Kings hang along the gallery in gold frames, one after another. A few of the frames are empty. There are oily footprints on the carpet in front of those.]],
            [[Doors of white and gold stand at every tenth step. There's an ear painted by each, very small, at the height of the keyhole. It isn't painted.]],
            [[Suits of armour, clocks, and vases as high as a boy. One has a boy in it. He's on duty, he signs, and will you go away.]],
            [[The windows look inwards, on to a court. All of the ones that looked out have been made into cupboards.]],
            [[A carpet runs away down the gallery with a border of hands, each one holding the next one's wrist. It's newer than anything else here.]],
            [[A table's got the day's letters to the king on it. They've been opened, and read, and put back. On the top is a form: "Nothing of interest."]],
            [[Candles stand along the wall in silver arms. Every third one's an arm. It turns to give you more light.]],
            }, details = { 'You\'d swear that the last picture was a fat man.', 'A bell rings, a long way off, and four doors shut.', 'A voice in the next room says that all\'s well.', 'It smells of varnish.',
            'Velvet feet go by, on the other side of the panel.' } },
        N = { like = 'n', spawn = c.lair(4800, 4804, 2, 5) },
        r = { name = 'A Courtier\'s Apartment', spawn = c.HOUSEHOLD, texts = {
            [[A lady-in-waiting has been waiting here since before the war. She's done the whole of the bed-hangings in cross-stitch. The last part says HELP, in a very pretty border.]],
            [[An old general plays with tin soldiers on a tray. He's got to the pass. He puts out a finger, and doesn't move anything.]],
            [[A gentleman of the bedchamber is packing. He does it every night. In the morning he unpacks, and hangs up his travelling cloak.]],
            [[Two maids of honour share a room and a secret, and they stop talking when you come in. One's got straw in her hair. It's fresh straw.]],
            [[The king's old tutor lives here. He's eighty-nine. "He was never stupid," he tells you, before you've said a word. "He was obliging."]],
            } },
        R = { name = 'A Council Apartment', spawn = c.lair(4801, 4804, 2, 5), texts = {
            [[Everything in the room is black, and new, and the drawers have been left open a finger's breadth, with a hair across each. You've broken one just by looking.]],
            [[A mirror hangs here, with a small room behind it, and a chair, and a cushion on the chair with a dent in it. The dent's warm.]],
            [[A conjuror's trunks are stacked against the wall. One's got a voice in it, saying, over and over, very softly, that all's well.]],
            } },
        w = { name = 'A Servants\' Passage', spawn = c.hunt(4801, 4803), texts = {
            [[The passage runs along inside the wall, just wide enough for a tray. Pinholes of light come through at eye height. There's a stool under each.]],
            [[Dishes are stacked down here as high as your head, dirty, with gold rims. The king's have a cross chalked on them. They're being kept.]],
            [[A row of hooks, with a livery on each and a number. Number nine's has been folded, and laid on the floor, with a candle.]],
            [[A chute comes down through the ceiling for coal, or for linen. There's a scrap of paper caught in it: "I heard them again. I can't write it down, he's"]],
            [[Speaking tubes come out of the wall in a bunch, like a pipe organ. The labels say CHAPEL, BEDCHAMBER, BATH. Somebody's gone along and corked them. He's missed one.]],
            }, details = { 'A panel slides shut.', 'There\'s wire in a coil on the floor, very thin.', 'The dust\'s been swept, up the middle, by a train of velvet.', 'You smell almonds.' } },
        x = { like = 'w', spawn = c.lair(4801, 4803, 2) },
        y = { name = 'The Palace Kitchens', spawn = c.hunt(4801, 4801, 1), texts = {
            [[Forty copper pans hang here, from a thimble to a bath, and you can see your face in all of them. There's somebody else's in the last.]],
            [[A spit long enough for an ox has got a quail on it. A boy's turning it, very fast, to keep warm.]],
            [[The scullery's a foot deep in feathers and suds. A girl's washing one plate. When it's clean she hides it.]],
            [[Barrels are ranged down the wall, with a rose on each, and the bung of one still wet. There's river weed on the hoops.]],
            } },
        k = { name = 'The Guards\' Lodging', spawn = c.lair(4800, 4804, 2, 5), texts = {
            [[Beds in rows, with the blankets boxed. On each there's a blue coat, folded, and a black sash. The sash is on top.]],
            [[The duty board's on the wall. THE KING, it says, MUST NOT: and then a list. It runs down on to the floor.]],
            } },
        m = { name = 'The Royal Stables', spawn = c.HOUSEHOLD, texts = {
            [[Marble mangers, with a name in gold over each. There's one horse left, a very old grey, and forty grooms. They're reading to it.]],
            [[The state coach takes up all of the stable. It hasn't been out since the wedding. There's rice in the lamps.]],
            } },
        G = N('palace_gate', 'The Palace Gate', [[Gates of gilded iron stand open on a white court. The guards cross their pikes, look at your boots, and uncross them, without quite knowing why. A bell's been hung here for anyone with a wrong to ring. The rope's been cut off,
              well out of reach.]], { flags = SAFE }),
        D = N('great_doors', 'The Great Doors', [[Bronze doors, with the whole history of the realm on them, a panel to each king. The last panel's been left smooth. You can see yourself in it, a bit.]], { flags = SAFE }),
        S = N('great_stair', 'The Great Stair', [[A stair wide enough for a troop of horse goes up under a dome. The banister's a lion's back, forty feet long, worn smooth in the middle. That was the king and the marshal, when they were boys, says a footman.
              He looks round.]], { flags = SAFE }),
        O = N('lions_door', 'The Lions\' Door', [[Two stone lions sit on either side of a door of white oak. A man in white plate stands between them, with his hands on the hilt of a sword. He's hardly less still than they are.]], { who = 'kings_lion', flags = SAFE }),
        Q = N('last_antechamber', 'The Last Antechamber', [[A white room, with a row of chairs that have been waited in. A book lies on a stand, for appointments. Every day has got the same name on it, five times over. The doors to the throne are to the
              east.]], { flags = SAFE }),
        U = N('throne', 'The Throne of Highcrown', [[Seven white steps go up to a plain wooden chair. The first king made it himself, and it rocks. Everything else in the room's gold. A window behind it has been painted black, and somebody's scratched a hole in the paint, low down, just big enough
              for one eye.]], { spawn = c.home('king_aldric') }),
        V = N('council_chamber', 'The Council Chamber', [[Five tall black chairs stand at a round black table. There's a sixth, much lower, for the king. A fire's burning, and has got letters in it. Behind the end chair a panel's been left on the latch, and a stair goes down.]],
              { spawn = c.lair(4800, 4804, 3, 5) }),
        P = N('heralds_office', 'The Herald\'s Office', [[Trumpets hang on the wall, each in a bag. There's a stand with a book on it, and a very long list of the right way to say people's names. It's been twenty years since he had a new one. He's sharpened the
              pencil.]], { who = 'tobias_venn', flags = SAFE }),
        J = N('picture_room', 'The Keeper of Pictures', [[Frames lean ten deep around the walls. In all of them there's a landscape with a grey smear across the middle. She's tried a corner of one with a wet sponge. There's a gate under it, and it's open.]],
              { who = 'agnes_lisle', flags = SAFE }),
        f = N('great_kitchen', 'The Great Kitchen', [[A kitchen as big as a barn, with a fire at each end that you could walk into. On the long table there's a tureen with a lion on the lid, and a chair next to it. A mouse in a cage has the first spoonful.]],
              { who = 'martha_dunn', flags = SAFE }),
        A = N('west_lodge', 'The Orangery Lodge', [[A gardener's lodge, with the door off. Shears hang in a row on the wall. There's a hook for every pair, and there's no pair on any of them.]], { spawn = c.lair(4703, 4703, 2) }),
        B = N('kings_potting_shed', 'The King\'s Potting Shed', [[He comes here on Sundays, by himself. There's a very old coat on a nail, and a bench of seedlings, each with its label. They're plums. He's been trying to get one to go straight.]], { flags = SAFE }),
        C = N('music_room', 'The Music Room', [[Forty chairs, and a harp with a dust sheet on it, shaped like a woman weeping. A hand comes out from under the sheet, and plays one note.]], { spawn = c.lair(4802, 4803, 2) }),
        E = N('map_room', 'The Map Room', [[A big table with a cloth over it. Under the cloth the whole realm's been modelled in clay, with a black horse at the pass. Somebody's stuck a pin through it. Somebody else has been in, since, and taken it
              out.]], { spawn = c.lair(4800, 4803, 2) }),
        F = N('chapel_royal', 'The Chapel Royal', [[A little gold chapel with one stall. The king prays here for the people of the city. The prayer's been written out for him, and it's been corrected, in another hand.]], { flags = SAFE }),
        H = N('cabinet', 'The Cabinet of Curiosities', [[Shelves of wonders in jars: an orange, an ear of wheat, a horseshoe, some road. A card on the last one says GRAVEL, FROM BEYOND. DO NOT TOUCH.]], { spawn = c.lair(4801, 4803, 2) }),
        I = N('buttery', 'The Porter\'s Buttery', [[A hatch with a shelf. Rope, torches and hard biscuit are given out from here to the palace's own people. The man at the hatch is asleep. You leave the money in the dish, like everybody else.]], { shop = 'palace_buttery', flags = SAFE }),
        K = N('petition_stone', 'The Petition Stone', [[A block of blue stone stands in the court, with a slot in the top worn as smooth as a mouth. ANY OF MINE MAY ASK, it says. A rook's nest has been built in the slot, and it's lined with paper.]], { flags = SAFE }),
        M = N('sundial_lawn', 'The King\'s Oak', [[An oak stands in the middle of the lawn, hollow, big enough for two small boys. Letters are cut inside, A and C, and a crown over the wrong one.]], { spawn = c.lair(4703, 4703, 2) }),
        W = N('riding_school', 'The Riding School', [[A floor of tan bark under a wooden roof. A black saddle hangs on the end wall, by itself, with crape round it. There's a sugar lump on the pommel. It's fresh.]]),
        Y = N('tack_room', 'The Back Stair', [[A narrow stair between the stables and the servants' side, with a smell of polish and mice. The third step's loose. Letters used to be left under it, for somebody.]]),
        Z = N('poisoners_closet', 'The Still Room', [[Jam used to be made in here. The shelves have small grey bottles on them, now, in order of how long each takes.]], { spawn = c.lair(4801, 4804, 2, 5) }),
        b = N('butlers_pantry', 'The Butler\'s Pantry', [[Silver in green baize, and a sink, and a trapdoor for the wine. It has a draught coming up round it that has no smell of wine. It smells of wax.]]),
        d = N('linen_room', 'The Linen Room', [[Sheets, from floor to ceiling, and lavender. A girl has been asleep in the pillowcases since Tuesday. She's not going back out there, she says, till he's stopped.]], { spawn = c.HOUSEHOLD }),
        e = N('bell_board', 'The Board of Bells', [[A hundred bells on springs, one to a room. The king's has been wrapped in flannel, and the flannel has been sewn on.]], { spawn = c.lair(4801, 4803, 2) }),
        i = N('ice_house', 'The Larder', [[Salmon lie here on blocks of ice, silver, all in a row, with grass still in their mouths. River weed, and a bit of green string. That's a ferryman's knot.]], { spawn = c.lair(4801, 4801, 2) }),
    },
    links = c.links('palace'),
}

-- the doors of the throne hall: for whoever has brought a petition, and those with them
local story = sm.require('packs.royal_city.story.book').story

local function heard(p)
    for _, q in ipairs(p:group()) do
        if story:state(q, 'petition') == 'complete' then return true end
    end
    return story:state(p, 'petition') == 'complete'
end

sm.exit.on('before_pass', { map = c.zone.map, room = c.zone:room('last_antechamber'), dir = 'east' }, function(_, p)
    if p.number or heard(p) then return end
    return 'The usher at the doors looks you up and down. "Is there a petition?" he says. "No? With all its seals? There\'s a herald for that."'
end)
