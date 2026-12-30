def setupTower()
    PokemonSelection.saveParty
    $PokemonBag.saveBagAndClear()
    $Trainer.party=[]
    $PokemonGlobal.towervalues = {
        :seed => Random.new_seed,
        :floor => 0,
        :badges => 0,
        :pokemonstorage => $PokemonStorage,
        :looplet => PokemonLooplet.new,
        :cynthiachance => 0,
        :maxcynthiachance => 10,
        :hatsunemikuchance => -10000,
        :maxmikuchance => 10,
        :ladder1 => nil,
        :ladder2 => nil,
        :ladder3 => nil,
        :activeevent => "Pokemon",
        :activevariable => nil,
        :legendarylist => ["Articuno", "Celebi", "Diancie", "Entei", "Genesect", "Ho-Gia", "Jirachi", "Kyurem", "Latias", "Meloetta", "Mew", "Moltres", "Ogerpon", "Regirock", "Reshirom", "Rotom1", "Suikou", "Zapdos"],
        :unknownlist => [],
        :eventvariables => {
            :unknownrooms => 0
        },
        :money => $Trainer.money,
        :triplefusions => $PokemonGlobal.triplefusions,
        :escapeorb => false,
        :partner => $PokemonGlobal.partner,
        :activebgm => "TemporalTower",
    }
    $PokemonStorage = PokemonStorage.new
    $PokemonGlobal.towervalues[:unknownlist] = getUnknownEventList()
    $PokemonGlobal.partner = nil
    $Trainer.money = 0
    $PokemonGlobal.triplefusions = []

    selectTrainerClass()

    starters = [getTowerPokemon("Starter")]
    while starters.length < 3
        mon = getTowerPokemon()
        starters.push(mon) if !starters.include?(mon)
    end
    starters.each do |pokemon|
        pbAddPokemon(pokemon, getCurrentLevelCap())
    end
    starteritems = [:DIGIVICE, :PREMIERSPLICERS, :INFINITEREVERSERS, :TRIPLESPLICER, :MYTHICALCANDY, :SHINYCHARM, :UNLIMITEDLOOPLET, :RECIPEBOOK, :NERUPHONE, :MOVEDELETER]
    starteritems.each do |item|
        $PokemonBag.pbStoreItem(item)
    end
end

TOWERREWARDS = {
    :BROCK => {
        :name => "Brock",
        :floor => 10,
        :once => true,
        :emerarestriction => [8,0,0,0]
    },
    :MISTY => {
        :name => "Misty",
        :floor => 20,
        :once => true,
        :emerarestriction => [8,5,0,0]
    },
    :SURGE => {
        :name => "Surge",
        :floor => 30,
        :once => true,
        :emerarestriction => [8,5,2,0]
    },
    :ERIKA => {
        :name => "Erika",
        :floor => 40,
        :once => true,
    },
    :SABRINA => {
        :name => "Sabrina",
        :floor => 50,
        :once => true,
    },
    :KOGA => {
        :name => "Koga",
        :floor => 60,
        :once => true,
    },
    :BLAINE => {
        :name => "Blaine",
        :floor => 70,
        :once => true,
    },
    :GIOVANNI => {
        :name => "Giovanni",
        :floor => 80,
        :once => true,
    },
    :LORELEI => {
        :name => "Lorelei",
        :floor => 82,
        :once => true,
    },
    :BRUNO => {
        :name => "Bruno",
        :floor => 84,
        :once => true,
    },
    :AGATHA => {
        :name => "Agatha",
        :floor => 86,
        :once => true,
    },
    :LANCE => {
        :name => "Lance",
        :floor => 88,
        :once => true,
    },
    :BLUE => {
        :name => "your Rival",
        :floor => 90,
        :once => true,
    },
    :HEWDRAW1 => {
        :name => "Hewdraw",
        :floor => 100,
        :once => false,
        :amount => 3
    },
}

def resetTower()
    floor = $PokemonGlobal.towervalues[:floor]
    floor += 1 if $PokemonGlobal.towervalues[:activeevent].nil?
    trainerclass = $PokemonGlobal.towervalues[:trainerclass]
    $Trainer.money = $PokemonGlobal.towervalues[:money]
    $PokemonGlobal.triplefusions = $PokemonGlobal.towervalues[:triplefusions]
    $PokemonStorage = $PokemonGlobal.towervalues[:pokemonstorage] if $PokemonGlobal.towervalues[:pokemonstorage]
    $PokemonGlobal.partner = $PokemonGlobal.towervalues[:partner] if $PokemonGlobal.towervalues[:partner]
    srand $PokemonGlobal.towervalues[:seed]
    $PokemonGlobal.towervalues = nil
    $PokemonBag.restoreBag()
    PokemonSelection.restore
    pbMapInterpreter.pbSetSelfSwitch(2, "A", false, 21)
    pbMapInterpreter.pbSetSelfSwitch(14, "A", false, 21)
    pbMapInterpreter.pbSetSelfSwitch(2, "A", false, 32)
    highestfloor = $PokemonGlobal.highestfloor || 0
    TOWERREWARDS.each do |key, values|
        break if floor <= values[:floor]
        next if highestfloor > values[:floor] && values[:once]
        string = "For beating #{values[:name]} on floor #{values[:floor]} "
        string += "for the first time " if values[:once]
        amount = values[:amount] || 1
        string += "you obtained #{amount} Emera!"
        Kernel.pbMessage(string)
        for _ in 1..amount
            grantRandomEmera(values[:emerarestriction])
        end
    end
    $PokemonGlobal.classesbeaten = [] if $PokemonGlobal.classesbeaten.nil?
    if floor == 200 && !$PokemonGlobal.classesbeaten.include?(trainerclass)
        $PokemonGlobal.classesbeaten.push(trainerclass)
        Kernel.pbMessage("For beating a run with the #{TRAINERCLASSDICT[trainerclass][:name]} Class for the first time you obtained its Emera!")
        grantEmera(TRAINERCLASSDICT[trainerclass][:emera])
    end
    $PokemonGlobal.highestfloor = [floor, highestfloor].max
    srand
end

