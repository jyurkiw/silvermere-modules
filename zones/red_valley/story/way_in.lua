-- The end of the road, at the foot of the landslide, and the way into the tunnel.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.red_valley.zone')

zone:open_road {
    name = 'The Foot of the Landslide', to = 'tunnel_mouth',
    desc = [[Half a hillside has sat down in the road. Red earth, boulders and whole trees are heaped to the top of the cutting, and it's still
      settling. Somebody has dug a hole in the bottom of it, no bigger than a barn door, and held it open with wagon axles. The road runs
      northwest, and a lantern hangs just inside the hole, to the southeast.]],
}
