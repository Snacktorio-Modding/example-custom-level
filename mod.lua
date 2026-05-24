-- example custom level on how to register your custom level to be playable in-game

local levelid = ''

return {

  -- called once when the game loads (or when your mod is marked 'active')
  load = function(mod_id)

    print('Hello world!', mod_id)

    -- register the level making it available to the player in the custom level world
    -- your level name in the game code will be referenced as mod_id + '_' + the id you register here
    -- in this case mod_id + '_' + custom1
    -- you could register more than one level here if you wanted, but should give them unique names to each other within your mod
    -- this function will return the level id for you to use later
    levelid = mod.register(mod_id, 'custom1',
      {
        -- level name for overworld
        name = 'Pie In The Sky!',

        -- the 3 beast slots shown in the overworld should match the beasts in your level
        -- in this case we just have 'beast2' in our level so only one entry
        beasts = {'beast2', '', ''},

        -- same for stars, beast id or 'secret' if you have a secret one
        -- in this case we work from the other side, 'secret' first if you have it, then the beast star
        stars = {'', 'beast2', 'secret'},

        -- then we need to define the 'progmap' for the level
        -- this allows you to define beast orders unlocking other beasts
        -- see the progmap definition in the globals.lua file to see how it's used for multi-beast levels
        progmap = {
          start = 'beast2', -- starting beast
          order1 = {'beast2', 'order1'}, -- first order is beast2's order1 as defined in Tiled
          finish = 'order1met' -- dialogue key to run when all beast+orders are done (see below)
        },

        -- now we need some custom dialogue for the bot!
        dialogue = {
          -- intiial dialogue automatically shown on level start
          intro = {
            "Good Morning Chef! Bit of a strange one today, we managed to find a beast all the way up here in the clouds!",
            "Must be a bit lost the poor thing, some good food in it\'s belly should help it on it\'s way!",
            "Unfortunately it'll be a bit tricky to actually reach the beast with these islands all over the place, but if you scrounge enough resources you should be able to get around.",
            "Try not to look down..."
          },
          -- reminder prompt before orders are taken
          whatdoing = {
            "You'll need to actually make a path over to the beast first before you can feed it...",
            "See what resources are around on the different islands and go from there!"
          },
          -- triggered when order1 (as mapped in progmap) is accepted
          order1got = {
            "Ah Pie + Smash, some serious comfort food!",
            "You'll need to search around some of the other islands to get all the resources you need.",
            "Mind your step!"
          },
          -- shown if talking to the bot while order is in the 60s timer
          order1meet = {
            "Great work Chef, keep it up for another minute and we'll be all done here!"
          },
          -- show if talking to the bot while order is met
          -- as we set it to 'finish' above, it will automatically show when the order is finished
          order1met = {
            "Excellent work Chef! Now the Beast is fed it'll be able to get out of here back through the void.",
            "As for us, well, I'm not sure sure how we'll be getting down...",
            "Make sure to claim your star from the Beast!"
          }
        },

        -- the default machine list shown is based on all of the dinners assigned to beasts
        -- i.e. we assigned 'dinner1' (soup) to beast2's order1, so all machines required for 'dinner' will be shown
        -- however, custom levels use a 'blank' chef so no inherent progress is stored apart from general progress for the custom level itself
        -- that means story unlocked machines (upgraded machines, overclocker, drizzler, cooler etc) won't be unlocked by default
        -- you will need to manually allow those machines for your level, if you want them!

        -- here we allow use of upgraded pumps (pump2) and upgraded furnaces (furnace2) 
        machines = {'pump2', 'furnace2'}


      })
    return true
  end,

  -- called when the player actually loads a custom level, and is now in the level
  -- here you can set what tools may be required, or run any special logic you might want
  start = function(mod_id)
    -- your custom level will be loaded as your mod_id + '_' + the level id you registered
    -- you should check that your level is the active level or your code will be run for any custom level!!
    if game.g.level == levelid then
      -- do something when your level loads!
    end
  end,

  -- if you want, you could also hook into any of the other event hooks
  -- just like a normal functionality mod!
  -- for this level, snacktorio doesn't actually have a kill plane at the bottom of levels becuase there's usually bedrock
  -- so every frame we check the player position and if they've fallen off and are heading towards the bottom
  -- we automatically respawn them back to their spawn point
  step = function()
    -- if it's my level
    if game.g.level == levelid then
      -- maps are 200x200 blocks, each block 17 pixels
      -- this level we built from 100y upwards so anything below 180 is likely you fell
      if game.g.player and game.g.player.y >= 180*17 then
        game.g.player.scripts.respawn()
      end
    end
  end

}