def quicksaveTower()
    floor = $PokemonGlobal.towervalues[:floor]
    floor += 1 if $PokemonGlobal.towervalues[:activeevent].nil?
    $PokemonGlobal.towerquicksave = $PokemonGlobal.towervalues
    $PokemonGlobal.towerquicksave[:extrainfo] = {
        :money => $Trainer.money,
        :triplefusions => $PokemonGlobal.triplefusions,
        :pokemonstorage => $PokemonStorage,
        :bag => $PokemonBag.pockets.map(&:dup),
        :party => $Trainer.party,
    }
    $Trainer.money = $PokemonGlobal.towervalues[:money]
    $PokemonGlobal.triplefusions = $PokemonGlobal.towervalues[:triplefusions]
    $PokemonStorage = $PokemonGlobal.towervalues[:pokemonstorage] if $PokemonGlobal.towervalues[:pokemonstorage]
    $PokemonGlobal.partner = $PokemonGlobal.towervalues[:partner] if $PokemonGlobal.towervalues[:partner]
    srand $PokemonGlobal.towervalues[:seed]
    $PokemonGlobal.towervalues = nil
    $PokemonBag.restoreBag()
    PokemonSelection.restore
    pbMapInterpreter.pbSetSelfSwitch(2, "A", false, 32)
    highestfloor = $PokemonGlobal.highestfloor || 0
    TOWERREWARDS.each do |key, values|
        break if floor <= values[:floor]
        next if highestfloor > values[:floor] && values[:once]
        string = "For beating #{values[:name]} on floor #{values[:floor]} "
        string += "for the first time " if values[:once]
        amount = values[:amount] || 1
        string += "you obtained #{amount} Emera!"
        Kernel.pbMessage(string)
        for _ in 1..amount
            grantRandomEmera(values[:emerarestriction])
        end
    end
    $PokemonGlobal.highestfloor = [floor, highestfloor].max
    srand
end

def continueTower()
    PokemonSelection.saveParty
    $PokemonBag.saveBagAndClear()
    $Trainer.party=[]
    $PokemonGlobal.towervalues = $PokemonGlobal.towerquicksave
    $PokemonGlobal.towervalues[:money] = $Trainer.money
    $PokemonGlobal.towervalues[:triplefusions] = $PokemonGlobal.triplefusions
    $PokemonGlobal.towervalues[:partner] = $PokemonGlobal.partner
    $PokemonBag.pockets = $PokemonGlobal.towervalues[:extrainfo][:bag]
    $Trainer.money = $PokemonGlobal.towervalues[:extrainfo][:money]
    $PokemonGlobal.triplefusions = $PokemonGlobal.towervalues[:extrainfo][:triplefusions]
    $PokemonStorage = $PokemonGlobal.towervalues[:extrainfo][:pokemonstorage]
    $Trainer.party = $PokemonGlobal.towervalues[:extrainfo][:party]
    $PokemonGlobal.partner = nil
    pbMapInterpreter.pbSetSelfSwitch(2, "A", true, 32)
    transferPlayer(21, 10, 19)
    if $PokemonGlobal.towervalues[:activeevent]
        pbSetGraphic(1, getFloorGraphic($PokemonGlobal.towervalues[:activeevent]), 21)
    else
        pbSetGraphic(1, "", 21)
        if !$PokemonGlobal.towervalues[:ladder1].nil?
            pbSetGraphic(4, getFloorGraphic($PokemonGlobal.towervalues[:ladder1]), 21)
            pbSetGraphic(6, getFloorGraphic($PokemonGlobal.towervalues[:ladder1]), 21)
        end
        if !$PokemonGlobal.towervalues[:ladder2].nil?
            pbSetGraphic(7, getFloorGraphic($PokemonGlobal.towervalues[:ladder2]), 21)
            pbSetGraphic(9, getFloorGraphic($PokemonGlobal.towervalues[:ladder2]), 21)
        end
        if !$PokemonGlobal.towervalues[:ladder3].nil?
            pbSetGraphic(10, getFloorGraphic($PokemonGlobal.towervalues[:ladder3]), 21)
            pbSetGraphic(12, getFloorGraphic($PokemonGlobal.towervalues[:ladder3]), 21)
        end
    end
    if $PokemonGlobal.towervalues[:activeevent] == "Tutor"
        setDialogIconOn(1)
    else
        setDialogIconOff(1)
    end
    $PokemonGlobal.towerquicksave = nil
end

def leaveTower()
    return true if $PokemonGlobal.towerlocation.nil?
    transferPlayer(*$PokemonGlobal.towerlocation)
    $PokemonGlobal.towerlocation = nil
    return false
end

def getTowerPokemon(filter=nil)
    list = []
    legallist = []
    legallist.push(:AGUMON, :GABUMON, :PALMON, :PATAMON, :DEMIDEVIMON)
    legallist.push(:ALOLARATTATA, :ALOLASANDSHREW, :ALOLAVULPIX, :ALOLADIGLETT, :ALOLAMEOWTH, :GALARMEOWTH, :HISUIGROWLITHE, :GALARPONYTA, :GALARSLOWPOKE, :GALARFARFETCHD, :ALOLAGRIMER, :HISUIVOLTORB, :PALDEAWOOPER, :HISUIQWILFISH, :HISUISNEASEL, :GALARCORSOLA, :GALARZIGZAGOON, :GALARYAMASK, :HISUIZORUA, :GALARSTUNFISK)
    legallist.push(:MISSINGNO)
    legallist.push(:GREATTUSK, :SCREAMTAIL, :FLUTTERMANE, :SLITHERWING, :SANDYSHOCKS, :ROARINGMOON, :IRONTREADS, :IRONBUNDLE, :IRONJUGULIS, :IRONMOTH, :IRONTHORNS, :IRONVALIANT, :IRONHARVESTER, :IRONHANDS, :IRONHARVESTER, :MACHINEDRAMON, :ALPHAMON) if $PokemonGlobal.towervalues[:floor] >= 30
    [:GIMMIGHOUL, :GIMMIGHOULROAMING].each do |value|
        next if rand(2) != 0
        legallist.push(value)
    end
    [:TRIPLE_KANTO1, :TRIPLE_JOHTO1, :TRIPLE_HOENN1, :TRIPLE_SINNOH1, :TRIPLE_KALOS1, :PALDEATAUROS, :PALDEATAUROSFIRE, :PALDEATAUROSWATER].each do |value|
        next if rand(3) != 0
        legallist.push(value)
    end
    GameData::Species.each do |data|
        next if data.get_previous_species != data.species
        next if [:MINIOR_C, :MELOETTA_P, :U_NECROZMA, :CASTFORM_SUNNY, :CASTFORM_RAINY, :CASTFORMSNOWY].include?(data.species)
        next if [:ORICORIO_1, :ORICORIO_2, :ORICORIO_3, :ORICORIO_4].include?(data.species) && rand(4) != 0 #randomly enable oricorio form, averages out
        next if [:ARTICUNO, :ZAPDOS, :MOLTRES, :MEWTWO, :MEW, :RAIKOU, :ENTEI, :SUICUNE, :LUGIA, :HOOH, :CELEBI, :ARCEUS, :KYOGRE, :GROUDON, :RAYQUAZA, :DIALGA, :PALKIA, :GIRATINA, :REGIGIGAS, :DARKRAI, :GENESECT, :RESHIRAM, :ZEKROM, :KYUREM, :LATIAS, :LATIOS, :DEOXYS, :JIRACHI, :REGIROCK, :REGICE, :REGISTEEL, :NECROZMA, :MELOETTA_A, :CRESSELIA, :DIANCIE, :ROTOM].include?(data.species)
        next if data.id_number > NB_POKEMON && !legallist.include?(data.species)
        case filter
        when "Starter"
            next unless [Settings::KANTO_STARTERS, Settings::JOHTO_STARTERS, Settings::HOENN_STARTERS, Settings::SINNOH_STARTERS, Settings::KALOS_STARTERS, :AGUMON, :GABUMON, :PALMON, :TRIPLE_KANTO1, :TRIPLE_JOHTO1, :TRIPLE_HOENN1, :TRIPLE_SINNOH1, :TRIPLE_KALOS1, :GIBLE].flatten.include?(data.species)
        when "Bug"
            next unless data.hasType?(:BUG)
        end
        list.push(data.species)
    end
    list.push(:PIKACHU, :EEVEE) if filter == "Starter"
    return list.sample
