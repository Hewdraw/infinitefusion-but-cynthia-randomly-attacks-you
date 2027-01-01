TEST = []

PARADOXLIST = {
    [:ENTEI] => [:GOUGINGFIRE],
    [:SUICUNE] => [:WALKINGWAKE],
    [:RAIKOU] => [:RAGINGBOLT],
    [:ENRAICUNE] => [:MAIMINGSOUL],
    [:PHANPY, :DONPHAN] => [:GREATTUSK, :IRONTREADS],
    [:IGGLYBUFF, :JIGGLYPUFF, :WIGGLYTUFF] => [:SCREAMTAIL],
    [:MISDREAVUS, :MISMAGIUS] => [:FLUTTERMANE],
    [:LARVESTA, :VOLCARONA] => [:IRONMOTH, :SLITHERWING],
    [:MAGNEMITE, :MAGNETON, :MAGNEZONE] => [:SANDYSHOCKS],
    [:BAGON, :SHELGON, :SALAMENCE] => [:ROARINGMOON],
    [:DELIBIRD] => [:IRONBUNDLE],
    [:DEINO, :ZWEILOUS, :HYDREIGON] => [:IRONJUGULIS],
    [:LARVITAR, :PUPITAR, :TYRANITAR] => [:IRONTHORNS],
    [:RALTS, :KIRLIA, :GARDEVOIR, :GALLADE] => [:IRONVALIANT],
    [:MAKUHITA, :HARIYAMA] => [:IRONHANDS],
    [:DIANCIE] => [:MAGEARNA],
    [:GENESECT] => [:REAPINGSHELL],
    [:KABUTO, :KABUTOPS] => [:IRONHARVESTER],
    [:RESHIRAM] => [:ZEKROM],
    [:CHARIZARD] => [:METALGREYMON],
    [:WARGREYMON] => [:CHARIZARD],
    [:CHARMELEON] => [:GREYMON],
    [:CHARMANDER] => [:AGUMON],
    [:FERALIGATR] => [:WEREGARURUMON],
    [:METALGARURUMON] => [:FERALIGATR],
    [:CROCONAW] => [:GARURUMON],
    [:TOTODILE] => [:GABUMON],
    [:VENUSAUR] => [:LILLYMON],
    [:ROSEMON, :ROSEMONBM] => [:VENUSAUR],
    [:IVYSAUR] => [:TOGEMON],
    [:BULBASAUR] => [:PALMON],
    [:SQUIRTLE, :WARTORTLE, :BLASTOISE] => [:MACHINEDRAMON],
    [:MELOETTA_P, :MELOETTA_A] => [:VOCALLEEK, :VOCALDRILL, :VOCALCELL],
    [:ROTOM] => [:STEREOROTOM],
    [:GIBLE, :GABITE, :GARCHOMP] => [:ALPHAMON],
    [:CLEFABLE] => [:MAGNAANGEMON],
    [:SERAPHIMON] => [:CLEFABLE],
    [:CLEFAIRY] => [:ANGEMON],
    [:CLEFFA] => [:PATAMON],
    [:GENGAR] => [:MYOTISMON],
    [:DAEMON] => [:GENGAR],
    [:HAUNTER] => [:DEVIMON],
    [:GASTLY] => [:DEMIDEVIMON],
    [:UNOWN] => [:MISSINGNO],
    [:BONUSPARADOXES] => [:KABUDACNYTE, :KABUDACSTAR],
}

