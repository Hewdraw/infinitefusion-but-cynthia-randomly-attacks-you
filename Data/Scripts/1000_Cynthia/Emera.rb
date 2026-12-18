EMERADICT = {
    # : => {
    #     :name => "",
    #     :description => ".",
    #     :rarity => :,
    # },

    :TRAININGGEAR => {
        :name => "Training Gear",
        :description => "Your Pokemon evolve 5 levels earlier. Gain 3 Evolution Stones at the start.",
        :rarity => :STARTER,
    },
    :CATCHINGNET => {
        :name => "Catching Net",
        :description => "Obtain an extra Bug Pokemon every Premier Ball floor.", #todo change to not be tied to specific floors
        :rarity => :STARTER,
    },
    :EMPTYGUN => {
        :name => "Empty Gun",
        :description => "Using a Gun move also uses Roulette. Gain Illegal Gun Parts at the start.",
        :rarity => :STARTER,
    },
    :EXPLORERBADGE => {
        :name => "Explorer Badge",
        :description => "Unknown rooms are twice as common and you obtain a random Pokemon in them.",
        :rarity => :STARTER,
    },
    :STICKYKEY => {
        :name => "Sticky Key",
        :description => "Use Greater Metronome instead of Fighting. Start with a Metronome.",
        :rarity => :STARTER,
    },
    :EJECTBALLS => {
        :name => "Eject Balls",
        :description => "Using a move switches your Pokemon out to a random other Pokemon.",
        :rarity => :STARTER,
    },
    :MOSS => {
        :name => "Moss",
        :description => "Permanent Grassy Terrain is activated at the start of the battle. Tasty.",
        :rarity => :STARTER,
        :misccommand => "Eat"
    },
    :INDIEPROOF => {
        :name => "Indie Proof",
        :description => "You can only use 1 Pokemon. Its stats are doubled. It gains the Sturdy Ability.",
        :rarity => :STARTER,
    },
    :DIAMONDPICKAXE => {
        :name => "Diamond Pickaxe",
        :description => "Start mining every 5th floor.",
        :rarity => :STARTER,
    },
    :LUNARDIAL => {
        :name => "Lunar Dial",
        :description => "Your Pokemon gain the Illusion World \"The World\" Ability.",
        :rarity => :STARTER,
    },

    :DEFENDGLOBE => {
        :name => "Defend Globe",
        :description => "Your Bug Pokemon are Unaffected by Flying Moves.",
        :rarity => :EVENT,
    },
    :HYPERSPACEREPEL => {
        :name => "Hyperspace Repel",
        :description => "Makes weak wild Pokemon disappear when you would encounter them.",
        :rarity => :EVENT,
    },
    :KEY => {
        :name => "Key",
        :description => "Use Greatest Metronome instead of Fighting. Can teach Greatest Metronome. Can open locked doors.",
        :rarity => :EVENT,
        :tutormove => :GREATESTMETRONOME,
        :tutorcondition => -> (pokemon) {return true},
    },
    :MOSSPLUS => {
        :name => "Moss+",
        :description => "Permanent Grassy Terrain is activated at the start of the battle. Doubles all healing you do. Tasty.",
        :rarity => :EVENT,
        :misccommand => "Eat"
    },
    :ROCK => {
        :name => "Rock",
        :description => "Rock moves gain 1.2x accuracy.",
        :rarity => :EVENT,
        :cost => 1,
    },
    :TELEPORTGEM => {
        :name => "Teleport Gem",
        :description => "Unown room locations that are unlocked by special conditions are now visited first when available.",
        :rarity => :EVENT,
    },
    :VIPCARD => {
        :name => "VIP Card",
        :description => "50% discount at the Shadross Shop.",
        :rarity => :EVENT,
    },

    :INVARALLOY => {
        :name => "Invar Alloy",
        :description => "Extends Inverse Room by 3 turns. Can teach Inverse Room.",
        :rarity => :EVENT,
        :cost => 1,
        :tutormove => :INVERSEROOM,
        :tutorcondition => -> (pokemon) {return true},
    },

    :PLACEHOLDER => {
        :name => "Placeholder",
        :description => "One or more of your Emeras got changed, use to get a new replacement.",
        :rarity => :EVENT,
        :misccommand => "Use"
    },


    :APPLE => {
        :name => "Apple",
        :description => "Your Pokemon heal for 1/16th when going up a floor.",
        :rarity => :COMMON,
        :towerexclusive => true,
    },
    :BERRYTREE => {
        :name => "Nut Tree",
        :description => "Obtain a random Nut when going up a floor.",
        :rarity => :COMMON,
        :towerexclusive => true,
    },
    :BOOKANDQUILL => {
        :name => "Book & Quill",
        :description => "You can Tutor an extra move in a Tutor floor.",
        :rarity => :COMMON,
        :towerexclusive => true,
    },
    :BREWINGSTAND => {
        :name => "Brewing Stand",
        :description => "Obtain a random Potion Item when going up a floor.",
        :rarity => :COMMON,
        :towerexclusive => true,
    },
    :CAPTURESTYLER => {
        :name => "Capture Styler",
        :description => "Obtain all Pokemon on Premier Ball floors.",
        :rarity => :COMMON,
        :towerexclusive => true,
    },
    # :CHOICEDUMPLING => {
    #     :name => "Choice Dumpling",
    #     :description => "Your Pokemon that use a move that locks them into it become fixated on it, increasing the damage they take and deal with that move.",
    #     :rarity => :COMMON,
    # },
    :COMEBACKEMERA => {
        :name => "Comeback Emera",
        :description => "Your Pokemon gain 1 Accuracy after missing a move.",
        :rarity => :COMMON,
    },
    :FAKEBADGES => {
        :name => "Fake Badges",
        :description => "You can buy items from the shop as if you had 16 badges.",
        :rarity => :COMMON,
        :towerexclusive => true,
    },
    # :FLASHLIGHT => {
    #     :name => "Flashlight",
    #     :description => "Your Pokemon with Illuminate lower the Accuracy of all opponents when it switches in or uses Flash.",
    #     :rarity => :COMMON,
    # },
    :FLOWERWREATH => {
        :name => "Flower Wreath",
        :description => "Your Fairy Pokemon gain Grass type benefits.",
        :rarity => :COMMON,
    },
    :FROZENROCK => {
        :name => "Frozen Rock",
        :description => "Hail is activated at the start of the battle.",
        :rarity => :COMMON,
    },
    :GEOPEBBLE => {
        :name => "Geo Pebble",
        :description => "Can be Flinged once per battle for 150 Power. Can teach Fling.",
        :rarity => :COMMON,
        :tutormove => :FLING,
        :tutorcondition => -> (pokemon) {return true},
    },
    # :GUNPOWDER => {
    #     :name => "Gunpowder",
    #     :description => "Your Pokemons Powder moves apply the Powder effect.",
    #     :rarity => :COMMON,
    # },
    :HAMBURGERSTEAK => {
        :name => "Hamburger Steak",
        :description => "Your Pokemon's Rock Smash damage and additional effect chance doubles.",
        :rarity => :COMMON,
    },
    :HOLYMACKEREL => {
        :name => "Holy Mackerel",
        :description => "Your Water Pokemon deal 1.25x damage to Dark and Ghost Pokemon.",
        :rarity => :COMMON,
    },
    :LEPPAJUICE => {
        :name => "Leppa Juice",
        :description => "Your Pokemon regain 20% of a moves PP (rounded down) when knocking out a Pokemon with it.",
        :rarity => :COMMON,
    },
    :LIGHTDUTYBOOTS => {
        :name => "Light-Duty Boots",
        :description => "Your Pokemon take half damage from Entry Hazards.",
        :rarity => :COMMON,
    },
    :LINGERINGPOTIONOFNIGHTVISION => {
        :name => "Lingering Potion of Night Vision",
        :description => "Your Pokemon gain the Keen Eye Ability.",
        :rarity => :COMMON,
    },
    :LINGERINGPOTIONOFOOZING => {
        :name => "Lingering Potion of Oozing",
        :description => "Your Pokemon gain the Liquid Ooze Ability.",
        :rarity => :COMMON,
    },
    :MILKBUCKET => {
        :name => "Milk Bucket",
        :description => "Your Pokemons Status Condition is healed when going up a floor.",
        :rarity => :COMMON,
        :towerexclusive => true,
    },
    :MINTPLANT => {
        :name => "Mint Plant",
        :description => "Obtain a random Mint when going up a floor.",
        :rarity => :COMMON,
        :towerexclusive => true,
    },
    :NEWSHOES => {
        :name => "New Shoes",
        :description => "Your Pokemon with Run Away are unaffected by hazards and their switching moves gain 1 priority.",
        :rarity => :COMMON,
    },
    :NOTEBLOCK => {
        :name => "Noteblock",
        :description => "Your Pokemons Metronome moves will use an additional move.",
        :rarity => :COMMON,
    },
    :OLDCARTRIDGE => {
        :name => "Old Cartridge",
        :description => "Your Pokemons recharge Moves do not recharge when it knocks out a Pokemon.",
        :rarity => :COMMON,
    },
    :OGREBALLOON => {
        :name => "Ogre Balloon",
        :description => "Obtain some Mochis when going up a floor.",
        :rarity => :COMMON,
        :towerexclusive => true,
    },
    :POTIONOFREGENERATION => {
        :name => "Potion of Regeneration",
        :description => "Your Pokemon gain Aqua Ring at the start of the battle.",
        :rarity => :COMMON,
    },
    :POTIONOFSWIFTNESS => {
        :name => "Potion of Swiftness",
        :description => "Your Pokemons Speed is doubled on the first turn of the battle.",
        :rarity => :COMMON,
    },
    # :REDSTONEBLOCK => {
    #     :name => "Redstone Block",
    #     :description => "Activates Plus and Minus, Your Pokemon are treated as having plus and minus for the effects of moves.",
    #     :rarity => :COMMON,
    # },
    :ROTOMDEX => {
        :name => "Rotom Dex",
        :description => "Gain 1 Sinnoh Coin when you obtain a Pokemon from a Premier Ball floor.",
        :rarity => :COMMON,
        :towerexclusive => true,
    },
    # :SELFCONTROLEMERA => {
    #     :name => "Self Control Emera",
    #     :description => "Your Pokemon will hit a random opponenent in confusion instead of themselves.",
    #     :rarity => :COMMON,
    # },
    # :SHIV => {
    #     :name => "Shiv",
    #     :description => "Your Pokemons Foul Play will use the highest attacking stat on the field.",
    #     :rarity => :COMMON,
    # },
    :STUNSEED => {
        :name => "Stun Seed",
        :description => "Opposing Pokemon that knock out your Slugma, Gulpin, Swellow or Rhydon will be Paralyzed.",
        :rarity => :COMMON,
    },
    # :TECTONICPLATE => {
    #     :name => "Tectonic Plate",
    #     :description => "Your Pokemons Magnitude can reach 15.",
    #     :rarity => :COMMON,
    # },
    # :TERRAINSCANNER => {
    #     :name => "Terrain Scanner",
    #     :description => "Your Pokemons Terrain Pulse starts a random Terrain if there is no Terrain active.",
    #     :rarity => :COMMON,
    # },
    # :TNT => {
    #     :name => "TNT",
    #     :description => "Your Pokemons Explosion moves clear all field effects.",
    #     :rarity => :COMMON,
    # },
    :TRASHBAGS => {
        :name => "Trash Bags",
        :description => "Your Pokemon gain the Pickup Ability. You gain a random Pickup item when going up a floor",
        :rarity => :COMMON,
        :towerexclusive => true,
    },
    :WATERBUCKET => {
        :name => "Water Bucket",
        :description => "Your Pokemon gain the Damp Ability.",
        :rarity => :COMMON,
    },
    # :WEATHERBALLOON => {
    #     :name => "Weather Balloon",
    #     :description => "Your Pokemons Weather Ball starts a random Weather if there is no Weather active.",
    #     :rarity => :COMMON,
    # },
    # :WINDYKNIFE => {
    #     :name => "Windy Knife",
    #     :description => "Your Pokemons Razor Wind is now a 40 Base Power Multistrike move.",
    #     :rarity => :COMMON,
    # },
    # :WORM => {
    #     :name => "Worm",
    #     :description => "Your Pokemons Rage and Bide will also Taunt opposing Pokemon and redirect moves to itself.",
    #     :rarity => :COMMON,
    # },

    :ALARMCLOCK => {
        :name => "Alarm Clock",
        :description => "Your Pokemon gain the Early Bird Ability.",
        :rarity => :UNCOMMON,
    },
    # :ALERTSPECS => {
    #     :name => "Alect Specs",
    #     :description => "Your Pokemon gain the Sticky Hold Ability.",
    #     :rarity => :UNCOMMON,
    # },
    :CHOICERIBBON => {
        :name => "Choice Ribbon",
        :description => "Your Pokemon gain 1 Crit stage when using the same move repeatedly.",
        :rarity => :UNCOMMON,
    },
    :CONDITIONMIRROR => {
        :name => "Condition Mirror",
        :description => "Your Pokemon gain the Synchronize Ability.",
        :rarity => :UNCOMMON,
    },
    :ENDERCHEST => {
        :name => "Ender Chest",
        :description => "You can pay Sinnoh Coins to open chests again.",
        :rarity => :UNCOMMON,
        :towerexclusive => true,
    },
    # :EXTRADICE => {
    #     :name => "Extra Dice",
    #     :description => "Your Pokemons Multistrike moves hit an addtional time.",
    #     :rarity => :UNCOMMON,
    # },
    # :FICKLERIBBON => {
    #     :name => "Fickle Ribbon",
    #     :description => "Your Pokemon gain 1 Crit stage when using a different move than the turn before.",
    #     :rarity => :UNCOMMON,
    # },
    :GALARICATWIG => {
        :name => "Galarica Twig",
        :description => "Your Pokemon gain the Quick Draw Ability.",
        :rarity => :UNCOMMON,
    },
    # :GIGAREMOUNIT => {
    #     :name => "Gigaremo Unit",
    #     :description => "Applying Drowsy also Confuses.",
    #     :rarity => :UNCOMMON,
    # },
    :GIMMIGHOULCOIN => {
        :name => "Gimmighoul Coin",
        :description => "Gain twice as much Sinnoh Coins from winning a battle.",
        :rarity => :UNCOMMON,
    },
    :GOLDENBELL => {
        :name => "Golden Bell",
        :description => "Your Pokemon heal 1/8th of the damage they deal.",
        :rarity => :UNCOMMON,
    },
    :GOLDENTICKET => {
        :name => "Golden Ticket",
        :description => "Your Pokemon gain the Wonder Trade Ability.",
        :rarity => :UNCOMMON,
    },
    :HEAVYCLAY => {
        :name => "Heavy Clay",
        :description => "Effects that your Pokemon activate on the Field or a Side last 1 turn longer.",
        :rarity => :UNCOMMON,
    },
    # :JACKOLANTERN => {
    #     :name => "Jack O'Lantern",
    #     :description => "Your Pokemons Will-O-Wisp cannot miss. Opposing Pokemon take twice as much burn damage.",
    #     :rarity => :UNCOMMON,
    # },
    :LIGHTNINGROD => {
        :name => "Lightning Rod",
        :description => "Electric Terrain is activated when you activate Rain.",
        :rarity => :UNCOMMON,
    },
    :LONGLENS => {
        :name => "Long Lens",
        :description => "You Pokemon gain 1.1x Accuracy.",
        :rarity => :UNCOMMON,
    },
    :LUCKYCHARM => {
        :name => "Lucky Charm",
        :description => "Halves the likelyhood of additional effects occuring by opposing Pokemon.",
        :rarity => :UNCOMMON,
    },
    :TOPHAT => {
        :name => "Top Hat",
        :description => "Activates Magic Room at the start of the battle.",
        :rarity => :UNCOMMON,
    },
    :MAGICKALBLEACH => {
        :name => "Magickal Bleach",
        :description => "Opposing Pokemons Abilities are negated at the start of the battle.",
        :rarity => :UNCOMMON,
    },
    :MILOTICSCALE => {
        :name => "Milotic Scale",
        :description => "Your Pokemons Defense and Special Defense increase by 1.1x while they have a Status Condition.",
        :rarity => :UNCOMMON,
    },
    :MOSSYROCK => {
        :name => "Mossy Rock",
        :description => "Grassy Terrain is activated at the start of the battle. Contains Moss.",
        :rarity => :UNCOMMON,
        :misccommand => "Eat"
    },
    :PHANTOMMEMBRAME => {
        :name => "Phantom Membrame",
        :description => "Opposing Pokemon lose 1 Crit stage.",
        :rarity => :UNCOMMON,
    },
    # :POCKETMETEOR => {
    #     :name => "Pocket Meteor",
    #     :description => "Your Pokemon gain Focus Energy when they lower their own Attack or Special Attack once per battle.",
    #     :rarity => :UNCOMMON,
    # },
    :POKEDEX => {
        :name => "Pokedex",
        :description => "You can obtain a Pokemon twice in a Premier Ball floor.",
        :rarity => :UNCOMMON,
        :towerexclusive => true,
    },
    # :POTIONOFFIRERESISTANCE => {
    #     :name => "Potion of Fire Resistance",
    #     :description => "Your Pokemon take half damage from the first fire move in a battle.",
    #     :rarity => :UNCOMMON,
    # },
    # :POTIONOFWATERBREATHING => {
    #     :name => "Potion of Water Breathing",
    #     :description => "Your Pokemon are half damage from by the first water move in a battle.",
    #     :rarity => :UNCOMMON,
    # },
    # :POTIONOFWINDCHARGING => {
    #     :name => "Potion of Wind Charging",
    #     :description => "Opposing Pokemon get switched out when they knock out Your Pokemon once per battle.",
    #     :rarity => :UNCOMMON,
    # },
    # :SLOWPOKETAIL => {
    #     :name => "Slowpoke Tail",
    #     :description => "Your Pokemon will heal 1/3rd hp when switching out below half hp once per battle per pokemon.",
    #     :rarity => :UNCOMMON,
    # },
    :SPLASHPOTIONOFHARMING => {
        :name => "Splash Potion of Harming",
        :description => "Opposing Pokemon take 1/4th HP damage at the start of the battle.",
        :rarity => :UNCOMMON,
    },
    :SPLASHPOTIONOFPOISON => {
        :name => "Splash Potion of Poison",
        :description => "Opposing Pokemon get poisoned at the start of the battle.",
        :rarity => :UNCOMMON,
    },
    :SPLASHPOTIONOFSLOWNESS => {
        :name => "Splash Potion of Slowness",
        :description => "Opposing Pokemons Speed is lowered by 1 stage at the start of the battle.",
        :rarity => :UNCOMMON,
    },
    :SPLASHPOTIONOFWEAKNESS => {
        :name => "Splash Potion of Weakness",
        :description => "Opposing Pokemons Attack is lowered by 1 stage at the start of the battle.",
        :rarity => :UNCOMMON,
    },
    :VANGUARDBELL => {
        :name => "Vanguard Bell",
        :description => "Your Pokemon heal 10% HP when applying a non-volatile Status.",
        :rarity => :UNCOMMON,
    },
    # :WINDCHARGE => {
    #     :name => "Wind Charge",
    #     :description => "Opposing Pokemon get switched out at the start of the battle.",
    #     :rarity => :UNCOMMON,
    # },

    :ABSORPTIONEMERA => {
        :name => "Absorption Emera",
        :description => "Your Pokemon heal 1/4th HP when knocking out a Pokemon.",
        :rarity => :RARE,
    },
    :BAGOFTRICKS => {
        :name => "Bag of Tricks",
        :description => "Trick Room activates at the start of the battle.",
        :rarity => :RARE,
    },
    :BUDDYSHIELD => {
        :name => "Buddy Shield",
        :description => "Your Pokemon gain the Friend Guard Ability.",
        :rarity => :RARE,
    },
    :CALTROPS => {
        :name => "Caltrops",
        :description => "Put a layer of Spikes on the opponents field at the start of the battle.",
        :rarity => :RARE,
    },
    :CHAOSEMERALD => {
        :name => "Chaos Emera-ld",
        :description => "Gain a random Legendary Emera effect each battle.",
        :rarity => :RARE,
    },
    :CRT => {
        :name => "CRT",
        :description => "Your Pokemon gain the Static Ability.",
        :rarity => :RARE,
    },
    :CURSEINCENSE => {
        :name => "Curse Incense",
        :description => "Opposing Pokemon heal 30% less HP.",
        :rarity => :RARE,
    },
    :FERMENTEDSPIDEREYE => {
        :name => "Fermented Spider Eye",
        :description => "Inverse Room activates at the start of the battle.",
        :rarity => :RARE,
    },
    :GOLDENLEPPABERRY => {
        :name => "Golden Leppa Nut",
        :description => "Your Pokemon do not use PP half the time.",
        :rarity => :RARE,
    },
    :LINGERINGPOTIONOFTURTLEMASTER => {
        :name => "Lingering Potion of Turtle Master",
        :description => "Your Pokemon gain the Truant Ability and 2 Defense and Special Defense stages on switchin.",
        :rarity => :RARE,
    },
    :HEAVYCORE => {
        :name => "Heavy Core",
        :description => "Your Pokemon are under the effect of Gravity, their Speed is halved and they gain 1.1x in all other stats.",
        :rarity => :RARE,
    },
    :KNIFE => {
        :name => "Knife",
        :description => "Your Pokemon gain the Pickpocket Ability. Skeletons dislike it.", #todo make the skeleton appears fail
        :altdescription => "Your Pokemon gain the Pickpocket Ability. Skeletons dislike it. Makes your Knives STAB harder.",
        :altdescriptioncondition => -> () {return hasEmera?(:LUNARDIAL)},
        :rarity => :RARE,
        :misccommand => "Use"
    },
    # :MACE => {
    #     :name => "Mace",
    #     :description => "Switching out will make the next attack do 1.3x damage.",
    #     :rarity => :RARE,
    # },
    :MINIREMO => {
        :name => "Miniremo",
        :description => "Your Pokemon that are not Shadow deal 1.2x damage and take 1.2x damage.",
        :rarity => :RARE,
    },
    :PERKEO => {
        :name => "Perkeo",
        :description => "Your Pokemon regain their consumed Items at the end of the battle.",
        :rarity => :RARE,
    },
    # :SECONDGLOVE => {
    #     :name => "Second Glove",
    #     :description => "Your Pokemons Punching moves will hit an addtional time for reduced damage.",
    #     :rarity => :RARE,
    # },
    :SPINNINGLEEK => {
        :name => "Spinning Leek",
        :description => "Your Pokemon gain 1 Crit stage.",
        :rarity => :RARE,
    },
    # :SPLASHPOTIONOFWEAVING => {
    #     :name => "Splash Potion of Weaving",
    #     :description => "Knocking out the first Opposing Pokemon before it switches out puts down Sticky Web.",
    #     :rarity => :RARE,
    # },
    # :SYNCHROMACHINE => {
    #     :name => "Synchro Machine",
    #     :description => "Switching out will grant its ability to the next Pokemon.",
    #     :rarity => :RARE,
    # },
    :SYNCSTONEULTIMATE => {
        :name => "Sync Stone Ultimate",
        :description => "Your Pokemon gain Affection.",
        :rarity => :RARE,
    },
    :TOTEMSTICKER => {
        :name => "Totem Sticker",
        :description => "Your Pokemons lowest stat is raised by 1 stage at the start of the battle.",
        :rarity => :RARE,
    },
    :YINYANGORB => {
        :name => "Yin Yang Orb",
        :description => "Your Pokemon gain the Glutton, Cud Chew, Cheek Pouch abilities.",
        :rarity => :RARE,
    },

    # : => {
    #     :name => "",
    #     :description => ".",
    #     :rarity => :LEGENDARY,
    #     :legendary => [],
    #     :tutormove => :,
    #     :tutorcondition => -> (pokemon) {return pokemon.hasType?(:)},
    # },

    :ARCEUSRING => {
        :name => "Arceus Ring",
        :description => "Your Pokemon gain the benefits of all types.",
        :rarity => :LEGENDARY,
        #:legendary => [:ARCEUS],
        :tutormove => :JUDGMENT,
        :tutorcondition => -> (pokemon) {return true},
    },
    :AURORADROP => {
        :name => "Aurora Drop",
        :description => "Your Pokemons lowest attacking stat is raised to 0.9x the highest attacking stat.",
        :rarity => :LEGENDARY,
        #:legendary => [:DEOXYS],
        :tutormove => :PSYCHOBOOST,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:PSYCHIC)},
    },
    :BERSERKERARMOR => {
        :name => "Berserker Armor",
        :description => "Your Pokemon gain the Battle Armor and Berserk Abilities.",
        :rarity => :LEGENDARY,
        #:legendary => [:MEWTWO],
        :tutormove => :PSYSTRIKE,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:PSYCHIC)},
    },
    :BINDINGMOCHI => {
        :name => "Binding Mochi",
        :description => "Your Pokemon gain the Toxic Boost Ability.",
        :rarity => :LEGENDARY,
        :tutormove => :MALIGNANTCHAIN,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:POISON)},
    },
    :BRAINPRISM => {
        :name => "Brain Prism",
        :description => "Opposing Pokemon take 1.5x supereffective damage.",
        :rarity => :LEGENDARY,
        #:legendary => [:NECROZMA],
        :tutormove => :PHOTONGEYSER,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:PSYCHIC)},
    },
    :COSMICFLUTE => {
        :name => "Cosmic Flute",
        :description => "Your Pokemon gain 1.1x Defense and Special Defense and their weight is doubled.",
        :rarity => :LEGENDARY,
        :tutormove => :COSMICPOWER,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:PSYCHIC)},
    },
    :DISCOVERYSLATE => {
        :name => "Discovery Slate",
        :description => "Your Pokemon gain the Solid Rock Ability.",
        :rarity => :LEGENDARY,
        #:legendary => [:REGISTEEL, :REGICE, :REGIROCK, :REGIGIGAS],
        :tutormove => :EXPLOSIONPLUS,
        :tutorcondition => -> (pokemon) {return true},
    },
    # :ELDERGUARDIANEYE => {
    #     :name => "Elder Guardian Eye",
    #     :description => "Opposing pokemon have to recharge when hitting a Rock, Ground, or Steel type with a supereffective attack.",
    #     :rarity => :LEGENDARY,
    #     :tutormove => :PRISMATICLASER,
    #     :tutorcondition => -> (pokemon) {return pokemon.hasType?(:WATER)},
    # },
    # :Vortex Stone => {
    #     :name => "Vortex Stone",
    #     :description => "Your Pokemon are 1.5x more likely to apply additional Status Conditions.",
    #     :rarity => :LEGENDARY,
    #     :legendary => ["Articuno", "Zapdos", "Moltres"],
    #     :tutormove => :TRIATTACKPLUS,
    #     :tutorcondition => -> (pokemon) {return pokemon.hasType?(:ICE) || pkmn.hasType?(:FIRE) || pkmn.hasType?(:ELECTRIC)},
    # },
    :ENIGMASTONE => {
        :name => "Enigma Stone",
        :description => "Your Pokemon heal 1/4th hp when hit by a super effective move.",
        :rarity => :LEGENDARY,
        :legendary => ["Latias"],
        :tutormove => :DRACOMETEORPLUS,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:PSYCHIC) || pokemon.hasType?(:DRAGON)},
    },
    # :GOLDSILVERBALL => {
    #     :name => "Gold & Silver Ball",
    #     :description => "Your Pokemons charging moves skip the charging turn. Your Pokemon delayed moves activate 1 turn earlier.",
    #     :rarity => :LEGENDARY,
    #     :legendary => ["Celebi"],
    #     :tutormove => :FUTURESIGHTPLUS,
    #     :tutorcondition => -> (pokemon) {return pokemon.hasType?(:PSYCHIC)},
    # },
    # :POKEMONCOLOSSEUMBONUSDISC => {
    #     :name => "Pokemon Colosseum Bonus Disc",
    #     :description => "Your Pokemons Wish also heals at the end of the turn. May occasionally grant a wish when going up a floor.",
    #     :rarity => :LEGENDARY,
    #     :legendary => ["Jirachi"],
    #     :tutormove => :DOOMDESIRE,
    #     :tutorcondition => -> (pokemon) {return pokemon.hasType?(:STEEL)},
    # },
    # :MIRAGEGENE => {
    #     :name => "Mirage Gene",
    #     :description => "Opposing Pokemon take not very effective damage for moves they are immune to or take mostly ineffective damage from.",
    #     :rarity => :LEGENDARY,
    #     :legendary => ["Mew"],
    #     :tutormove => :GENESISSUPERNOVA,
    #     :tutorcondition => -> (pokemon) {return pokemon.hasType?(:PSYCHIC)},
    # },
    :MOONHEART => {
        :name => "Moon Heart",
        :description => "Your Pokemon take 0.8x damage while their HP is full.",
        :rarity => :LEGENDARY,
        :tutormove => :MOONGEISTBEAM,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:GHOST)},
    },
    # :PRISMATICBELL => {
    #     :name => "Prismatic Bell",
    #     :description => "Your Pokemons Healing moves will now also heal their Status Condition.",
    #     :rarity => :LEGENDARY,
    #     :legendary => [:HOOH, :LUGIA], #todo
    #     :tutormove => :REVIVALBLESSING,
    #     :tutorcondition => -> (pokemon) {return pokemon.hasType?(:FLYING)},
    # },
    :REDCHAIN => {
        :name => "Red Chain",
        :description => "Opposing Pokemon with Legendary Pressure lose 1 stage in all stats at the start of the battle.",
        :rarity => :LEGENDARY,
        :tutormove => :MYSTICALPOWER,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:PSYCHIC)},
    },
    # :REDSTONEHEART => {
    #     :name => "Redstone Heart",
    #     :description => "Your Pokemons Substitutes become Redstone Cubes.",
    #     :rarity => :LEGENDARY,
    #     :tutormove => :REDSTONEDUSTER,
    #     :tutorcondition => -> (pokemon) {return pokemon.hasType?(:ELECTRIC)},
    # },
    # :RGBORB => {
    #     :name => "RGB Orb",
    #     :description => "Your Shiny Pokemon gain 1.1x Attack, Defense, Special Attack, and Special Defense. Shiny Pokemon are more common.",
    #     :rarity => :LEGENDARY,
    #     :legendary => [:GROUDON, :KYOGRE, :RAYQUAZA],
    #     :tutormove => :VCREATE,
    #     :tutorcondition => -> (pokemon) {return pokemon.hasType?(:DRAGON)},
    # },
    :RUSTEDSHIELD => {
        :name => "Rusted Shield",
        :description => "Your Pokemon gain 1.2x Defense.",
        :rarity => :LEGENDARY,
        :tutormove => :BEHEMOTHBASH,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:STEEL)},
    },
    :RUSTEDSWORD => {
        :name => "Rusted Sword",
        :description => "Your Pokemon gain 1.2x Attack.",
        :rarity => :LEGENDARY,
        :tutormove => :BEHEMOTHBLADE,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:STEEL)},
    },
    # :SCARLETBOOK => {
    #     :name => "Scarlet Book",
    #     :description => "Your Pokemon are unaffected by negative effects of weathers.",
    #     :rarity => :LEGENDARY,
    #     :tutormove => :COLLISIONCOURSE,
    #     :tutorcondition => -> (pokemon) {return pokemon.hasType?(:FIGHTING)},
    # },
    # :SHADOWCRYSTAL => {
    #     :name => "Shadow Crystal",
    #     :description => "Opposing Pokemon take 1/8th damage while they are drowsy.",
    #     :rarity => :LEGENDARY,
    #     :legendary => [:DARKRAI],
    #     :tutormove => :DARKVOID,
    #     :tutorcondition => -> (pokemon) {return pokemon.hasType?(:DARK)},
    # },
    :SCULKSHRIEKER => {
        :name => "Sculk Shrieker",
        :description => "When Your Pokemon uses a Sound move a random opposing Pokemons Defense is lowered by 2 and Accuracy by 1.",
        :rarity => :LEGENDARY,
        :tutormove => :BOOMBURST,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:DARK)},
    },
    :SUNHEART => {
        :name => "Sun Heart",
        :description => "Opposing Pokemon take 1.2x damage while their HP is full.",
        :rarity => :LEGENDARY,
        :tutormove => :SUNSTEELSTRIKE,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:STEEL)},
    },
    :TEALMASK => {
        :name => "Teal Mask",
        :description => "Your Pokemon holding an Ogrepon Mask will gain the corresponding Embody Aspect on Switch in.",
        :rarity => :LEGENDARY,
        :tutormove => :IVYCUDGEL,
        :tutorcondition => -> (pokemon) {return true},
    },
    :TERACRYSTAL => {
        :name => "Tera Crystal",
        :description => "Your Pokemon gain their Hidden Power type as a third type. Can be used to change Hidden Power type.",
        :rarity => :LEGENDARY,
        :tutormove => :TERASTARSTORM,
        :tutorcondition => -> (pokemon) {return true},
        :misccommand => "Change Type"
    },
    :TOXICCHAIN => {
        :name => "Toxic Chains",
        :description => "Your Pokemon gain the Toxic Chain Ability.",
        :rarity => :LEGENDARY,
        :tutormove => :VENOSHOCK,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:POISON)},
    },
    # :VIOLETBOOK => {
    #     :name => "Violet Book",
    #     :description => "Your Pokemon are unaffected by negative effects of terrains. Your Pokemon always count as grounded for terrains.",
    #     :rarity => :LEGENDARY,
    #     :tutormove => :ELECTRODRIFT,
    #     :tutorcondition => -> (pokemon) {return pokemon.hasType?(:ELECTRIC)},
    # },
    :VWHEEL => {
        :name => "V-Wheel",
        :description => "Your Pokemon have Advantage on random number checks.",
        :rarity => :LEGENDARY,
        :tutormove => :SEARINGSHOT,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:FIRE)},
    },
    :WISHINGSTAR => {
        :name => "Wishing Star",
        :description => "Gain an extra Emera when beating Hatsune Miku.",
        :rarity => :LEGENDARY,
        :tutormove => :ETERNABEAM,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:DRAGON)},
        :towerexclusive => true,
    },
    :WISHINGPIECE => {
        :name => "Wishing Piece",
        :description => "Your Pokemon will activate a Raid pulse every 10th turn.",
        :rarity => :LEGENDARY,
        :tutormove => :DYNAMAXCANNON,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:DRAGON)},
    },
    :WITHERSKULL => {
        :name => "Wither Skull",
        :description => "When you apply Poison it becomes Badly Poison.",
        :rarity => :LEGENDARY,
        :tutormove => :MALIGNANTCHAIN,
        :tutorcondition => -> (pokemon) {return pokemon.hasType?(:DARK)},
    },

    :DEVILSKNIFE => {
        :name => "Devilsknife",
        :description => "Your Pokemon use a random Metronome move at the end of each turn.",
        :rarity => :MYTHICAL,
        :tutormove => :SCYTHEMARE,
        :tutorcondition => -> (pokemon) {return true},
        :misccommand => "Use"
    },
}

