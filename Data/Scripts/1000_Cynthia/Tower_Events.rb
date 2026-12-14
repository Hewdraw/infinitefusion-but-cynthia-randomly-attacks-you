TOWER_EVENTS = {
    :GAMECORNER => {
        :location => "Game Corner",
        :image => "BW035",
        :floorrequirement => 10,
    },
    :HOTSPRING => {
        :location => "Hot Spring",
        :image => "TORKOAL",
        :floorrequirement => 0,
    },
    :LUMINOUSSPRING => {
        :location => "Luminous",
        :location2 => "Spring",
        :image => "217_0",
        :floorrequirement => 0,
    },
    :MURKYFOREST => {
        :location => "Murky",
        :location2 => "Forest",
        :image => "ARMALDO",
        :floorrequirement => 0,
    },
    :EASTERNCAVE => {
        :location => "Eastern",
        :location2 => "Cave",
        :image => "ARMALDO",
        :floorrequirement => false,
    },
    :FREESHINY => {
        :location => "Free",
        :location2 => "Shiny!",
        :image => "303s",
        :floorrequirement => 0,
    },
    :HILLOFTHEANCIENTS => {
        :location => "Hill of the",
        :location2 => "Ancients",
        :image => "178_0",
        :floorrequirement => 0,
    },
    :ROUTE33 => {
        :location => "Route 33",
        :image => "berrytreeLIECHIBERRY",
        :floorrequirement => 0,
    },
    :ROUTE332 => {
        :location => "Route 33",
        :image => "berrytreeLIECHIBERRY",
        :floorrequirement => false,
    },
    :SECRETBAZAAR => {
        :location => "Secret",
        :location2 => "Bazaar",
        :image => "KIRLIA",
        :floorrequirement => 0,
    },
    :SHADROSS => {
        :location => "Pallet",
        :location2 => "Town",
        :image => "TheDarkSketon",
        :floorrequirement => 0,
    },
    :SINNOHUNDERGROUND => {
        :location => "Underground",
        :location2 => "Path",
        :image => "BW_rocksmash",
        :floorrequirement => 0,
    },
    :VIENFOREST => {
        :location => "Vien Forest",
        :image => "BW155",
        :floorrequirement => 0,
    },
    :VIENFOREST2 => {
        :location => "Vien Forest",
        :image => "BW155",
        :floorrequirement => false,
    },
    :WANDERINGTRADER => {
        :location => "Plains",
        :location2 => "Biome",
        :image => "Dipshit",
        :floorrequirement => 10,
    },
    :WISHCAVE => {
        :location => "Wish Cave",
        :image => "WishingStone",
        :floorrequirement => 0,
    },
}

def getUnknownEventList()
    list = []
    TOWER_EVENTS.each do |key, value|
        next if value[:floorrequirement] == false
        next unless value[:floorrequirement] <= $PokemonGlobal.towervalues[:floor]
        list.push(key)
    end
    return [:SHADROSS]
    return list
end

def towerPokemon()
    amount = 1
    amount += 1 if hasEmera?(:POKEDEX)
    for _ in 0...amount do
        if hasEmera?(:CATCHINGNET)
            mon = getTowerPokemon("Bug")
            pbAddPokemon(mon, getCurrentLevelCap())
        end
        optioncount = 3
        options = []
        while options.length < optioncount
            mon = getTowerPokemon()
            options.push(mon) if !options.include?(mon)
        end
        if hasEmera?(:CAPTURESTYLER)
            options.each do |mon|
                pbAddPokemon(mon, getCurrentLevelCap())
                $PokemonBag.pbStoreItem(:SINNOHCOIN) if hasEmera?(:ROTOMDEX)
            end
            next
        end
        namearray = []
        options.each do |pokemon|
            monname = PBSpecies.getName(pokemon)
            monname = "Alolan " + monname if pokemon.to_s[0...5] == "ALOLA"
            monname = "Galarian " + monname if pokemon.to_s[0...5] == "GALAR"
            monname = "Hisuian " + monname if pokemon.to_s[0...5] == "HISUI"
            monname = "Paldean " + monname if pokemon.to_s[0...6] == "PALDEA"
            monname += " F" if pokemon == :NIDORANfE
            monname += " M" if pokemon == :NIDORANmA
            monname += " Baile" if pokemon == :ORICORIO_1
            monname += " Pom-Pom" if pokemon == :ORICORIO_2
            monname += " Pa'u" if pokemon == :ORICORIO_3
            monname += " Sensu" if pokemon == :ORICORIO_3
            monname += " Combat Breed" if pokemon == :PALDEATAUROS
            monname += " Blaze Breed" if pokemon == :PALDEATAUROSFIRE
            monname += " Aqua Breed" if pokemon == :PALDEATAUROSWATER
            namearray.push(monname)
        end
        choice = Kernel.pbMessage("Pick one", namearray)
        pbAddPokemon(options[choice], getCurrentLevelCap())
        $PokemonBag.pbStoreItem(:SINNOHCOIN) if hasEmera?(:ROTOMDEX)
    end