REGIONALLIST = [
    [:RATTATA, :ALOLARATTATA],
    [:RATICATE, :ALOLARATICATE],
    [:RAICHU, :ALOLARAICHU],
    [:SANDSHREW, :ALOLASANDSHREW],
    [:SANDSLASH, :ALOLASANDSLASH],
    [:VULPIX, :ALOLAVULPIX],
    [:NINETALES, :ALOLANINETALES],
    [:DIGLETT, :ALOLADIGLETT],
    [:DUGTRIO, :ALOLADUGTRIO],
    [:MEOWTH, :ALOLAMEOWTH, :GALARMEOWTH],
    [:PERSIAN, :ALOLAPERSIAN, :GALARPERSIAN],
    [:PERRSERKER, :ALOLAPERRSERKER, :KANTOPERRSERKER],
    [:GROWLITHE, :HISUIGROWLITHE],
    [:ARCANINE, :HISUIARCANINE],
    [:GEODUDE, :ALOLAGEODUDE],
    [:GRAVELER, :ALOLAGRAVELER],
    [:GOLEM, :ALOLAGOLEM],
    [:PONYTA, :GALARPONYTA],
    [:RAPIDASH, :GALARRAPIDASH],
    [:SLOWPOKE, :GALARSLOWPOKE],
    [:SLOWBRO, :GALARSLOWBRO],
    [:SLOWKING, :GALARSLOWKING],
    [:FARFETCHD, :GALARFARFETCHD],
    [:SIRFETCHD, :KANTOSIRFETCHD],
    [:GRIMER, :ALOLAGRIMER],
    [:MUK, :ALOLAMUK],
    [:VOLTORB, :HISUIVOLTORB],
    [:ELECTRODE, :HISUIELECTRODE],
    [:EXEGGUTOR, :ALOLAEXEGGUTOR],
    [:MAROWAK, :ALOLAMAROWAK],
    [:WEEZING, :GALARWEEZING],
    [:MRMIME, :GALARMRMIME],
    [:MRRIME, :KANTOMRRIME],
    [:TAUROS, :PALDEATAUROS, :PALDEATAUROSFIRE, :PALDEATAUROSWATER],
    [:ARTICUNO, :GALARARTICUNO],
    [:ZAPDOS, :GALARZAPDOS],
    [:MOLTRES, :GALARMOLTRES],
    [:ZAPMOLTICUNO, :GALARZAPMOLTICUNO],
    [:TYPHLOSION, :HISUITYPHLOSION],
    [:WOOPER, :PALDEAWOOPER],
    [:QUAGSIRE, :PALDEAQUAGSIRE],
    [:CLODSIRE, :JOHTOCLODSIRE],
    [:QWILFISH, :HISUIQWILFISH],
    [:OVERQWIL, :JOHTOOVERQWIL],
    [:SNEASEL, :HISUISNEASEL],
    [:WEAVILE, :HISUIWEAVILE],
    [:SNEASLER, :JOHTOSNEASLER],
    [:CORSOLA, :GALARCORSOLA],
    [:CURSOLA, :JOHTOCURSOLA],
    [:ZIGZAGOON, :GALARZIGZAGOON],
    [:LINOONE, :GALARLINOONE],
    [:OBSTAGOON, :HOENNOBSTAGOON],
    [:YAMASK, :GALARYAMASK],
    [:COFAGRIGUS, :GALARCOFAGRIGUS],
    [:RUNERIGUS, :UNOVARUNERIGUS],
    [:ZORUA, :HISUIZORUA],
    [:ZOROARK, :HISUIZOROARK],
    [:STUNFISK, :GALARSTUNFISK],
    [:SLIGGOO, :HISUISLIGGOO],
    [:GOODRA, :HISUIGOODRA],
    [:URSALUNA, :BLOODMOONURSALUNA],
    [:SHELLOS_E, :SHELLOS_W],
    [:GASTRODON_E, :GASTRODON_W],
    [:LYCANROC_D, :LYCANROC_N, :DUSKLYCANROC],
]

SHADOWLIST = [
    [:BLASTOISE, :SHADOWBLASTOISE]
]