end

def towerCynthiaEncounter()
    pbMapInterpreter.pbSetSelfSwitch(14, "A", true, 21)
    $PokemonGlobal.towervalues[:escapeorb] = false
    if $PokemonGlobal.towervalues[:floor] == 1
        pbTrainerBattle(:CHAMPION_Sinnoh, "Cynthia", nil, false, 1, false, 1, nil, :CHAMPION_Sinnoh_Alt)
        return
    end
    return if $PokemonGlobal.towervalues[:floor] % 10 == 9
    srand( $PokemonGlobal.towervalues[:seed]+$PokemonGlobal.towervalues[:floor])
    if rand($PokemonGlobal.towervalues[:maxcynthiachance]) < $PokemonGlobal.towervalues[:cynthiachance]
        if $PokemonGlobal.towervalues[:floor] < 100
            pbEncounterCynthia([:CHAMPION_Sinnoh, "Cynthia"], [nil, :CHAMPION_Sinnoh_Alt])
        else
            pbEncounterCynthia([:CHAMPION_Sinnoh, "Cynthia"], [nil, :CHAMPION_Sinnoh_Alt2])
        end
        $PokemonGlobal.towervalues[:cynthiachance] = 0 if !$PokemonGlobal.towervalues.nil?
        return
    end
    $PokemonGlobal.towervalues[:cynthiachance] += 1
    pbMapInterpreter.pbSetSelfSwitch(14, "A", false, 21)
end

def generateNextFloor()
    nextfloorevents = getTowerEvents()
    $PokemonGlobal.towervalues[:ladder1] = nextfloorevents[0]
    $PokemonGlobal.towervalues[:ladder2] = nextfloorevents[1]
    $PokemonGlobal.towervalues[:ladder3] = nextfloorevents[2]
    pbSetGraphic(1, "")
    if !$PokemonGlobal.towervalues[:ladder1].nil?
        pbSetGraphic(4, getFloorGraphic($PokemonGlobal.towervalues[:ladder1]))
        pbSetSelfSwitch(5, "A", true)
        pbSetGraphic(6, getFloorGraphic($PokemonGlobal.towervalues[:ladder1]))
    end
    if !$PokemonGlobal.towervalues[:ladder2].nil?
        pbSetGraphic(7, getFloorGraphic($PokemonGlobal.towervalues[:ladder2]))
        pbSetSelfSwitch(8, "A", true)
        pbSetGraphic(9, getFloorGraphic($PokemonGlobal.towervalues[:ladder2]))
    end
    if !$PokemonGlobal.towervalues[:ladder3].nil?
        pbSetGraphic(10, getFloorGraphic($PokemonGlobal.towervalues[:ladder3]))
        pbSetSelfSwitch(11, "A", true)
        pbSetGraphic(12, getFloorGraphic($PokemonGlobal.towervalues[:ladder3]))
    end
    pbSetSelfSwitch(13, "A", false)
    pbSetSelfSwitch(13, "B", true)
end

def getTowerEvents()
    return [nil, "Sakuya", nil] if [99, 199].include?($PokemonGlobal.towervalues[:floor])
    return [nil, "Elitefour", nil] if [81,83,85,87,89].include?($PokemonGlobal.towervalues[:floor])
    return [nil, "Gym", nil] if $PokemonGlobal.towervalues[:floor] % 10 == 9 && ![89].include?($PokemonGlobal.towervalues[:floor])

    srand(($PokemonGlobal.towervalues[:seed]*2)+$PokemonGlobal.towervalues[:floor])

    nextfloorevents = []
    for _ in 1..3
        eventlist = []
        raritylist = []
        getTowerEventsList().each do |event, rarity|
            next if nextfloorevents.include?(event)
            eventlist.push(event)
            raritylist.push(rarity)
        end
        randomrarity = rand(raritylist.sum)
        raritylist.each_with_index do |rarity, i|
            if randomrarity < rarity
                randomrarity = i
                break
            else
                randomrarity -= rarity
            end
        end
        nextfloorevents.push(eventlist[randomrarity])
    end
    return nextfloorevents
end