end

def getUnknownEvent()
    if hasEmera?(:TELEPORTGEM)
        list = []
        defaulteventlist = getUnknownEventList()
        $PokemonGlobal.towervalues[:unknownlist].each do |event|
            next if defaulteventlist.include?(event)
            list.push(event)
        end
        return list.sample if list.length > 0
    end
    list = $PokemonGlobal.towervalues[:unknownlist]
    return list.sample
end

def resolveUnknownEvent(recursion = false)
    case $PokemonGlobal.towervalues[:activevariable]
    when :GAMECORNER
        Kernel.pbMessage("You approach one of the tables and the croupier offers you a special bet.") if !recursion
        choice = pbUnknownCommands(["Moves", "Ability", "Species"], ["Randomize the moves a Pokemon has.", "Randomize the ability a Pokemon has.", "Randomize the species a Pokemon is."])
        scene = PokemonParty_Scene.new
        screen = PokemonPartyScreen.new(scene,$Trainer.party)
        screen.pbStartScene(_INTL("Randomize which Pokémon?"),false)
        chosen = screen.pbChoosePokemon
        return resolveUnknownEvent(true) if chosen<0
        pkmn = $Trainer.party[chosen]
        case choice
        when 0
            movelist = []
            move_keys = GameData::Move::DATA.keys
            1000.times do
                move_id = move_keys.sample
                move_data = GameData::Move.get(move_id)
                next if [:STRUGGLE, :FAKEMOVE].include?(move_data.id)
                movelist.push(Pokemon::Move.new(move_id))
                break if movelist.length >= 4
            end
            pkmn.moves = movelist
            pbMessage(_INTL("{1} changed moves!", pkmn.name))
        when 1
            ability_keys = GameData::Ability::DATA.keys
            ability_id = ability_keys.sample
            pkmn.ability = ability_id
            pbMessage(_INTL("{1} changed ability!", pkmn.name))
        when 2
            if pkmn.isFusion?
                species_id = "B#{rand(NB_POKEMON)+1}H#{rand(NB_POKEMON)+1}".to_sym
            else
                species_id = GameData::Species.get(rand(NB_POKEMON)+1).species
            end
            transForm(pkmn, species_id)
        end
        screen.pbEndScene
    when :HOTSPRING
        Kernel.pbMessage("You encounter a Torkoal heating up a spring.")
        choice = pbUnknownCommands(["Soak in the water.", "Splash the Torkoal with water.", "Gather herbs nearby."], ["You could probably rest up.", "Are you sure you want to anger it?", "You think you spot some Revival Herbs and Energy Roots."])
        case choice
        when 0
            $Trainer.party.each do |pkmn|
                pkmn.heal
            end
            Kernel.pbMessage("Your Pokemon heal from the rest.")
        when 1
            Kernel.pbMessage("Torkoal attacks.")
            return if !pbLegendaryBattle("Torkoal", true)
        when 2
            pbItemBall(:REVIVALHERB, rand(3) + 2)
            pbItemBall(:ENERGYROOT, rand(3) + 2)
            Kernel.pbMessage("The Torkoal left while you gathered herbs.")
        end
    when :LUMINOUSSPRING
        Kernel.pbMessage("You encounter a spring radiating a bright light.") if !recursion
        Kernel.pbMessage("An Ursaring is standing at the edge staring at the spring.") if !recursion
        choice = pbUnknownCommands(["Have a Pokemon enter the spring.", "Attack the Ursaring."], ["A powerful energy comes from the spring", "It doesn't appear to be paying attention to you."])
        case choice
        when 0
            scene = PokemonParty_Scene.new
            screen = PokemonPartyScreen.new(scene,$Trainer.party)
            screen.pbStartScene(_INTL("Teach which Pokémon?"),false)
            evolved = false
            loop do
                chosen = screen.pbChoosePokemon
                break if chosen<0
                pokemon = $Trainer.party[chosen]
                evolutions = getEvolvedSpecies(pokemon)
                forcedevolutions = []
                if evolutions.empty?
                    forcedevolutions = [[pokemon.species, nil, :MISTSTONE]]
                else
                    evolutions.each do |evolution|
                        forcedevolutions.push(evolution) if evolution[2] == :MISTSTONE
                    end
                end
                evolutions = forcedevolutions if !forcedevolutions.empty?
                newspecies = evolutions[rand(evolutions.length - 1)][0]
                next false if newspecies == nil
                next false if newspecies == :OMNIMON && pokemon.species != :OMNIMON
                hasforcedevolution = pokemon.ability == :FORCEDEVOLUTION
                evo = PokemonEvolutionScene.new
                evo.pbStartScreen(pokemon, newspecies)
                evo.pbEvolution
                evo.pbEndScreen
                if !forcedevolutions.empty?
                    pokemon.ability = :FORCEDEVOLUTION
                    pokemon.ability = :FORCEDEVOLUTIONPLUS if hasforcedevolution
                    pokemon.calc_stats
                    pokemon.miststone = true
                end
                evolved = true
                break
            end
            screen.pbEndScene
            return resolveUnknownEvent(true) if !evolved
        when 1
            Kernel.pbMessage("The Ursaring is caught by surprise and falls into the spring.")
            Kernel.pbMessage("After a moment an angry Ursaluna jumps out at you.")
            return if !pbLegendaryBattle("Ursaluna", true)
        end
    when :ROUTE33
        Kernel.pbMessage("You spot a nut tree next to the road.") if !recursion
        helptext = ["A large variety of nuts can be seen haning on the tree.", "You think you see something moving in the foliage.", "It will surely grow bigger. Requires a Mystic Water."]
        helptext[2] = "It will surely grow bigger. \\C[2]Requires a Mystic Water." if $PokemonBag.pbQuantity(:MYSTICWATER) == 0
        choice = pbUnknownCommands(["Gather some Nuts.", "Shake the tree.", "Water the tree."], helptext)
        case choice
        when 0
            berrylist = [:CHERIBERRY, :CHESTOBERRY, :PECHABERRY, :RAWSTBERRY, :ASPEARBERRY, :LEPPABERRY, :ORANBERRY, :PERSIMBERRY, :LUMBERRY, :SITRUSBERRY, :FIGYBERRY, :WIKIBERRY, :MAGOBERRY, :AGUAVBERRY, :IAPAPABERRY, :OCCABERRY, :PASSHOBERRY, :WACANBERRY, :RINDOBERRY, :YACHEBERRY, :CHOPLEBERRY, :KEBIABERRY, :SHUCABERRY, :COBABERRY, :PAYAPABERRY, :TANGABERRY, :CHARTIBERRY, :KASIBBERRY, :HABANBERRY, :COLBURBERRY, :BABIRIBERRY, :CHILANBERRY, :LIECHIBERRY, :GANLONBERRY, :SALACBERRY, :PETAYABERRY, :APICOTBERRY, :LANSATBERRY, :STARFBERRY, :ENIGMABERRY, :MICLEBERRY, :CUSTAPBERRY, :JABOCABERRY, :ROWAPBERRY, :SITRUSPAW, :BERSERKBERRY, :BANANA]
            berryamount = rand(10) + 6
            for i in 1..berryamount
                pbItemBall(berrylist.sample)
            end
            if !hasEmera?(:STUNSEED) && rand(69) == 0
                if getLooplet.pbStoreEmera(:STUNSEED)
                    pbMessage("You got \\C[7]Stun Seed\\C[0]!")
                end
            end
        when 1
            Kernel.pbMessage("An angry Heracross flies out of the tree.")
            return if !pbLegendaryBattle("Heracross", true)
        when 2
            if $PokemonBag.pbQuantity(:MYSTICWATER) == 0
                Kernel.pbMessage("You don't have a Mystic Water.")
                return resolveUnknownEvent(true)
            end
            $PokemonBag.pbDeleteItem(:MYSTICWATER, 1)
            Kernel.pbMessage("The tree looks happy.")
            $PokemonGlobal.towervalues[:unknownlist].push(:ROUTE332)
        end
    when :ROUTE332
        Kernel.pbMessage("You find yourself in a familiar place near a massive nut tree next to the road.")
        Kernel.pbMessage("A Heracross jumps out of the tree looking happy to see you.")
        Kernel.pbMessage("It Guides you to a pile of Berries and seems to want to join you.")
        Kernel.pbMessage("You gained 5 of every nut.")
        berrylist = [:CHERIBERRY, :CHESTOBERRY, :PECHABERRY, :RAWSTBERRY, :ASPEARBERRY, :LEPPABERRY, :ORANBERRY, :PERSIMBERRY, :LUMBERRY, :SITRUSBERRY, :FIGYBERRY, :WIKIBERRY, :MAGOBERRY, :AGUAVBERRY, :IAPAPABERRY, :OCCABERRY, :PASSHOBERRY, :WACANBERRY, :RINDOBERRY, :YACHEBERRY, :CHOPLEBERRY, :KEBIABERRY, :SHUCABERRY, :COBABERRY, :PAYAPABERRY, :TANGABERRY, :CHARTIBERRY, :KASIBBERRY, :HABANBERRY, :COLBURBERRY, :BABIRIBERRY, :CHILANBERRY, :LIECHIBERRY, :GANLONBERRY, :SALACBERRY, :PETAYABERRY, :APICOTBERRY, :LANSATBERRY, :STARFBERRY, :ENIGMABERRY, :MICLEBERRY, :CUSTAPBERRY, :JABOCABERRY, :ROWAPBERRY, :SITRUSPAW, :BERSERKBERRY, :BANANA]
        berrylist.each do |berry|
            $PokemonBag.pbStoreItem(berry, 5)
        end
        pbObtainAlpha("Heracross")
    when :MURKYFOREST #todo wigglytuff interaction maybe?
        Kernel.pbMessage("Once you venture deep inside the forest an Armaldo comes out of a cave and poses aggresively at you") if !recursion
        choice = pbUnknownCommands(["Fight.", "Talk.", "Flee."], ["Defend yourself.", "Perhaps you can talk your way out of this.", "Run away to live another day."])
        case choice
        when 0
            return if !pbLegendaryBattle("Armaldo", true)
        when 1
            Kernel.pbMessage("You eventually manage to calm him down and he brings you inside the cave.")
            Kernel.pbMessage("He shows you a treasure map to Eastern Cave that he's planning to explore and invites you to come along.")
            Kernel.pbMessage("You agree to meet him later at the entrance to Eastern Cave.")
            $PokemonGlobal.towervalues[:unknownlist].push(:EASTERNCAVE)
        when 2
            Kernel.pbMessage("You manage to run back to a nearby town.")
            Kernel.pbMessage("Walking around for a bit you spot a wanted poster with an Armaldo on it.")
            Kernel.pbMessage("After supplying information on Armaldo's Location you've been given a small reward.")
            pbReceiveItem(:GOLDRIBBON)
        end
    when :EASTERNCAVE
        Kernel.pbMessage("You explore Eastern Cave with Armaldo.")
        Kernel.pbMessage("Near the end of it you both fall into a pit.")
        Kernel.pbMessage("It's a monster house!")
        pbRegisterPartner(:ALPHA_POKEMON, "Armaldo")
        $PokemonGlobal.nextBattleBGM = "VSMonsterHouse"
        result = pbTrainerBattle(:MONSTERHOUSE, "Monster House!")
        pbDeregisterPartner()
        return if !result
        Kernel.pbMessage("Eventually you reach the end of the dungeon and find a treasure chest.")
        getLooplet.pbStoreEmera(:DEFENDGLOBE)
        pbMessage("You got Defend Globe!")
        pbObtainAlpha("Armaldo") if Kernel.pbMessage("Hey! Armaldo wants to join your team! Will you accept Armaldo as a member?", ["Yes", "No"]) == 0
    when :FREESHINY
        Kernel.pbMessage("Free Shiny!")
        randompokemon = :MAWILE
        while [:MAWILE, :BELDUM].include?(randompokemon)
            randompokemon = getTowerPokemon()
        end
        choice = pbUnknownCommands(["Mawile", "Beldum", "#{GameData::Species.get(randompokemon).name}"], ["Nice, a Mawile!", "Ok i guess you don't have to take the Mawile.", "But i will judge you for it."])
        case choice
        when 0
            pbAddPokemon(:MAWILE, getCurrentLevelCap())
        when 1
            pbAddPokemon(:BELDUM, getCurrentLevelCap())
        when 2
            pbAddPokemon(randompokemon, getCurrentLevelCap(), true, false, nil, {:shiny=>true})
        end
    when :HILLOFTHEANCIENTS
        Kernel.pbMessage("A Xatu is watching the sunset.") if !recursion
        Kernel.pbMessage("As you approach he turns around and offers you help.") if !recursion
        choice = pbUnknownCommands(["Future Sight", "Stored Power", "Teleport"], ["He guides the way to help you find a Legendary you're looking for.", "Opens a Box to help you obtain items.", "Creates a Teleport Gem to help you out in navigating Temporal Tower."])
        case choice
        when 0
            if $PokemonGlobal.towervalues[:legendarylist].length <= 2
                Kernel.pbMessage("There are not enough Legendaries left for Xatu to guide you to.")
                return resolveUnknownEvent(true)
            end
            legendarylist = []
            while legendarylist.length < 3
                legendary = $PokemonGlobal.towervalues[:legendarylist].sample
                legendarylist.push(legendary) if !legendarylist.include?(legendary)
            end
            choice = Kernel.pbMessage("Which Legendary would you like to see next?", legendarylist)
            $PokemonGlobal.towervalues[:eventvariables][:nextlegendary] = legendarylist[choice]
        when 1
            enderChest()
        when 2
            getLooplet.pbStoreEmera(:TELEPORTGEM)
            pbMessage("You got Teleport Gem!")
        end
    when :SECRETBAZAAR
        Kernel.pbMessage("You find a hidden staircase into a secret bazaar.") if !recursion
        Kernel.pbMessage("4 Pokemon are offering you their service before you leave.") if !recursion
        choice = pbUnknownCommands(["Mime Jr.", "Swalot", "Shedinja", "Lickilicky"], ["Heal your party.", "Gain random items.", "Obtain an Escape Orb.", "Clean anything Sticky that you have."])
        case choice
        when 0
            Kernel.pbMessage("Mime Jr. uses Heal Pulse.")
            $Trainer.party.each do |pkmn|
                pkmn.heal
            end
            Kernel.pbMessage("Your Pokemon are fully healed.")
        when 1
            enderChest()
        when 2
            pbReceiveItem(:ESCAPEORB)
        when 3
            didsomething = false
            if hasEmera?(:STICKYKEY)
                getLooplet.pbRemoveEmera(:STICKYKEY)
                getLooplet.pbStoreEmera(:KEY)
                Kernel.pbMessage("Your Sticky Key is now clean.")
                didsomething = true
            end
            stickybarbs = $PokemonBag.pbQuantity(:STICKYBARB)
            if stickybarbs > 0 && $PokemonBag.pbDeleteItem(:STICKYBARB, stickybarbs)
                $PokemonBag.pbStoreItem(:BARB, stickybarbs)
                Kernel.pbMessage("Your Sticky Barbs are now clean.")
                didsomething = true
            end
            $Trainer.party.each do |pkmn|
                if pkmn.hasAbility?(:STICKYHOLD)
                    pkmn.ability = :HOLD
                    Kernel.pbMessage("Your #{pkmn.name}'s Sticky Hold is now clean.")
                    didsomething = true
                end
                pkmn.moves.each_with_index do |move, i|
                    next unless move.id == :STICKYWEB
                    pkmn.moves[i] = Pokemon::Move.new(:WEB)
                    Kernel.pbMessage("Your #{pkmn.name}'s Sticky Web is now clean.")
                    didsomething = true
                end
            end
            if !didsomething
                Kernel.pbMessage("There is nothing to clean.")
                return resolveUnknownEvent(true)
            end
        end
    when :SINNOHUNDERGROUND
        pbBGMPlay("Mining")
        pbMiningGame
        pbBGMPlay($PokemonGlobal.towervalues[:activebgm])
    when :SHADROSS
        Kernel.pbMessage("You come across a purple skeleton.")
        Kernel.pbMessage("What will you try to get from them?")
        helptext = ["Spend Sinnoh Coins to buy items.","Perhaps you can get a discount later. Costs 10 Sinnoh Coins.", "DOOM?", "See some \"Old Sprites\" VERY \"up close\" and VERY \"personal\"."]
        helptext[1] = "Perhaps you can get a discount later. Costs \\C[2]10 Sinnoh Coins\\C[0]." if $PokemonBag.pbQuantity(:SINNOHCOIN) < 10
        helptext[3] = "Your Knife flashes from the looplet." if hasEmera?(:KNIFE)
        choice = pbUnknownCommands(["Their wares", "Shop Membership", "DOOM!", "Concept Art"], helptext)
        case choice
        when 0
            Undertale()
            return if !$PokemonGlobal.towervalues
        when 1
            if $PokemonBag.pbQuantity(:SINNOHCOIN) < 10
                Kernel.pbMessage("You don't have enough Sinnoh Coins.")
                return resolveUnknownEvent(true)
            end
            $PokemonBag.pbDeleteItem(:SINNOHCOIN, 10)
            getLooplet.pbStoreEmera(:VIPCARD)
            Kernel.pbMessage("You got VIP Card.")
        when 2
            pbReceiveItem(:TM123)
        when 3
            $PokemonGlobal.nextBattleBGM = "VSGennedShadross" 
            return if !pbTrainerBattle(:Skeleton_Dev, "Shadross", nil, false, 6, false, 1, nil, :DarkSkeleton_Dev)
            pbReceiveItem(:ROSEGLASSES)
        end
    when :VIENFOREST
        Kernel.pbMessage("A dying tree is blocking your path on the mountains.") if !recursion
        helptext = ["Surely nothing will care about it.", "It might be quite the trek.", "Help out the wildlife in the area. Requires a Miracle Seed."]
        helptext[2] = "Help out the wildlife in the area. \\C[2]Requires a Miracle Seed." if $PokemonBag.pbQuantity(:MIRACLESEED) == 0
        choice = pbUnknownCommands(["Cut it down.", "Find a different Path.", "Plant a new tree next to it."], helptext)
        case choice
        when 0
            Kernel.pbMessage("As you move to cut it down the tree rises from the ground to reveal a torterra below you.")
            return if !pbLegendaryBattle("Torterra", true)
        when 1
            Kernel.pbMessage("You come across a Rock Statue emanating a strange power inside a cave.")
            #todo something when player has regirock
            hasgarchomp = false
            $Trainer.party.each do |pokemon|
                next unless pokemon.isFusionOf(:GARCHOMP)
                hasgarchomp = pokemon
            end
            if hasgarchomp
                Kernel.pbMessage("Your #{hasgarchomp.name} jumps out and crushes the statue.")
                Kernel.pbMessage("Regirock awakens.")
                return if !pbLegendaryBattle("Regirock")
            else
                Kernel.pbMessage("You try to crush it but seem unable to.")
                Kernel.pbMessage("You gather some of the rocks laying around before leaving the cave.")
                itemlist = [:HARDSTONE, :SMOOTHROCK, :ROCKGEM, :OVALSTONE]
                itemlist.each do |item|
                    pbItemBall(item)
                end
            end
        when 2
            if $PokemonBag.pbQuantity(:MIRACLESEED) == 0
                Kernel.pbMessage("You don't have a Miracle Seed.")
                return resolveUnknownEvent(true)
            end
            $PokemonBag.pbDeleteItem(:MIRACLESEED, 1)
            Kernel.pbMessage("The dying tree disappears as a new one sprouts. How peculiar.")
            $PokemonGlobal.towervalues[:unknownlist].push(:VIENFOREST2)
        end
    when :VIENFOREST2
        Kernel.pbMessage("You find yourself in a familiar place with a grown up tree blocking your path on the mountains.")
        Kernel.pbMessage("Suddenly a Torterra rises from the ground below you looking happy to see you.")
        pbObtainAlpha("Torterra")
        Kernel.pbMessage("It presents you with a rock it picked up.")
        pbReceiveItem(:ROCKIUMZPLUS)
    when :WANDERINGTRADER
        Kernel.pbMessage("A Wandering Trader spawns next to you.")
        commonemera = getLooplet.pbRandomEmera(:COMMON)
        traderuncommonemera = getEmeras[1].sample
        uncommonemera = getLooplet.pbRandomEmera(:UNCOMMON)
        traderrareemera = getEmeras[2].sample
        rareemera = getLooplet.pbRandomEmera(:RARE)
        traderlegendaryemera = getEmeras[3].sample
        commandtext = []
        helptext = []
        trades = []
        if commonemera && traderuncommonemera
            commandtext.push("Trade")
            helptext.push(_INTL("Your \\C[7]{1}\\C[0] for a \\C[3]{2}\\C[0].", EMERADICT[commonemera][:name], EMERADICT[traderuncommonemera][:name]))
            trades.push(:UNCOMMON)
        end
        if uncommonemera && traderrareemera
            commandtext.push("Trade")
            helptext.push(_INTL("Your \\C[3]{1}\\C[0] for a \\C[1]{2}\\C[0].", EMERADICT[uncommonemera][:name], EMERADICT[traderrareemera][:name]))
            trades.push(:RARE)
        end
        if rareemera && traderlegendaryemera
            commandtext.push("Trade")
            helptext.push(_INTL("Your \\C[1]{1}\\C[0] for a \\C[6]{2}\\C[0].", EMERADICT[rareemera][:name], EMERADICT[traderlegendaryemera][:name]))
            trades.push(:LEGENDARY)
        end
        Kernel.pbMessage("Unfortunately you have nothing to trade him.") if commandtext.length == 0
        commandtext.push("Kill Him")
        helptext.push("I think he trampled one of your crops.")
        trades.push(:COMMON)
        choice = pbUnknownCommands(commandtext, helptext)
        itemcolor = getEnderChestRarityColors()[(choice+1) % 4]
        case trades[choice]
        when :UNCOMMON
            getLooplet.pbRemoveEmera(commonemera)
            getLooplet.pbStoreEmera(traderuncommonemera)
            itemname = EMERADICT[traderuncommonemera][:name]
            pbMessage("You got \\C[#{itemcolor}]#{itemname}\\C[0]!")
        when :RARE
            getLooplet.pbRemoveEmera(uncommonemera)
            getLooplet.pbStoreEmera(traderrareemera)
            itemname = EMERADICT[traderrareemera][:name]
            pbMessage("You got \\C[#{itemcolor}]#{itemname}\\C[0]!")
        when :LEGENDARY
            getLooplet.pbRemoveEmera(rareemera)
            getLooplet.pbStoreEmera(traderlegendaryemera)
            itemname = EMERADICT[traderlegendaryemera][:name]
            pbMessage("You got \\C[#{itemcolor}]#{itemname}\\C[0]!")
        when :COMMON
            return if !pbLegendaryBattle("Wandering Trader")
            Kernel.pbMessage("He dropped an Emera!")
            grantRandomEmera([1,0,0,0])
        end
    when :WARDEN
        Kernel.pbMessage("A Warden crawls out of the ground.")
        return if !pbLegendaryBattle("Warden")
    when :WISHCAVE
        Kernel.pbMessage("A Wishing Stone appears before you.")
        if !$PokemonGlobal.towervalues[:legendarylist].include?("Jirachi")
            Kernel.pbMessage("Your Jirachi wakes up from its slumber.")
            towerPokemon()
            grantRandomEmera()
            pbItemBall(:SINNOHCOIN, 11)
            enderChest()
        else
            choice = Kernel.pbMessage("What do you wish for?", ["Money", "Items", "Friends", "Power", "Fight"])
            case choice
            when 0
                pbItemBall(:SINNOHCOIN, 33)
            when 1
                enderChest()
                enderChest()
                enderChest()
            when 2
                towerPokemon()
                towerPokemon()
                towerPokemon()
            when 3
                grantRandomEmera([0,5,2,1])
            when 4
                $PokemonGlobal.nextBattleBGM = "VSJirachi"
                return if !pbLegendaryBattle("Jirachi")
                $PokemonGlobal.towervalues[:legendarylist].delete_if {|i| i == "Jirachi"}
            end
        end
    end
    $PokemonGlobal.towervalues[:unknownlist].delete_if {|i| i == $PokemonGlobal.towervalues[:activevariable]}
    $PokemonGlobal.towervalues[:unknownlist] = getUnknownEventList() if $PokemonGlobal.towervalues[:unknownlist].length == 0
    Kernel.pbMessage("You find yourself back in the Temporal Tower after that.")