#todo make evos check materials properly
TRIPLEFUSIONS = {
    :ZAPMOLTICUNO => [[:ARTICUNO, :GALARARTICUNO], [:ZAPDOS, :GALARZAPDOS], [:MOLTRES, :GALARMOLTRES]],
    :ENRAICUNE => [[:RAIKOU, :RAGINGBOLT], [:ENTEI, :GOUGINGFIRE], [:SUICUNE, :WALKINGWAKE]],
    :KYODONQUAZA => [[:KYOGRE], [:GROUDON], [:RAYQUAZA]],
    :PALDIATINA => [[:PALKIA, :PALKIAORIGIN], [:DIALGA, :DIALGAORIGIN], [:GIRATINA, :GIRATINAORIGIN]],
    :ZEKYUSHIRAM => [[:ZEKROM], [:RESHIRAM], [:KYUREM]],
    :CELEMEWCHI => [[:MEW], [:CELEBI], [:JIRACHI]],
    :DEOSECTWO => [[:MEWTWO], [:DEOXYS], [:GENESECT]],
    #todo regis
    :TRIPLE_KANTO1 => [[:BULBASAUR, :IVYSAUR, :VENUSAUR, :PALMON, :TOGEMON, :LILLYMON, :ROSEMON, :ROSEMONBM], [:CHARMANDER, :CHARMELEON, :CHARIZARD, :AGUMON, :GREYMON, :METALGREYMON, :WARGREYMON, :OMNIMON], [:SQUIRTLE, :WARTORTLE, :BLASTOISE, :MACHINEDRAMON]],
    :TRIPLE_JOHTO1 => [[:CHIKORITA, :BAYLEAF, :MEGANIUM], [:CYNDAQUIL, :QUILAVA, :TYPHLOSION, :HISUITYPHLOSION], [:TOTODILE, :CROCONAW, :FERALIGATR, :GABUMON, :GARURUMON, :WEREGARURUMON, :METALGARURUMON, :OMNIMON]],
    :TRIPLE_HOENN1 => [[:TREECKO, :GROVYLE, :SCEPTILE], [:TORCHIC, :COMBUSKEN, :BLAZIKEN], [:MUDKIP, :MARSHTOMP, :SWAMPERT]],
    :TRIPLE_SINNOH1 => [[:TURTWIG, :GROTLE, :TORTERRA], [:CHIMCHAR, :MONFERNO, :INFERNAPE], [:PIPLUP, :PRINPLUP, :EMPOLEON]],
    :TRIPLE_KALOS1 => [[:CHESPIN, :QUILLADIN, :CHESNAUGHT], [:FENNEKIN, :BRAIXEN, :DELPHOX], [:FROAKIE, :FROGADIER, :GRENINJA]],
    :SHROOMAWGROSS => [[:MAWILE], [:SHROOMISH, :BRELOOM], [:BELDUM, :METANG, :METAGROSS]],
    :RATEKANDSHREW => [[:RATTATA, :RATICATE, :ALOLARATTATA, :ALOLARATICATE], [:EKANS, :ARBOK, :SEVIPER], [:SANDSHREW, :SANDSLASH, :ALOLASANDSHREW, :ALOLASANDSLASH]],
    :MISTEON => [[:EEVEE, :VAPOREON, :JOLTEON, :FLAREON, :ESPEON, :UMBREON, :GLACEON, :LEAFEON, :SYLVEON, :KECLEON, :KEELEON]],
    :DUGTRIO => [[:DIGLETT]],
    :ALOLADUGTRIO => [[:ALOLADIGLETT]],
    :MAGNETON => [[:MAGNEMITE]],
    :CAT => [[:PERSIAN], [:ALOLAPERSIAN], [:GALARPERSIAN]],
    :MISAZUMAROS => [[:MISDREAVUS, :MISMAGIUS, :FLUTTERMANE], [:AZURILL, :MARILL, :AZUMARILL], [:MAREEP, :FLAAFFY, :AMPHAROS]],
    :LEAFAMPERVOIR => [[:EEVEE, :LEAFEON], [:MUDKIP, :MARSHTOMP, :SWAMPERT], [:RALTS, :KIRLIA, :GARDEVOIR, :IRONVALIANT]],
    :WALKINGZOROTIAS => [[:SUICUNE, :WALKINGWAKE], [:ZORUA, :ZOROARK, :HISUIZORUA, :HISUIZOROARK], [:LATIAS]],
    :MEGAROTOM => [[:ROTOM, :WASHROTOM, :HEATROTOM, :FROSTROTOM, :FANROTOM, :MOWROTOM, :STEREOROTOM, :DRONEROTOM, :BIKEROTOMMIRAIDON, :BIKEROTOMKORAIDON, :BIKEROTOMCYCLIZAR, :PHONEROTOM]],
    :CROPUNNCIE => [[:ZUBAT, :GOLBAT, :CROBAT], [:BUNEARY, :LOPUNNY], [:DIANCIE, :MAGEARNA]],
    :WOOBSOLGON2 => [[:WOOPER, :QUAGSIRE, :PALDEAWOOPER, :PALDEAQUAGSIRE], [:ABSOL], [:PORYGON, :PORYGON2, :PORYGONZ]],
    :TRIPLE_CELESTIAL_M => [[:SOLROCK], [:LUNATONE], [:MINIOR_M]],
    :TRIPLE_CELESTIAL_C => [[:SOLROCK], [:LUNATONE], [:MINIOR_M]],
    :TRIPLE_FUNNY_FISH => [[:LUVDISC], [:BRUXISH], [:STUNFISK]],
    :KABUDACNYTE => [[:OMANYTE, :OMASTAR], [:KABUTO, :KABUTOPS, :IRONHARVESTER], [:AERODACTYL]]
}