def towerIncreaseFloor(nextfloor = nil)
    srand(($PokemonGlobal.towervalues[:seed]*3)+$PokemonGlobal.towervalues[:floor])
    pbSetSelfSwitch(2, "A", false, 21)
    if nextfloor
        $PokemonGlobal.towervalues[:activeevent] = $PokemonGlobal.towervalues[nextfloor]
        case $PokemonGlobal.towervalues[:activeevent]
        when "Legendary"
            $PokemonGlobal.towervalues[:activevariable] = $PokemonGlobal.towervalues[:legendarylist].sample
            emeralegendaries = []
            getLooplet.emeras.each do |emera|
                next if !EMERADICT[emera][:Legendary]
                EMERADICT[emera][:Legendary].each do |legendary|
                    next if !$PokemonGlobal.towervalues[:legendarylist].include?(legendary)
                    emeralegendaries.push(legendary)
                end
            end
            $PokemonGlobal.towervalues[:activevariable] = emeralegendaries.sample if emeralegendaries.length > 0
            if $PokemonGlobal.towervalues[:eventvariables][:nextlegendary]
                $PokemonGlobal.towervalues[:activevariable] = $PokemonGlobal.towervalues[:eventvariables][:nextlegendary]
                $PokemonGlobal.towervalues[:eventvariables][:nextlegendary] = nil
            end
            $PokemonGlobal.towervalues[:legendarylist].delete_if {|i| i == $PokemonGlobal.towervalues[:activevariable]}
        when "Unknown"
            $PokemonGlobal.towervalues[:activevariable] = getUnknownEvent
        end
    end
    floordisplay = FloorDisplay.new()
    pbWait(10)
    $PokemonGlobal.towervalues[:floor] += 1
    newlevel = getCurrentLevelCap()
    if $PokemonGlobal.towervalues[:floor] != 1
        Kernel.pbMessage(_INTL("Your party grew to Lv. {1}!", newlevel))
        $Trainer.party.each do |pkmn|
            oldlevel = pkmn.level
            pkmn.level = newlevel
            pkmn.calc_stats
            pkmn.status = :NONE if hasEmera?(:MILKBUCKET)
            if !(hasEmera?(:STICKYKEY) || hasEmera?(:KEY))
                movelist = pkmn.getMoveList
                moves = []
                for i in movelist
                    next if i[0] > pkmn.level || i[0] <= oldlevel
                    if pbCynthiaGetBadgeCount <= 3
                        pbLearnMove(pkmn, i[1], true)
                    else
                        Kernel.pbMessage(_INTL("{1} can learn {2}!", pkmn.name, GameData::Move.get(i[1]).name))
                    end
                end
            end
            gainedhp = 1
            gainedhp += pkmn.totalhp / 16 if hasEmera?(:APPLE)
            pkmn.hp = [pkmn.hp + gainedhp, pkmn.totalhp].min
            oldspecies = pkmn.species
            check_evolution = !pkmn.evolve_from_party
            while check_evolution
                newspecies = pkmn.check_evolution_on_level_up
                if newspecies
                  pbFadeOutInWithMusic {
                    evo = PokemonEvolutionScene.new
                    evo.pbStartScreen(pkmn, newspecies)
                    evo.pbEvolution
                    evo.pbEndScreen
                  }
                end
                check_evolution = false if oldspecies == pkmn.species
                oldspecies = pkmn.species
            end
        end
    end

    pbFloorEmeras

    TOWER_EVENTS.each do |key, value|
        next unless value[:floorrequirement] == $PokemonGlobal.towervalues[:floor]
        $PokemonGlobal.towervalues[:unknownlist].push(key)
    end

    if $PokemonGlobal.towervalues[:activevariable] == "Mystery Dungeon"
        generateMysteryDungeon()
    else
        pbSetGraphic(1, getFloorGraphic($PokemonGlobal.towervalues[:activeevent]), 21)
        pbSetGraphic(4, "", 21)
        pbSetSelfSwitch(5, "A", false, 21)
        pbSetGraphic(6, "", 21)
        pbSetGraphic(7, "", 21)
        pbSetSelfSwitch(8, "A", false, 21)
        pbSetGraphic(9, "", 21)
        pbSetGraphic(10, "", 21)
        pbSetSelfSwitch(11, "A", false, 21)
        pbSetGraphic(12, "", 21)
        pbSetSelfSwitch(13, "A", false, 21)
        pbSetSelfSwitch(13, "B", false, 21)
        transferPlayer(21, 10, 19, nil, false)
        if $PokemonGlobal.towervalues[:activeevent] == "Tutor"
            setDialogIconOn(1)
        else
            setDialogIconOff(1)
        end
    end
    floordisplay.endScreen()
    if $PokemonGlobal.towervalues[:floor] % 10 == 1 && $PokemonGlobal.towervalues[:floor] > 10
        bgmoptions = ["TemporalTower", "TemporalTower2", "TemporalTower3", "TemporalTower4", "TemporalTower5", "TemporalTower6", "TemporalTower7", "TemporalTower8"]
        $PokemonGlobal.towervalues[:activebgm] = bgmoptions.sample
        pbBGMPlay($PokemonGlobal.towervalues[:activebgm])
    end
end

def getTowerEventsList()
    eventlist =  {
        "Pokemon" => 50,
        "Chest" => 10,
        "Unknown" => 25, #todo
        "Miku" => 10,
        "Shop" => 10,
        "Pokemart" => 10,
        "Heal" => 25,
        "Tutor" => 25,
        "Crafting" => 10,
        "Legendary" => [$PokemonGlobal.towervalues[:floor] - 46, 0].max / 3,
    }
    eventlist["Pokemon"] *= 2 if $PokemonGlobal.towervalues[:floor] <= 10
    eventlist["Miku"] = 0 if getEmeras.flatten.length == 0
    eventlist["Miku"] = 0 if $PokemonGlobal.towervalues[:floor] <= 5
    eventlist["Shop"] = 0 if $PokemonGlobal.towervalues[:floor] <= 5
    eventlist["Shop"] /= 2 if $PokemonGlobal.towervalues[:floor] <= 20
    eventlist["Pokemart"] = 0 if $PokemonGlobal.towervalues[:floor] <= 5
    eventlist["Pokemart"] *= 2 if $PokemonBag.pbHasItem?(:GOLDRIBBON)
    eventlist["Legendary"] = 0 if $PokemonGlobal.towervalues[:legendarylist].length == 0
    eventlist["Unknown"] = 0 if $PokemonGlobal.towervalues[:unknownlist].length == 0
    eventlist["Unknown"] *= 2 if hasEmera?(:EXPLORERBADGE)
    eventlist["Heal"] += 100 if $PokemonGlobal.towervalues[:floor] % 10 == 8
    eventlist["Heal"] += 50 if $PokemonGlobal.towervalues[:floor] == 1
    eventlist["Crafting"] = 0 if $PokemonGlobal.towervalues[:floor] <= 10
    return eventlist
end