end

def pbObtainAlpha(species)
    trainer = pbLoadTrainer(:ALPHA_POKEMON, species)
    pokemon = trainer.party[0]
    pokemon.ev = {}
    GameData::Stat.each_main do |s|
        if s.id == :HP
            pokemon.ev[s.id] = 252
        end
        pokemon.ev[s.id] = 0
    end
    pokemon.raid = nil
    pokemon.hpbars = nil
    pokemon.level = getCurrentLevelCap()
    pbAddPokemon(pokemon)
end

def pbUnknownCommands(commands, help)
    msgwin = pbCreateMessageWindow(nil)
    oldlbl = msgwin.letterbyletter
    msgwin.letterbyletter = false
    help.each do |text|
        isDarkSkin = isDarkWindowskin(msgwin.windowskin)
        text.gsub!(/\\[Cc]\[([0-9]+)\]/) {
        m = $1.to_i
        next getSkinColor(msgwin.windowskin, m, isDarkSkin)
        }
    end
    cmdwindow = Window_CommandPokemonEx.new(commands)
    cmdwindow.z = 99999
    cmdwindow.visible = true
    cmdwindow.resizeToFit(cmdwindow.commands)
    pbPositionNearMsgWindow(cmdwindow, msgwin, :right)
    cmdwindow.index = 0
    command = 0
    msgwin.text = help[cmdwindow.index]
    msgwin.width = msgwin.width
    loop do
      Graphics.update
      Input.update
      oldindex = cmdwindow.index
      cmdwindow.update
      if oldindex != cmdwindow.index
        msgwin.text = help[cmdwindow.index]
      end
      msgwin.update
      yield if block_given?
      if Input.trigger?(Input::USE)
        command = cmdwindow.index
        break
      end
      pbUpdateSceneMap
    end
    ret = command
    cmdwindow.dispose
    Input.update
    msgwin.letterbyletter = oldlbl
    msgwin.dispose
    return ret
end