TRIPLETYPES = {
    :FLYINGFIREELECTRICICE => [:ICE, :FIRE, :ELECTRIC, :FLYING],
    :FIREWATERELECTRIC => [:FIRE, :WATER, :ELECTRIC],
    :FLYINGGROUNDWATERDRAGON => [:WATER, :GROUND, :FLYING, :DRAGON],
    :GHOSTSTEELWATERDRAGON => [:GHOST, :STEEL, :WATER, :DRAGON],
    :FIREWATERGRASS => [:FIRE, :WATER, :GRASS],
    :STEELGRASSPSYCHIC => [:GRASS, :STEEL, :PSYCHIC],
    :BUGSTEELPSYCHIC => [:BUG, :STEELP, :PSYCHIC],
    :ROCKSTEELELECTRICICEDRAGON => [:ICE, :ROCK, :STEEL, :ELECTRIC, :DRAGON],
    :ELECTRICDRAGON => [:ELECTRIC, :DRAGON],
    :FIREELECTRICICEDRAGON => [:ICE, :FIRE, :ELECTRIC, :DRAGON],
    :FIGHTINGFLYINGPSYCHICDARK => [:PSYCHIC, :DARK, :FIGHTING, :FLYING],
    :FIREWATERELECTRICDRAGON => [:FIRE, :WATER, :ELECTRIC, :DRAGON],
    :NORMALFIGHTINGFLYINGPOISONGROUNDROCKBUGGHOSTSTEELFIREWATERGRASSELECTRICPSYCHICICEDRAGONDARKFAIRY => [:NORMAL, :FIGHTING, :FLYING, :POISON, :GROUND, :ROCK, :BUG, :GHOST, :STEEL, :FIRE, :WATER, :GRASS, :ELECTRIC, :PSYCHIC, :ICE, :DRAGON, :DARK, :FAIRY],
    :FLYINGGROUNDFIREWATERELECTRICDRAGONFAIRY => [:FLYING, :GROUND, :FIRE, :WATER, :ELECTRIC, :DRAGON, :FAIRY],
    :FLYINGDRAGONFAIRY => [:FLYING, :DRAGON, :FAIRY],
    :FLYINGPOISONFIREWATERGRASS => [:FIRE, :WATER, :GRASS, :FLYING, :POISON],
    :FIGHTINGGROUNDFIREWATERGRASS => [:FIRE, :WATER, :GRASS, :FIGHTING, :GROUND],
    :FIGHTINGGROUNDSTEELFIREWATERGRASS => [:FIRE, :WATER, :GRASS, :FIGHTING, :GROUND, :STEEL],
    :FIGHTINGFIREWATERGRASSPSYCHICDARK => [:FIRE, :WATER, :GRASS, :FIGHTING, :PSYCHIC, :DARK],
    :FIGHTINGSTEELGRASSPSYCHICFAIRYGUN => [:FAIRY, :GRASS, :PSYCHIC, :STEEL, :FIGHTING, :GUN],
    :NORMALPOISONGROUNDSTEELICEDARK => [:DARK, :NORMAL, :POISON, :GROUND, :ICE, :STEEL],
    :SOUNDGUNQMARKS => [:QMARKS, :GUN, :SOUND],
    :NORMALSTEELDARKQMARKS => [:NORMAL, :DARK, :STEEL, :QMARKS],
    :GHOSTWATERELECTRICDRAGONFAIRY => [:ELECTRIC, :FAIRY, :GHOST, :WATER, :DRAGON],
    :GROUNDWATERGRASSPSYCHICFAIRY => [:GRASS, :WATER, :GROUND, :PSYCHIC, :FAIRY],
    :NORMALGHOSTWATERPSYCHICDRAGONDARK => [:DARK, :GHOST, :PSYCHIC, :DRAGON, :WATER, :NORMAL],
    :NORMALFIGHTINGFLYINGFIREWATERGRASSELECTRICPSYCHICICEDRAGONSOUNDGUN => [:ELECTRIC, :WATER, :FIRE, :ICE, :FLYING, :GRASS, :SOUND, :DRAGON, :FIGHTING, :NORMAL, :PSYCHIC, :GUN],
    :NORMALFIGHTINGFLYINGPOISONROCKSTEELFAIRY => [:NORMAL, :FIGHTING, :FLYING, :POISON, :ROCK, :STEEL, :FAIRY],
    :NORMALPOISONGROUNDGHOSTWATERDARK => [:NORMAL, :POISON, :GROUND, :GHOST, :WATER, :DARK],
    :FLYINGROCKPSYCHIC => [:FLYING, :ROCK, :PSYCHIC],
    :GROUNDWATERELECTRICPSYCHIC => [:GROUND, :WATER, :ELECTRIC, :PSYCHIC],
    :STEELELECTRIC => [:STEEL, :ELECTRIC],
    :GROUNDSTEEL => [:GROUND, :STEEL],
    :GROUNDELECTRIC => [:GROUND, :ELECTRIC],
    :FLYINGROCKWATER => [:FLYING, :ROCK, :WATER],
    :FLYINGROCKBUGWATER => [:FLYING, :ROCK, :BUG, :WATER],
}