def towerEvent()
    pbMapInterpreter.pbSetSelfSwitch(14, "A", true, 21)
    $PokemonGlobal.towervalues[:escapeorb] = false
    srand(($PokemonGlobal.towervalues[:seed]*4)+$PokemonGlobal.towervalues[:floor])
    case $PokemonGlobal.towervalues[:activeevent]
    when "Pokemon"
        towerPokemon()
    when "Chest"
        enderChest()
        if hasEmera?(:ENDERCHEST)
            while $PokemonBag.pbQuantity(:SINNOHCOIN) >= pbCynthiaGetBadgeCount + 1 && Kernel.pbMessage(_INTL("Open again for {1} Sinnoh Coins?", pbCynthiaGetBadgeCount + 1), ["Yes", "No"]) == 0
                $PokemonBag.pbDeleteItem(:SINNOHCOIN, pbCynthiaGetBadgeCount + 1)
                enderChest()
            end
        end
    when "Unknown"
        $PokemonGlobal.towervalues[:eventvariables][:unknownrooms] += 1
        pbAddPokemon(getTowerPokemon(), getCurrentLevelCap()) if hasEmera?(:EXPLORERBADGE)
        resolveUnknownEvent
        return if $PokemonGlobal.towervalues.nil?
        unlockClass(:EXPLORER) if $PokemonGlobal.towervalues[:eventvariables][:unknownrooms] >= 10
        $PokemonGlobal.towervalues[:activevariable] = nil
    when "Miku"
        pbEncounterCynthia([:CREATOR_Minecraft, "Hatsune Miku"], [nil, :Sound_of_Future])
        return if $PokemonGlobal.towervalues.nil?
        if !$PokemonGlobal.towervalues[:escapeorb]
            srand(($PokemonGlobal.towervalues[:seed]*5)+$PokemonGlobal.towervalues[:floor])
            grantRandomEmera() if hasEmera?(:WISHINGSTAR)
            grantRandomEmera()
        end
    when "Shop"
        Undertale()
        return if $PokemonGlobal.towervalues.nil?
    when "Pokemart"
        if $PokemonBag.pbHasItem?(:GOLDRIBBON)
            Kernel.pbMessage("The clerk spots your Gold Ribbon and offers to pay 50k for it.")
            if Kernel.pbMessage("Sell the Gold Ribbon?", ["Yes", "No"]) == 0
                $PokemonBag.pbDeleteItem(:GOLDRIBBON, 1)
                $Trainer.money += 50000
            end
        end
        pbPokemonMart([:POTION, :SUPERPOTION, :HYPERPOTION, :MAXPOTION, :FULLRESTORE, :REVIVE, :MAXREVIVE, :ANTIDOTE, :PARLYZHEAL, :AWAKENING, :BURNHEAL, :ICEHEAL, :FULLHEAL, :ETHER, :MAXETHER, :ELIXIR, :MAXELIXIR, :REPEL, :SACREDASH], nil, true)
    when "Heal"
        $Trainer.party.each do |pkmn|
            pkmn.heal
        end
        Kernel.pbMessage(_INTL("Your Pokémon were fully healed."))
    when "Tutor"
        pbBGMPlay("ClaireTheme")
        amount = 1
        amount += 1 if hasEmera?(:BOOKANDQUILL)
        for _ in 0...amount do
            while true
                chosen = 0
                pbFadeOutIn {
                    scene = PokemonParty_Scene.new
                    screen = PokemonPartyScreen.new(scene, $Trainer.party)
                    screen.pbStartScene(_INTL("Choose a Pokémon."), false)
                    chosen = screen.pbChoosePokemon
                    screen.pbEndScene
                }
                if chosen < 0
                    break if Kernel.pbMessage("Skip tutoring a move?", ["No", "Yes"]) == 1
                else
                    break if pbTowerMoveScreen($Trainer.party[chosen])
                end
            end
        end
        setDialogIconOff(1)
        pbBGMPlay($PokemonGlobal.towervalues[:activebgm])
    when "Crafting"
        mcCrafting()
    when "Legendary"
        case $PokemonGlobal.towervalues[:activevariable]
        when "Articuno", "Mew", "Moltres", "Zapdos"
            $PokemonGlobal.nextBattleBGM = "Legendary Birds"
        when "Celebi"
            $PokemonGlobal.nextBattleBGM = "VSCelebi"
        when "Diancie"
            $PokemonGlobal.nextBattleBGM = "VSDiancie"
        when "Entei", "Suikou"
            $PokemonGlobal.nextBattleBGM = "VSBeasts"
        when "Genesect"
            $PokemonGlobal.nextBattleBGM = "VSMiguel"
        when "Ho-Gia"
            $PokemonGlobal.nextBattleBGM = "VSLugia"
        when "Jirachi"
            $PokemonGlobal.nextBattleBGM = "VSJirachi"
        when "Kyurem"
            $PokemonGlobal.nextBattleBGM = "VSKyurem"
        when "Latias"
            $PokemonGlobal.nextBattleBGM = "VSLati"
        when "Meloetta"
            $PokemonGlobal.nextBattleBGM = "VSMeloetta"
        when "Ogerpon"
            $PokemonGlobal.nextBattleBGM = "VSOgerpon"
        when "Regirock"
            $PokemonGlobal.nextBattleBGM = "VSRegi"
        when "Reshirom"
            $PokemonGlobal.nextBattleBGM = "VSReshiramZekrom"
        when "Rotom1"
            $PokemonGlobal.nextBattleBGM = "VSRotom"
        when "Rotom2"
            $PokemonGlobal.nextBattleBGM = "VSStaticMiku"
        end
        case $PokemonGlobal.towervalues[:activevariable]
        when "Genesect"
            return if !pbTrainerBattle(:SUPERNERD, "Miguel", nil, false, 8)
            if !$PokemonGlobal.towervalues[:escapeorb]
                pbAddPokemon(:GENESECT, getCurrentLevelCap())
                $PokemonBag.pbStoreItem(:OMNIDRIVE)
                $PokemonBag.pbStoreItem(:BURNDRIVE)
                $PokemonBag.pbStoreItem(:SHOCKDRIVE)
                $PokemonBag.pbStoreItem(:DOUSEDRIVE)
                $PokemonBag.pbStoreItem(:CHILLDRIVE)
                $PokemonBag.pbStoreItem(:GUNDRIVE)
            end
        when "Ogerpon"
            return if !pbLegendaryBattle($PokemonGlobal.towervalues[:activevariable])
            if !$PokemonGlobal.towervalues[:escapeorb]
                $PokemonBag.pbStoreItem(:HEARTHFLAMEMASK)
                $PokemonBag.pbStoreItem(:WELLSPRINGMASK)
            end
        when "Reshirom"
            return if !pbLegendaryBattle($PokemonGlobal.towervalues[:activevariable])
            if !$PokemonGlobal.towervalues[:escapeorb]
                $PokemonBag.pbStoreItem(:LIGHTSTONE)
                $PokemonBag.pbStoreItem(:DARKSTONE)
            end
        when "Rotom1"
            return false if !pbLegendaryBattle("Rotom")
            if !$PokemonGlobal.towervalues[:escapeorb]
                pbReceiveItem(:TEACHYTV)
            end
            $PokemonGlobal.towervalues[:legendarylist].push("Rotom2")
        when "Rotom2"
            return false if !pbTrainerBattle(:STATIC, "Hatsune Miku", nil, true)
            if !$PokemonGlobal.towervalues[:escapeorb]
                pbAddPokemon(:ROTOM, 5)
                pbReceiveItem(:ROTOMCATALOG)
            end
            #$PokemonGlobal.towervalues[:legendarylist].push("Rotom3") todo
        else
            return if !pbLegendaryBattle($PokemonGlobal.towervalues[:activevariable])
            if !$PokemonGlobal.towervalues[:escapeorb]
                pbAddPokemon(:MELOETTA_A, getCurrentLevelCap()) if $PokemonGlobal.towervalues[:activevariable] == "Meloetta"
            end
        end
        $PokemonGlobal.towervalues[:activevariable] = nil
    when "Gym"
        case $PokemonGlobal.towervalues[:badges]
        when 0
            $PokemonGlobal.nextBattleBGM = "kanto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Brock, "Brock")
        when 1
            $PokemonGlobal.nextBattleBGM = "kanto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Misty, "Misty")
        when 2
            $PokemonGlobal.nextBattleBGM = "kanto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Surge, "Lt. Surge")
        when 3
            $PokemonGlobal.nextBattleBGM = "kanto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Erika, "Erika")
        when 4
            $PokemonGlobal.nextBattleBGM = "kanto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Koga, "Koga")
        when 5
            $PokemonGlobal.nextBattleBGM = "kanto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Sabrina, "Sabrina")
        when 6
            $PokemonGlobal.nextBattleBGM = "kanto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Blaine, "Blaine")
        when 7
            $PokemonGlobal.nextBattleBGM = "VSGiovanni"
            return if !pbTrainerBattle(:LEADER_Giovanni, "Giovanni")
        when 8
            $PokemonGlobal.nextBattleBGM = "johto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Whitney, "Whitney")
        when 9
            $PokemonGlobal.nextBattleBGM = "johto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Kurt, "Kurt")
        when 10
            $PokemonGlobal.nextBattleBGM = "johto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Falkner, "Falkner")
        when 11
            $PokemonGlobal.nextBattleBGM = "johto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Clair, "Clair")
        when 12
            $PokemonGlobal.nextBattleBGM = "johto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Morty, "Morty")
        when 13
            $PokemonGlobal.nextBattleBGM = "johto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Pryce, "Pryce")
        when 14
            $PokemonGlobal.nextBattleBGM = "johto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Jasmine, "Jasmine")
        when 15
            $PokemonGlobal.nextBattleBGM = "johto_gym_battle-BW"
            return if !pbTrainerBattle(:LEADER_Chuck, "Chuck")
        end
        if !$PokemonGlobal.towervalues[:escapeorb]
            srand(($PokemonGlobal.towervalues[:seed]*5)+$PokemonGlobal.towervalues[:floor])
            grantRandomEmera
        end
        $PokemonGlobal.towervalues[:badges] += 1
    when "Elitefour"
        case $PokemonGlobal.towervalues[:floor]
        when 81, 82
            $PokemonGlobal.nextBattleBGM = "kanto_gym_battle-BW"
            return if !pbTrainerBattle(:ELITEFOUR_Lorelei, "Lorelei")
        when 83, 84
            $PokemonGlobal.nextBattleBGM = "kanto_gym_battle-BW"
            return if !pbTrainerBattle(:ELITEFOUR_Bruno, "Bruno")
        when 85, 86
            $PokemonGlobal.nextBattleBGM = "kanto_gym_battle-BW"
            return if !pbTrainerBattle(:ELITEFOUR_Agatha, "Agatha")
        when 87, 88
            $PokemonGlobal.nextBattleBGM = "kanto_gym_battle-BW"
            return if !pbTrainerBattle(:ELITEFOUR_Lance, "Lance", nil, false, 2)
        when 89, 90
            $PokemonGlobal.nextBattleBGM = "champion_blue"
            return if !pbTrainerBattle(:CHAMPION, "Blue")
        end
        if !$PokemonGlobal.towervalues[:escapeorb]
            srand(($PokemonGlobal.towervalues[:seed]*5)+$PokemonGlobal.towervalues[:floor])
            grantRandomEmera
        end
    when "Sakuya"
        case $PokemonGlobal.towervalues[:floor]
        when 100
            pbCallBub(2, 1, true)
            Kernel.pbMessage("you're halfway there")
            pbCallBub(2, 1, true)
            Kernel.pbMessage("alas the rest of the tower isn't done yet")
            pbCallBub(2, 1, true)
            Kernel.pbMessage("so consider this your final challenge for now")
            pbCallBub(2, 1, true)
            choice = Kernel.pbMessage("are you ready?", ["Yes", "No"])
            case choice
            when 0                
                pbCallBub(2, 1, true)
                Kernel.pbMessage("here we go then")
            when 1
                pbCallBub(2, 1, true)
                Kernel.pbMessage("how unfortunate for you")
            end
        when 200
            #todo
        end
        $PokemonGlobal.nextBattleBGM = "NightOfNights"
        return if !pbTrainerBattle(:TIME_STOPPER, "Hewdraw")
        pbCallBub(2, 1, true)
        Kernel.pbMessage("congrats, you win")
        unlockClass(:TIMESTOPPER)
        $PokemonGlobal.towervalues[:activeevent] = nil
        resetTower()
        transferPlayer(32, 10, 16)
        return
    when nil
        return
    end
    $PokemonGlobal.towervalues[:activeevent] = nil
    generateNextFloor
    pbTrainerEnd
    pbMapInterpreter.pbSetSelfSwitch(14, "A", false, 21)