def grantRandomEmera(customweight = nil, recursion = false)
    return if !getLooplet
    itemlist = getEmeras() 
    if customweight
        raritylist = customweight
    else 
        raritylist = getEmeraWeights()
    end
    itemlist.each_with_index do |item, i|
        next if item.length > 0
        raritylist[i] = 0
    end
    totalrarities = raritylist.sum
    if totalrarities == 0  
        pbMessage("No Emeras left to obtain.")
        return
    end
    randomrarity = rand(totalrarities)
    raritylist.each_with_index do |rarity, i|
        if randomrarity < rarity
            randomrarity = i
            break
        else
            randomrarity -= rarity
        end
    end
    randomrarity = 4 if itemlist[4].length > 0 && randomrarity == 3 && rand(100) == 0
    randomitem = itemlist[randomrarity].sample()
    grantEmera(randomitem)
    #grantRandomEmera(customweight, true) if !recursion && hasEmera?(:INDIEPROOF)
end

def grantEmera(emera)
    itemname = EMERADICT[emera][:name]
    itemcolor = getEmeraColor(EMERADICT[emera][:rarity])
    if getLooplet.pbStoreEmera(emera)
        pbMessage("You got \\C[#{itemcolor}]#{itemname}\\C[0]!")
    end
end

def getEmeraWeights()
  return [
    8, #common
    5, #rare
    2, #super rare
    1, #secret rare
  ]
end

def getEmeraColor(rarity)
    raritycolors = {
        :STARTER => 7,
        :EVENT => 7,
        :COMMON => 7, #gray
        :UNCOMMON => 3, #green
        :RARE => 1, #blue
        :LEGENDARY => 6, #yellow
        :MYTHICAL => 2, #red
    }
    return 7 if !raritycolors.keys().include?(rarity)
    return raritycolors[rarity]
end

def hasEmera?(emera)
    return false if !getLooplet
    return true if getLooplet.emeravariables[:CHAOSEMERALD] == emera
    return getLooplet.pbHasEmera?(emera)
end

def getEmeras
    emeralist = [
        [ #common
        ],
        [ #uncommon
        ],
        [ #rare
        ],
        [ #legendary
        ],
        [ #mythical
        ],
    ]
    raritylist = [:COMMON, :UNCOMMON, :RARE, :LEGENDARY, :MYTHICAL]
    EMERADICT.each do |emera, values|
        rarity = values[:rarity]
        next if !raritylist.include?(rarity)
        next if getLooplet.obtainedemeras.include?(emera)
        next if $PokemonGlobal.towervalues.nil? && values[:towerexclusive]
        emeralist[raritylist.index(rarity)].push(emera)
    end
    return emeralist
end