def tripleFusion(item=false)
    $PokemonGlobal.triplefusions = [] if $PokemonGlobal.triplefusions.nil?
    TRIPLEFUSIONS.each do |triple, materials|
        next if $PokemonGlobal.triplefusions.include?(triple)
        next if [:TRIPLE_CELESTIAL_C].include?(triple)
        materialrequirement = materials
        materialrequirement = materials * 3 if materials.length == 1
        materialcount = [[]] * materialrequirement.length
        $Trainer.party.each do |mon|
            next if mon.species == triple
            materialrequirement.each_with_index do |material, i|
                next if materialcount[i].length > 0
                temptoggle = false
                material.each do |mat|
                    next if !mon.isFusionOf(mat)
                    materialcount[i] = [mat]
                    temptoggle = true
                end
                break if materials.length == 1 && temptoggle
            end
        end
        materialcount = materialcount.flatten
        next if materialcount.length < [materials.length, 3].max()
        $PokemonGlobal.triplefusions.push(triple)
        if !item
            pbCallBub(2, 43)
            materialstring = "Your "
            materialcount.each_with_index do |material, i|
                materialstring += GameData::Species.get(material).real_name
                if i == materialcount.length - 2
                    materialstring += " and "
                else
                    materialstring += ", "
                end
            end
            materialstring += "..."
            Kernel.pbMessage(materialstring)
            pbCallBub(2, 43)
            Kernel.pbMessage("My machine could clone them into a single Pokémon.")
            pbCallBub(2, 43)
            choice = Kernel.pbMessage("Would you like to do this?", ["Yes", "No"])
            if choice == 0
                pbCallBub(2, 43)
                Kernel.pbMessage("Very well... Let's proceed then.")
            else
                pbCallBub(2, 43)
                Kernel.pbMessage("Are you fucking stupid? I'm doing it anyways.")
            end
            pbSet(3, triple)
        else
            materialstring = "Fusing together "
            materialcount.each_with_index do |material, i|
                materialstring += GameData::Species.get(material).real_name
                if i == materialcount.length - 2
                    materialstring += " and "
                else
                    materialstring += ", "
                end
            end
            materialstring += "."
            Kernel.pbMessage(materialstring)
            pbAddPokemon(triple, 5)
        end
        return true
    end
    return false