end

def getFloorGraphic(event)
    case event
    when "Pokemon"
        return "PREMIER"
    when "Chest"
        return "ChestSprite"
    when "Unknown"
        return TOWER_EVENTS[$PokemonGlobal.towervalues[:activevariable]][:image] if TOWER_EVENTS[$PokemonGlobal.towervalues[:activevariable]]
        return "201_27"
    when "Miku"
        return "HatsuneMiku"
    when "Shop"
        return "TheDarkSketon"
    when "Pokemart"
        return "BW (85)"
    when "Heal"
        return "BWNurse"
    when "Tutor"
        return "Claire_Darkworld"
    when "Crafting"
        return "TinkerersWorkshop"
    when "Legendary"
        case $PokemonGlobal.towervalues[:activevariable]
        when "Articuno"
            return "144"
        when "Celebi"
            return "251_0"
        when "Diancie"
            return "DIANCIE"
        when "Entei"
            return "244_0"
        when "Genesect"
            return "fossil_nerd"
        when "Ho-Gia"
            return "249-250"
        when "Jirachi"
            return "385"
        when "Kyurem"
            return "BW (120)"
        when "Latias"
            return "378"
        when "Meloetta"
            return "melostand"
        when nil, "Mew"
            return "151"
        when "Moltres"
            return "146"
        when "Ogerpon"
            return "OGERPON"
        when "Regirock"
            return "REGIROCK"
        when "Reshirom"
            return "BW (5)"
        when "Rotom1", "Rotom2", "Rotom3"
            return "479"
        when "Suikou"
            return "243_245"
        when "Zapdos"
            return "145"
        end
    when "Gym"
        return ["BW_brock", "BWLeaderMisty", "BW_surge", "BW_Erika", "BW_koga2", "BW_Sabrina", "BW_Blaine", "BW_giovanni", "BW_Whitney", "Kurt_overworld_by_Knuckles", "BW_Falkner", "BW_Clair", "BW_Morty", "BW_Pryce", "BW_Jasmine", "BW_Chuck"][$PokemonGlobal.towervalues[:badges]]
    when "Elitefour"
        case $PokemonGlobal.towervalues[:floor]
        when 81, 82
            return "BW_Lorelei"
        when 83, 84
            return "Bruno_OW"
        when 85, 86
            return "Agatha_OW"
        when 87, 88
            return "BW_Lance"
        when 89, 90
            return "gary_oak_overworld_bw_completed_by_malice936-d5ruwuc"
        end
    when "Sakuya"
        return "TheDragonMaid"
    end
end

def getNextFloorDescription(nextfloor)
    message = ""
    case $PokemonGlobal.towervalues[nextfloor]
    when "Pokemon"
        message = "Pick one of three pokemon."
    when "Chest"
        message = "Gain some items."
    when "Unknown"
        message = "?"
    when "Miku"
        message = "Fight Hatsune Miku for an Emera."
    when "Shop"
        message = "Spend Sinnoh Coins at the skeleton shop."
    when "Pokemart"
        message = "Spend money at a Pokemart."
    when "Heal"
        message = "Heal up, you'll need it."
    when "Tutor"
        message = "Learn an obtainable move."
    when "Crafting"
        message = "Craft new items."
    when "Legendary"
        message = "Fight a legendary battle."
    when "Gym"
        message = "Fight a Gym Trainer and earn a badge."
    when "Elitefour"
        message = "Fight a Pokemon League member."
    when "Sakuya"
        message = "Good Luck."
    else
        return
    end
    Kernel.pbMessage(message)
end

def pbTowerMoveScreen(pkmn)
    retval = true
    pbFadeOutIn {
        scene = MoveRelearner_Scene.new
        screen = MoveRelearnerScreen.new(scene)
        retval = screen.pbStartScreenTower(pkmn)
    }
    return retval
end

class MoveRelearnerScreen
    def pbStartScreenTower(pkmn)
        moves = []
        tutorUtil = FusionTutorService.new(pkmn)
        pbCreatePreEvolutionTree(pkmn.species).each do |species|
          moves.push(pbGetSpeciesEggMoves(species))
          moves.push(:EGGBOMB)
          moves.push(GameData::Species.get_species_form(species, 0).tutor_moves)
          moves.push(pbGetRelearnableMoves(pkmn))
          moves.push(tutorUtil.getCompatibleMoves(false))
          moves.push(tutorUtil.getCompatibleMoves(true))
        end
        moves.push(pkmn.first_moves)
        moves = moves.flatten.uniq

        @scene.pbStartScene(pkmn, moves)
        loop do
            move = @scene.pbChooseMove
            if move
                if @scene.pbConfirm(_INTL("Teach {1}?", GameData::Move.get(move).name))
                    if pbLearnMove(pkmn, move)
                        @scene.pbEndScene
                        return true
                    end
                end
            else
                @scene.pbEndScene
                return false
            end
        end
    end
end