end

def transForm(pkmn, species)
    level = pkmn.level
    pbMessage(_INTL("{1} changed form!", pkmn.name))
    pkmn.species = species
    if species == :BIKEROTOMMIRAIDON
        tempspecies = nil
        tempspecies = :BIKEROTOMMIRAIDON if pkmn.ability == :HADRONENGINE
        tempspecies = :BIKEROTOMKORAIDON if pkmn.ability == :ORICHALCUMPULSE
        tempspecies = :BIKEROTOMCYCLIZAR if pkmn.ability == :REGENERATOR
        if tempspecies != species
            pkmn.species = tempspecies
        end
    end

    pkmn.moves.each_with_index do |move, i|
        if move.shadowMove? && !pkmn.isShadowPokemon?
            pkmn.moves[i] = Pokemon::Move.new(:TACKLE)
        end
    end
    movelist = pkmn.getMoveList
    for i in movelist
        next if i[0]!=0
        pbLearnMove(pkmn,i[1],true)
    end
    if pkmn.miststone
        preevo = GameData::Species.get(pkmn.species).get_previous_species
        evolutions = GameData::Species.get(preevo).get_evolutions(true)
        evolutions.each do |evolution|
            next unless evolution[2] == :MISTSTONE
            pkmn.ability = :FORCEDEVOLUTION
            pkmn.calc_stats
            break
        end
    end
    pkmn.level = level
end

def battleTransForm(battler, species)
    battler.pokemon.setOriginalForm
    level = battler.level
    battler.pokemon.species = species
    battler.species = species
    battler.level = level
    battler.pbUpdate(true)
    battler.battle.scene.pbChangePokemon(battler,battler.pokemon)
    battler.battle.scene.pbRefreshOne(battler.index)
    if battler.pokemon.originalability == :LEGENDARYPRESSURE
        battler.ability = :LEGENDARYPRESSURE 
        battler.pokemon.ability = :LEGENDARYPRESSURE
    end
    battler.pbUpdate(true)
end

def isDarkWorld()
    return true if [21, 32, 38, 428, 805].include?($game_map.map_id)
    return false
end

def getSoulSprite(viewport)
    heartsprite = Sprite.new(viewport)
    if $PokemonGlobal.towervalues.nil?
        heartsprite.bitmap = Bitmap.new("Graphics/Undertale/PlayerHeart/Default/UndertaleHeart")
    else
        heartsprite.bitmap = Bitmap.new("Graphics/Undertale/PlayerHeart/Default/UndertaleHardcore")
    end
    colof = nil
    color = TRAINERCLASSDICT[$PokemonGlobal.towervalues[:trainerclass]][:soul] if !$PokemonGlobal.towervalues.nil?
    case color
    when "Bravery"
        heartsprite.tone = Tone.new(-3, -89, -255)
    when "Integrity"
        heartsprite.tone = Tone.new(-255, -195, 0)
    when "Justice"
        heartsprite.tone = Tone.new(0, 0, -255)
    when "Kindness"
        heartsprite.tone = Tone.new(-255, -63, -255)
    when "Patience"
        heartsprite.tone = Tone.new(-189, -3, 0)
    when "Perseverance"
        heartsprite.tone = Tone.new(-42, -202, -38)
    else
        heartsprite.tone = Tone.new(0, -255, -255)
    end
    heartsprite.angle -= 90
    return heartsprite
end