def getTowerItems()
    items = [
        [ #common
            [:AIRBALLOON, 5],
            [:BRIGHTPOWDER, 1],
            [:ROCKYHELMET, 1],
            [:EJECTBUTTON, 5],
            [:REDCARD, 5],
            [:SHEDSHELL, 1],
            [:SMOKEBALL, 1],
            [:GRIPCLAW, 1],
            [:BINDINGBAND, 1],
            [:BIGROOT, 1],
            [:SHELLBELL, 1],
            [:MENTALHERB, 5],
            [:WHITEHERB, 5],
            [:POWERHERB, 5],
            [:MUSCLEBAND, 1],
            [:WISEGLASSES, 1],
            [:RAZORCLAW, 1],
            [:SCOPELENS, 1],
            [:WIDELENS, 1],
            [:ZOOMLENS, 1],
            [:KINGSROCK, 1],
            [:RAZORFANG, 1],
            [:QUICKCLAW, 1],
            [:FOCUSBAND, 1],
            [:FOCUSSASH, 5],
            [:HYPERPOTION, 5],
            [:FULLHEAL, 5],
            [:REVIVE, 1],
            [:HPUP, 5],
            [:PROTEIN, 5],
            [:IRON, 5],
            [:CALCIUM, 5],
            [:ZINC, 5],
            [:CARBOS, 5],
            [:LUMBERRY, 5],
            [:SITRUSBERRY, 5],
            [:DEKUNUT, 5],
            [:MANKEYPAW, 1],
            [:ABILITYCAPSULE, 5],
            [:BERSERKGENE, 5],
            [:HYPERGENE, 5],
            [:BANANA, 5],
            [:SAFETYGOGGLES, 1],
            [:PROTECTIVEPADS, 1],
            [:TERRAINEXTENDER, 1],
            [:ELECTRICSEED, 5],
            [:PSYCHICSEED, 5],
            [:MISTYSEED, 5],
            [:GRASSYSEED, 5],
            [:WEAKNESSPOLICY, 5],
            [:GOLDENBOTTLECAP, 5],
            [:ABILITYPATCH, 5],
            [:HEALTHMOCHI, 5],
            [:MUSCLEMOCHI, 5],
            [:RESISTMOCHI, 5],
            [:GENIUSMOCHI, 5],
            [:CLEVERMOCHI, 5],
            [:SWIFTMOCHI, 5],
            [:REDCARD, 5],
            [:DUSKSTONE, 1],
            [:FIRESTONE, 1],
            [:LEAFSTONE, 1],
            [:MOONSTONE, 1],
            [:SHINYSTONE, 1],
            [:SUNSTONE, 1],
            [:THUNDERSTONE, 1],
            [:WATERSTONE, 1],
            [:METALCOAT, 1],
            [:DAWNSTONE, 1],
            [:ICESTONE, 1],
            [:LINKINGCORD, 1],
            [:WHIPPEDDREAM, 1],
            [:EJECTPACK, 5],
            [:BLUNDERPOLICY, 5],
            [:THROATSPRAY, 5],
            [:SILKSCARF, 1],
            [:BLACKBELT, 1],
            [:BLACKGLASSES, 1],
            [:CHARCOAL, 1],
            [:DRAGONFANG, 1],
            [:HARDSTONE, 1],
            [:MAGNET, 1],
            [:MIRACLESEED, 1],
            [:MYSTICWATER, 1],
            [:NEVERMELTICE, 1],
            [:POISONBARB, 1],
            [:SHARPBEAK, 1],
            [:SILVERPOWDER, 1],
            [:SOFTSAND, 1],
            [:SPELLTAG, 1],
            [:TWISTEDSPOON, 1],
            [:HEATROCK, 1],
            [:DAMPROCK, 1],
            [:SMOOTHROCK, 1],
            [:ICYROCK, 1],
            [:LOADEDDICE, 1],
            [:REPEL, 1],
            [:LONELYMINT, 1],
            [:ADAMANTMINT, 1],
            [:NAUGHTYMINT, 1],
            [:BRAVEMINT, 1],
            [:BOLDMINT, 1],
            [:IMPISHMINT, 1],
            [:LAXMINT, 1],
            [:RELAXEDMINT, 1],
            [:MODESTMINT, 1],
            [:MILDMINT, 1],
            [:RASHMINT, 1],
            [:QUIETMINT, 1],
            [:CALMMINT, 1],
            [:GENTLEMINT, 1],
            [:CAREFULMINT, 1],
            [:SASSYMINT, 1],
            [:TIMIDMINT, 1],
            [:HASTYMINT, 1],
            [:JOLLYMINT, 1],
            [:NAIVEMINT, 1],
            [:SERIOUSMINT, 1],
            [:STICKYBARB, 1],
            [:NUGGET, 5],
            [:TRANSGENDERSTONE, 1],
        ],
        [ #rare
            [:EVIOLITE, 1],
            [:REAPERCLOTH, 1],
            [:MAGMARIZER, 1],
            [:ELECTIRIZER, 1],
            [:PROTECTOR, 1],
            [:DUBIOUSDISC, 1],
            [:LIGHTCLAY, 1],
            [:BLACKSLUDGE, 1],
            [:EXPERTBELT, 1],
            [:METRONOME, 1],
            [:FLAMEORB, 1],
            [:TOXICORB, 1],
            [:FROSTORB, 1],
            [:SHOCKORB, 1],
            [:LIGHTBALL, 1],
            [:THICKCLUB, 1],
            [:STICK, 1],
            [:MAXPOTION, 5],
            [:FULLRESTORE, 5],
            [:MAXREVIVE, 1],
            [:REVIVALHERB, 1],
            [:PPMAX, 1],
            [:PRISMSCALE, 1],
            [:DRAGONSCALE, 1],
            [:DEEPSEASCALE, 1],
            [:DEEPSEATOOTH, 1],
            [:UPGRADE, 1],
            [:OVALSTONE, 1],
            [:LUCKYPUNCH, 1],
            [:FISTPLATE, 1],
            [:DREADPLATE, 1],
            [:FLAMEPLATE, 1],
            [:DRACOPLATE, 1],
            [:STONEPLATE, 1],
            [:ZAPPLATE, 1],
            [:IRONPLATE, 1],
            [:MEADOWPLATE, 1],
            [:SPLASHPLATE, 1],
            [:ICICLEPLATE, 1],
            [:PIXIEPLATE, 1],
            [:TOXICPLATE, 1],
            [:SKYPLATE, 1],
            [:INSECTPLATE, 1],
            [:EARTHPLATE, 1],
            [:SPOOKYPLATE, 1],
            [:MINDPLATE, 1],
            [:AMMOPLATE, 1],
            [:REVERBPLATE, 1],
            [:BLANKPLATE, 1],
            [:METALPOWDER, 1],
            [:QUICKPOWDER, 1],
            [:SAGE, 5],
            [:BERSERKBERRY, 5],
            [:PUREINCENSE, 5],
            [:BOOSTERENERGY, 5],
        ],
        [ #super rare
            [:CHOICEBAND, 1],
            [:CHOICESPECS, 1],
            [:CHOICESCARF, 1],
            [:LEFTOVERS, 1],
            [:LIFEORB, 1],
            [:ASSAULTVEST, 1],
            [:DIAMONDCHESTPLATE, 1],
            [:HEAVYDUTYBOOTS, 1],
            [:MISTSTONE, 1],
            [:ENCHANTINGTABLE, 1],
            [:GOLDENAPPLE, 1],
            [:FOCUSEDBANDANA, 1],
            [:MUGORB, 1],
            [:GRAVLEROCK, 1],
            [:GOLDRIBBON, 1],
            [:MYSTERYPLATE, 1],
        ],
        [ #secret rare
            [:SACREDASH, 1],
            [:BUNDLEOFBALLOONS, 1],
            [:TOTEMOFUNDYING, 1],
            [:ENDCRYSTAL, 1],
            [:ELYTRA, 1],
            [:ENDERPEARL, 1],
            [:ENCHANTEDGOLDENAPPLE, 1],
            [:WELLSPRINGMASK, 1],
            [:HEARTHFLAMEMASK, 1],
            [:CORNERSTONEMASK, 1],
            [:EMERA, 1],
            [:NETHERITECHESTPLATE, 1],
            [:BLACKSHARD, 1],
            [:AQUAKNIFE, 1],
            [:REVIVERSEED, 1],
            [:ILLEGALGUNPARTS, 1],
        ],
        [ #ultimate rare
            [:PYRITE, 1],
            [:MEGASHARD, 1],
            [:MODIFIEDBOOSTERENERGY, 1],
            [:MILLENNIUMANKH, 1],
        ],
    ]

    items[2].push([:TM123, 1]) if !$PokemonBag.pbHasItem?(:TM123)

    items[3].push([:BEEGPP, 1]) if !$PokemonBag.pbHasItem?(:BEEGPP)
    items[3].push([:HPMAX, 1]) if !$PokemonBag.pbHasItem?(:HPMAX)
    items[3].push([:GOLDENBANANA, 1]) if !$PokemonBag.pbHasItem?(:GOLDENBANANA)
    items[3].push([:MECHUMETAL, 1]) if !$PokemonBag.pbHasItem?(:MECHUMETAL)
    items[3].push([:RARESTBONE, 1]) if !$PokemonBag.pbHasItem?(:RARESTBONE)
    items[3].push([:BADINCUBATOR, 1]) if !$PokemonBag.pbHasItem?(:BADINCUBATOR)

    items[4].push([:OMNIDRIVE, 1]) if !$PokemonBag.pbHasItem?(:OMNIDRIVE)
    items[4].push([:TUTORMACHINE, 1]) if !$PokemonBag.pbHasItem?(:TUTORMACHINE)
    items[4].push([:TEACHYTV, 1]) if !$PokemonBag.pbHasItem?(:TEACHYTV)
    items[4].push([:HIGHHEALS, 1]) if !$PokemonBag.pbHasItem?(:HIGHHEALS)

    return items
end