def transferPlayer(map_id, x=nil, y=nil, direction=nil, fadeout=true)
    x = $game_player.x if !x
    y = $game_player.y if !y
    if fadeout
        pbFadeOutIn(99999) {
            Kernel.pbCancelVehicles
            $game_temp.player_new_map_id = map_id
            $game_temp.player_new_x = x
            $game_temp.player_new_y = y
            $game_temp.player_new_direction = direction
            $scene.transfer_player
            $game_map.autoplay
            $game_map.refresh
        }
    else
        Kernel.pbCancelVehicles
        $game_temp.player_new_map_id = map_id
        $game_temp.player_new_x = x
        $game_temp.player_new_y = y
        $game_temp.player_new_direction = direction
        $scene.transfer_player
        $game_map.refresh
    end

    pbEraseEscapePoint
end

POKEMONBOXSPRITES = [[]]

def cacheBoxSprite(all=false)
    currentboxcount = POKEMONBOXSPRITES.length - 1 if POKEMONBOXSPRITES.length <= $PokemonStorage.boxes.length
    return false if !currentboxcount
    currentbox = $PokemonStorage.boxes[currentboxcount]
    currentpokemoncount = POKEMONBOXSPRITES[currentboxcount].length - 1
    #currentpokemon = currentbox[currentpokemoncount - 1]
    if currentpokemoncount >= 29
        POKEMONBOXSPRITES.push([])
        return cacheBoxSprite(all)
    end
    POKEMONBOXSPRITES[currentboxcount].push(PokemonBoxIcon.new(nil, nil))
    return cacheBoxSprite(true) if all
end

def addSpecialPokemon(pkmnspecies)
    pkmn = Pokemon.new(pkmnspecies, 5)
    case pkmnspecies
    when :AGUMON, :GABUMON, :PALMON
        pkmn.poke_ball = :PREMIERBALL
        pkmn.owner = Pokemon::Owner.new(0, "Hewdraw", 1, 2)
    when :MAWILE
        GameData::Stat.each_main do |s|
            pkmn.iv[s.id] = 31
            pkmn.ev[s.id] = 252 if [:HP, :ATTACK].include?(s.id)
            pkmn.ev[s.id] = 8 if :SPECIAL_DEFENSE == s.id
        end
        pkmn.moves = [
        Pokemon::Move.new(:IRONHEAD), 
        Pokemon::Move.new(:PLAYROUGH), 
        Pokemon::Move.new(:SWORDSDANCE), 
        Pokemon::Move.new(:KNOCKOFF)
        ]
        pkmn.shiny = true
        pkmn.natural_shiny = true
        pkmn.item = :MAWILITE
        pkmn.ability = :INTIMIDATE
        pkmn.nature = :ADAMANT
        pkmn.makeFemale
        pkmn.poke_ball = :PREMIERBALL
        pkmn.owner = Pokemon::Owner.new(0, "Hewdraw", 1, 2)
    when :B218H301
        pkmn.ability = :SUCTIONCUPS
        pkmn.item = :CHERISHBALL
        pkmn.moves = [Pokemon::Move.new(:SWALLOW), Pokemon::Move.new(:SPITUP), Pokemon::Move.new(:STOCKPILE), Pokemon::Move.new(:BULLETSEED)]
        pkmn.poke_ball = :CHERISHBALL
        pkmn.givePokerus
        pkmn.owner = Pokemon::Owner.new(0, "Shadross", 1, 2)
    when :BELDUM
        GameData::Stat.each_main do |s|
            pkmn.iv[s.id] = 31
        end
        pkmn.shiny = true
        pkmn.natural_shiny = true
        pkmn.poke_ball = :LUXURYBALL
        pkmn.owner = Pokemon::Owner.new(0, "Shadross", 1, 2)
    when :PATAMON, :DEMIDEVIMON
        pkmn.poke_ball = :GENDERBALL
        pkmn.owner = Pokemon::Owner.new(0, "Prof. Claire", 1, 2)
    end
    pbAddPokemon(pkmn, 5)
end