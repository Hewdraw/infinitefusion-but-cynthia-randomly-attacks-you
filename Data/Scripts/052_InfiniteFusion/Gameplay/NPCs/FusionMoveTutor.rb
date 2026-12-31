def pbSpecialTutor(pokemon,legendaries=false)
  retval = true
  tutorUtil = FusionTutorService.new(pokemon)
  pbFadeOutIn {
    scene = MoveRelearner_Scene.new
    screen = MoveRelearnerScreen.new(scene)
    moves = tutorUtil.getCompatibleMoves(legendaries)
    if !moves.empty?
      retval = screen.pbStartScreen(pokemon, moves)
    else
      return false
    end
  }
  return retval
end

def pbShowRareTutorFullList(includeLegendaries = false)
  tutorUtil = FusionTutorService.new(nil)
  tutorUtil.setShowList(true)
  pbFadeOutIn {
    scene = MoveRelearner_Scene.new
    screen = MoveRelearnerScreen.new(scene)
    moves = tutorUtil.getCompatibleMoves(includeLegendaries)
    screen.pbStartScreen(nil, moves)
  }
  return false
end

def pbCheckRareTutorCompatibleMoves(pokemon, includeLeshgendaries)
  tutorUtil = FusionTutorService.new(pokemon)
  return tutorUtil.has_compatible_move(includeLeshgendaries)
end

def showRandomRareMoveConditionExample(legendary = false)
  example = legendary ? getlegendaryConditionExample : getRegularConditionExample
  text = "For example, " + example
  pbMessage(text)
end

def getRegularConditionExample()
  list = [
    _INTL("a Sandslash fusion which has the electric type will be able to learn the move Zing Zap."),
    _INTL("any Pokémon that is both Flying and Fighting type will be able to learn the move Flying Press."),
    _INTL("the move Shadow Bone can only be learned by ghost-type Marowak fusions."),
    _INTL("any Pokémon that is both Ghost and Grass type will be able to learn the move Trick or Treat."),
    _INTL("the move Forest's Curse can only be learned by Ghost/Grass typed Pokémon."),
    _INTL("a grass-type fusion of a spiky Pokémon such as Jolteon will be able to learn the move Spiky Shield."),
    _INTL("only a ground-type fusion of Grimer or Muk will be able to learn the move Shore Up."),
    _INTL("any ice-type fusion that can already learn the move Crabhammer will also be able to learn the move Ice Hammer."),
    _INTL("only water-type fusions of a ninja-like Pokémon such as Ninjask or Zoroark will be able to learn the move Water Shuriken."),
  ]
  return list.sample
end

def getlegendaryConditionExample()
  list = [
    _INTL("any Rotom fusion that can already learn the move Thunder Punch can also be taught the move Plasma Fists."),
    _INTL("only an Electric-type fusion of a legendary Ice-type Pokémon will be able to learn the move Freeze Shock."),
    _INTL("only a Fire-type fusion of a legendary Ice-type Pokémon will be able to learn the move Ice Burn."),
    _INTL("any Pokémon that is both Flying and Dark type will be able to learn the move Oblivion Wing."),
    _INTL("a ground-type fusion of a spiky Pokémon such as Ferrothorn will be able to learn the move Thousand Arrows."),
    _INTL("any steel-type Pokémon that can already learn the move Double Slap will be able to learn Double Iron Bash."),
    _INTL("any Pokémon that is both Fairy and Rock type will be able to learn the move Diamond Storm."),
    _INTL("any water-type Pokémon that can already learn the move Eruption can also be taught the move Steam Eruption"),
  ]
  return list.sample
end

class FusionTutorService

  def has_compatible_move(include_legendaries = false)
    return !getCompatibleMoves(include_legendaries).empty?
  end

  def initialize(pokemon)
    @pokemon = pokemon
    @show_full_list = false
  end

  def setShowList(value)
    @show_full_list = value
  end

  #todo: these moves
  # DRAGONHAMMER
  # FIRELASH
  # BEAKBLAST
  # CHATTER
  # LEAFAGE
  # HEADCHARGE
  # HYPERSPACEHOLE
  # HOLDBACK
  # CELEBRATE
  # HEARTSWAP

  def getCompatibleMoves(includeLegendaries = false)
    compatibleMoves = []
    #normal moves
    if !includeLegendaries
      compatibleMoves << :TERABLAST
      compatibleMoves << :ATTACKORDER if is_fusion_of([:BEEDRILL, :VESPIQUEN])
      compatibleMoves << :FIRSTIMPRESSION if is_fusion_of([:SCYTHER, :SCIZOR, :PINSIR, :FARFETCHD, :TRAPINCH, :VIBRAVA, :FLYGON, :KABUTOPS, :ARMALDO, :KECLEON])
      compatibleMoves << :POLLENPUFF if is_fusion_of([:BUTTERFREE, :CELEBI, :VILEPLUME, :PARASECT, :BRELOOM])
      compatibleMoves << :LUNGE if is_fusion_of([:SPINARAK, :ARIADOS, :JOLTIK, :GALVANTULA, :VENOMOTH, :VOLCARONA, :IRONMOTH, :SLITHERWING, :PINSIR, :PARASECT, :LEDIAN, :DODUO, :DODRIO, :STANTLER])
      compatibleMoves << :DEFENDORDER if is_fusion_of([:BEEDRILL, :VESPIQUEN])
      compatibleMoves << :HEALORDER if is_fusion_of([:BEEDRILL, :VESPIQUEN])
      compatibleMoves << :POWDER if is_fusion_of([:BUTTERFREE, :VENOMOTH, :VOLCARONA, :IRONMOTH, :SLITHERWING, :PARASECT, :BRELOOM])
      compatibleMoves << :TAILGLOW if is_fusion_of([:MAREEP, :FLAAFFY, :AMPHAROS, :LANTURN, :ZEKROM, :RESHIRAM])
      compatibleMoves << :DARKESTLARIAT if is_fusion_of([:SNORLAX, :REGIGIGAS, :POLIWRATH, :MACHAMP, :ELECTIVIRE, :DUSKNOIR, :SWAMPERT, :KROOKODILE, :GOLURK, :THEFORBIDDENONE])
      compatibleMoves << :PARTINGSHOT if is_fusion_of([:MEOWTH, :PERSIAN, :SANDILE, :KROKOROK, :KROOKODILE, :UMBREON])
      compatibleMoves << :TOPSYTURVY if is_fusion_of([:HITMONTOP, :WOBBUFFET])
      compatibleMoves << :CLANGINGSCALES if is_fusion_of([:EKANS, :ARBOK, :GARCHOMP, :FLYGON, :HAXORUS])
      compatibleMoves << :ZINGZAP if is_fusion_of([:PICHU, :PIKACHU, :RAICHU, :VOLTORB, :ELECTRODE]) || (is_fusion_of([:SANDSLASH, :GOLEM]) && hasType(:ELECTRIC))
      compatibleMoves << :PARABOLICCHARGE if is_fusion_of([:PICHU, :PIKACHU, :RAICHU, :MAGNEMITE, :MAGNETON, :MAGNEZONE, :SANDYSHOCKS, :MAREEP, :FLAAFFY, :AMPHAROS, :ELEKID, :ELECTABUZZ, :ELECTIVIRE, :ZAPDOS, :CHINCHOU, :LANTURN, :RAIKOU, :RAGINGBOLT, :KLINK, :KLANG, :KLINKLANG, :ROTOM, :WASHROTOM, :HEATROTOM, :FROSTROTOM, :FANROTOM, :MOWROTOM, :STEREOROTOM, :DRONEROTOM, :BIKEROTOMMIRAIDON, :BIKEROTOMKORAIDON, :BIKEROTOMCYCLIZAR, :PHONEROTOM, :STUNFISK])
      compatibleMoves << :ELECTRIFY if is_fusion_of([:KLINK, :KLANG, :KLINKLANG]) || hasType(:ELECTRIC)
      compatibleMoves << :AROMATICMIST if is_fusion_of([:WEEZING, :BULBASAUR, :IVYSAUR, :VENUSAUR, :CHIKORITA, :BAYLEEF, :MEGANIUM, :GLOOM, :VILEPLUME, :BELLOSSOM, :ROSELIA, :ROSERADE])
      compatibleMoves << :FLORALHEALING if is_fusion_of([:SUNFLORA, :BELLOSSOM, :ROSELIA, :ROSERADE])
      compatibleMoves << :FLYINGPRESS if is_fusion_of([:TORCHIC, :COMBUSKEN, :BLAZIKEN, :FARFETCHD, :HERACROSS]) || (hasType(:FLYING) && hasType(:FIGHTING))
      compatibleMoves << :MATBLOCK if is_fusion_of([:MACHOP, :MACHOKE, :MACHAMP, :TYROGUE, :HITMONLEE, :HITMONCHAN, :HITMONTOP])
      compatibleMoves << :MINDBLOWN if is_fusion_of([:VOLTORB, :ELECTRODE, :EXEGGUTOR])
      compatibleMoves << :SHELLTRAP if is_fusion_of([:MAGCARGO, :FORRETRESS])
      compatibleMoves << :HEATCRASH if is_fusion_of([:BLAZIKEN, :RESHIRAM, :GROUDON, :CHARIZARD, :GOLURK, :REGIGIGAS, :RHYDON, :RHYPERIOR, :SNORLAX])
      compatibleMoves << :SHADOWBONE if is_fusion_of([:MAROWAK]) || hasType(:GHOST)
      compatibleMoves << :SPIRITSHACKLE if is_fusion_of([:BANETTE, :SPIRITOMB, :DUSKNOIR, :SHEDINJA, :COFAGRIGUS])
      compatibleMoves << :TRICKORTREAT if (hasType(:GRASS) && hasType(:GHOST)) || is_fusion_of([:GASTLY, :HAUNTER, :GENGAR, :MIMIKYU, :ZORUA, :ZOROARK])
      compatibleMoves << :TROPKICK if is_fusion_of([:HITMONLEE, :HITMONTOP, :ROSERADE]) || (hasType(:GRASS) && hasType(:FIGHTING))
      compatibleMoves << :NEEDLEARM if (hasType(:GRASS) && (hasType(:ROCK) || hasType(:DARK))) || ((canLearnMove(:SPIKES) || canLearnMove(:STEALTHROCK)) && (canLearnMove(:WOODHAMMER) || (hasType(:GRASS) && canLearnMove(:SANDSTORM))))
      compatibleMoves << :FORESTSCURSE if (hasType(:GRASS) && hasType(:GHOST))
      compatibleMoves << :SPIKYSHIELD if is_fusion_of([:FERROSEED, :FERROTHORN]) || (is_fusion_of([:SANDSLASH, :JOLTEON, :CLOYSTER]) && hasType(:GRASS))
      compatibleMoves << :STRENGTHSAP if is_fusion_of([:ODDISH, :GLOOM, :VILEPLUME, :BELLOSSOM, :HOPPIP, :SKIPLOOM, :JUMPLUFF, :BELLSPROUT, :WEEPINBELL, :VICTREEBEL, :PARAS, :PARASECT, :DRIFBLIM, :BRELOOM])
      compatibleMoves << :SHOREUP if is_fusion_of([:GRIMER, :MUK]) && hasType(:GROUND)
      compatibleMoves << :ICEHAMMER if (canLearnMove(:CRABHAMMER) || canLearnMove(:GRASSHAMMER) || canLearnMove(:HAMMERARM)) && hasType(:ICE)
      compatibleMoves << :MULTIATTACK if is_fusion_of([:ARCEUS, :MEW, :GENESECT, :THEFORBIDDENONE])
      compatibleMoves << :REVELATIONDANCE if is_fusion_of([:KECLEON, :BELLOSSOM, :CLEFAIRY, :CLEFABLE, :CLEFFA])
      compatibleMoves << :BANEFULBUNKER if is_fusion_of([:TENTACOOL, :TENTACRUEL, :NIDORINA, :NIDORINO, :NIDOQUEEN, :NIDOKING, :GRIMER, :MUK, :QWILFISH])
      compatibleMoves << :INSTRUCT if is_fusion_of([:CHIMCHAR, :MONFERNO, :INFERNAPE, :KADABRA, :ALAKAZAM, :SLOWKING])
      compatibleMoves << :PSYCHICTERRAIN if hasType(:PSYCHIC)
      compatibleMoves << :GRASSYTERRAIN if hasType(:GRASS)
      compatibleMoves << :MISTYTERRAIN if hasType(:FAIRY)
      compatibleMoves << :ELECTRICTERRAIN if hasType(:ELECTRIC)
      compatibleMoves << :SPEEDSWAP if is_fusion_of([:PIKACHU, :RAICHU, :ABRA, :KADABRA, :ALAKAZAM, :PORYGON, :PORYGON2, :PORYGONZ, :MEWTWO, :MEW, :JOLTIK, :GALVANTULA])
      compatibleMoves << :ACCELEROCK if is_fusion_of([:AERODACTYL, :KABUTOPS, :ANORITH, :ARMALDO]) || (hasType(:ROCK) && (canLearnMove(:QUICKATTACK) || canLearnMove(:EXTREMESPEED)))
      compatibleMoves << :ANCHORSHOT if (is_fusion_of([:EMPOLEON, :STEELIX, :BELDUM, :METANG, :METAGROSS, :KLINK, :KLINKLANG, :KLANG, :ARON, :LAIRON, :AGGRON]) && hasType(:WATER)) || (is_fusion_of([:LAPRAS, :WAILORD, :KYOGRE]) && hasType(:STEEL))
      compatibleMoves << :SPARKLINGARIA if (is_fusion_of([:JYNX, :JIGGLYPUFF, :WIGGLYTUFF, :SCREAMTAIL]) && hasType(:WATER)) || is_fusion_of([:LAPRAS])
      compatibleMoves << :WATERSHURIKEN if is_fusion_of([:NINJASK, :LUCARIO, :ZOROARK, :BISHARP]) && hasType(:WATER)
      compatibleMoves << :CHLOROBLAST if canLearnMove(:EXPLOSION) || canLearnMove(:SELFDESTRUCT)
      compatibleMoves << :STRANGESTEAM if is_fusion_of([:WEEZING]) || (hasType(:FAIRY) && hasType(:POISON))
      compatibleMoves << :CHILLYRECEPTION if hasType(:ICE) || is_fusion_of([:SLOWKING])
      compatibleMoves << :GREATESTMETRONOME if canLearnMove(:METRONOME) || is_fusion_of([:MISSINGNO])
      compatibleMoves << :SUPERCELLSLAM if hasType(:ELECTRIC)
      compatibleMoves << :FLIPTURN if (hasType(:WATER) && (canLearnMove(:UTURN) || canLearnMove(:VOLTSWITCH))) || is_fusion_of([:MILOTIC, :GYARADOS, :CORSOLA, :STARMIE])
      compatibleMoves << :WAVECRASH if canLearnMove(:WATERFALL)
      compatibleMoves << :ICESPINNER if hasType(:ICE) || canLearnMove(:RAPIDSPIN)
      compatibleMoves << :BLOODMOON if is_fusion_of([:URSARING])
      compatibleMoves << :STONEAXE if (hasType(:ROCK) && canLearnMove(:STEALTHROCK)) || is_fusion_of([:HAXORUS])
      compatibleMoves << :DRAGONHAMMER if hasType(:DRAGON)
      compatibleMoves << :ARMORCANNON if (hasType(:PSYCHIC) && canLearnMove(:OVERHEAT)) || (hasType(:FIRE) && (hasType(:ROCK) || hasType(:STEEL)))
      compatibleMoves << :BITTERBLADE if (hasType(:GHOST) && (hasType(:FIGHTING)) || hasType(:FIRE)) || canLearnMove(:LEECHLIFE) || is_fusion_of([:HONEDGE, :DOUBLADE, :AEGISLASH])
      compatibleMoves << :ROCKWRECKER if hasType(:ROCK)
      compatibleMoves << :BARBBARRAGE if hasType(:POISON) && canLearnMove(:TOXIC)
      compatibleMoves << :CEASELESSEDGE if (hasType(:DARK) && (hasType(:ROCK) || hasType(:WATER))) || is_fusion_of([:HAXORUS, :THEFORBIDDENONE])
      compatibleMoves << :ESPERWING if hasType(:PSYCHIC) && canLearnMove(:WINGATTACK)
      compatibleMoves << :VICTORYDANCE if canLearnMove(:QUIVERDANCE) || is_fusion_of([:MELOETTA_P, :MELOETTA_A, :VOCALLEEK, :VOCALCELL, :VOCALDRILL])
      compatibleMoves << :QUIVERDANCE if is_fusion_of([:MELOETTA_P, :MELOETTA_A, :VOCALLEEK, :VOCALCELL, :VOCALDRILL])
      compatibleMoves << :TERRAINPULSE if canLearnMove(:WEATHERBALL)
      compatibleMoves << :FICKLEBEAM if is_fusion_of([:HYDREIGON, :IRONJUGULIS, :DODRIO, :MAGNETON, :MAGNEZONE, :SANDYSHOCKS, :EXEGGUTOR, :DUGTRIO, :PROBOPASS, :MOLTRES])
      compatibleMoves << :SPINOUT if hasType(:STEEL) && canLearnMove(:RAPIDSPIN)
      compatibleMoves << :JETPUNCH if hasType(:WATER) && canLearnMove(:EXTREMESPEED)
      compatibleMoves << :GLAIVERUSH if (hasType(:DRAGON) && canLearnMove(:CLOSECOMBAT)) || canLearnMove(:OUTRAGE)
      compatibleMoves << :MORTALSPIN if hasType(:POISON) && canLearnMove(:RAPIDSPIN)
      compatibleMoves << :MAKEITRAIN if canLearnMove(:PAYDAY)
      compatibleMoves << :SALTCURE if hasType(:ROCK) && (canLearnMove(:SHADOWBALL) || canLearnMove(:SHADOWCLAW) || canLearnMove(:SMELLINGSALTS))
      compatibleMoves << :FLOWERTRICK if canLearnMove(:LEAFBLADE)
      compatibleMoves << :TORCHSONG if canLearnMove(:BLAZEKICK)
      compatibleMoves << :AQUASTEP if canLearnMove(:MUDDYWATER)
      compatibleMoves << :MATCHAGOTCHA if hasType(:GRASS) && canLearnMove(:SCALD)
      compatibleMoves << :DRACOMETEOR if hasType(:DRAGON)
      compatibleMoves << :HEADSMASH if hasType(:ROCK)
      compatibleMoves << :VOLTTACKLE if hasType(:ELECTRIC) || is_fusion_of([:SWELLOW])
      compatibleMoves << :BRAVEBIRD if hasType(:FLYING)
      compatibleMoves << :DRILLPECK if canLearnMove(:PECK)
      compatibleMoves << :WOODHAMMER if hasType(:GRASS)
      compatibleMoves << :DOUBLEEDGE if hasType(:NORMAL)
      compatibleMoves << :SUBMISSION if hasType(:FIGHTING)
      compatibleMoves << :FLAREBLITZ if hasType(:FIRE)
      compatibleMoves << :PSYCHICFANGS if hasType(:PSYCHIC)
      compatibleMoves << :AURORAVEIL if (canLearnMove(:HAIL) || canLearnMove(:SNOWSCAPE)) && canLearnMove(:REFLECT) && canLearnMove(:LIGHTSCREEN)
      compatibleMoves << :AQUAJET if is_fusion_of([:STARMIE])
      compatibleMoves << :ZENHEADBUTT if is_fusion_of([:STARMIE])
      compatibleMoves << :LIQUIDATION if is_fusion_of([:STARMIE])
      compatibleMoves << :SHELLSMASH if is_fusion_of([:BLASTOISE, :TORTERRA])
      compatibleMoves << :LAVAPLUME if hasType(:FIRE)
      compatibleMoves << :SCALESHOT if is_fusion_of([:SEVIPER, :KECLEON]) || hasType(:DRAGON) || canLearnMove(:ARMTHRUST) || canLearnMove(:BARRAGE) || canLearnMove(:BONERUSH) || canLearnMove(:BULLETSEED) || canLearnMove(:COMETPUNCH) || canLearnMove(:DOUBLESLAP) || canLearnMove(:FURYATTACK) || canLearnMove(:FURYSWIPES) || canLearnMove(:ICICLESPEAR) || canLearnMove(:PINMISSILE) || canLearnMove(:ROCKBLAST) || canLearnMove(:SPIKECANNON) || canLearnMove(:TAILSLAP) || canLearnMove(:WATERSHURIKEN) || canLearnMove(:MACHINEGUNJAB) || canLearnMove(:GIGADESTRUCTION) || canLearnMove(:THORNTHROW) || canLearnMove(:NEEDLESPRAY) || canLearnMove(:LIGHTSPEEDJABBING) || canLearnMove(:JEWELOFHEART)
      compatibleMoves << :POWERGEM if hasType(:ROCK)
      compatibleMoves << :RAPIDSPIN if is_fusion_of([:DUSKNOIR])
      compatibleMoves << :HYPERFANG if is_fusion_of([:FERALIGATR])
      compatibleMoves << :AURASPHERE if canLearnMove(:FOCUSBLAST)
      compatibleMoves << :APPLEACID if is_fusion_of([:EXEGGUTOR, :ALOLAEXEGGUTOR])
      #compatibleMoves << :GRAVAPPLE if is_fusion_of([:EXEGGUTOR, :ALOLAEXEGGUTOR])
      compatibleMoves << :DECORATE if hasType(:FAIRY)
      compatibleMoves << :GRASSYGLIDE if is_fusion_of([:CELEBI])
      compatibleMoves << :SWORDSDANCE if is_fusion_of([:DIANCIE, :MAGEARNA])
      compatibleMoves << :FISHIOUSREND if is_fusion_of([:SHARPEDO])
      compatibleMoves << :BODYPRESS if is_fusion_of([:THEFORBIDDENONE, :REGIROCK]) || (hasType(:ROCK) && hasType(:DRAGON))
      compatibleMoves << :METEORASSAULT if is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :EXPANDINGFORCE if is_fusion_of([:THEFORBIDDENONE]) || canLearnMove(:PSYCHIC)
      compatibleMoves << :ERUPTION if is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :INFERNALPARADE if is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :LUMINACRASH if is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :AXEKICK if is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :WAVEYWAVE if is_fusion_of([:EEVEE, :VAPOREON, :FLAREON, :JOLTEON, :ESPEON, :UMBREON, :GLACEON, :LEAFEON]) && hasType(:SOUND)
      compatibleMoves << :MISTYMIST if is_fusion_of([:EEVEE, :VAPOREON, :FLAREON, :JOLTEON, :ESPEON, :UMBREON, :GLACEON, :LEAFEON]) && hasType(:QMARKS)
      compatibleMoves << :BLAMMYBLAM if is_fusion_of([:EEVEE, :VAPOREON, :FLAREON, :JOLTEON, :ESPEON, :UMBREON, :GLACEON, :LEAFEON]) && hasType(:GUN)
      compatibleMoves << :NASTYPLOT if is_fusion_of([:GARCHOMP])
      compatibleMoves << :VACUUMWAVE if is_fusion_of([:GARCHOMP])
      compatibleMoves << :VIBRATO if canLearnMove(:UPROAR)
      compatibleMoves << :SONICBOOM if is_fusion_of([:LATIAS, :LATIOS]) || canLearnMove(:METALSOUND) || hasType(:SOUND)
      compatibleMoves << :METEORBEAM if is_fusion_of([:METAGROSS, :STARMIE, :DIANCIE, :CLEFFA, :CLEFAIRY, :CLEFABLE, :MEW, :JIRACHI, :GEODUDE, :GRAVELER, :GOLEM, :RAYQUAZA, :DEOXYS, :ARCEUS, :AERODACTYL, :IRONTHORNS, :LUNATONE, :SOLROCK, :MINIOR, :OMANYTE, :OMASTAR, :NOSEPASS, :PROBOPASS, :IRONJUGULIS, :CARBINK, :AMPHAROS])
      compatibleMoves << :ROULETTE if canLearnMoveType(:GUN)
      compatibleMoves << :DOOM if is_fusion_of([:AXEW, :FRAXURE, :HAXORUS])
      compatibleMoves << :PLAYROUGH if is_fusion_of([:EEVEE, :FLAREON, :JOLTEON, :VAPOREON, :LEAFEON, :GLACEON, :ESPEON, :UMBREON, :SYLVEON])
      compatibleMoves << :ROOST if is_fusion_of([:HYDREIGON, :IRONJUGULIS, :BEEDRILL, :VESPIQUEN])
      compatibleMoves << :FAKEOUT if is_fusion_of([:ZANGOOSE])
      compatibleMoves << :POWERWHIP if is_fusion_of([:SEVIPER, :KECLEON])
      compatibleMoves << :HYPNOSIS if is_fusion_of([:SPOINK, :GRUMPIG])
      compatibleMoves << :ALLYSWITCH if is_fusion_of([:SPOINK, :GRUMPIG])
      compatibleMoves << :COUNTER if is_fusion_of([:REGIROCK])
      compatibleMoves << :MIRRORCOAT if is_fusion_of([:REGICE])
      compatibleMoves << :METALBURST if is_fusion_of([:REGISTEEL])
      compatibleMoves << :MYSTICALFIRE if is_fusion_of([:LATIAS, :LATIOS])
      compatibleMoves << :WISH if is_fusion_of([:LATIOS])
      compatibleMoves << :VOLTSWITCH if is_fusion_of([:PORYGON, :PORYGON2, :PORYGONZ])
      compatibleMoves << :SELFDESTRUCT if is_fusion_of([:PORYGON, :PORYGON2, :PORYGONZ])
      compatibleMoves << :GREATESTROULETTE if is_fusion_of([:MISSINGNO])
      compatibleMoves << :KNIFE if is_fusion_of([:MISSINGNO])
      compatibleMoves << :BLAZINGTORQUE if canLearnMove(:ROLLOUT) || canLearnMove(:UTURN) || canLearnMove(:RAPIDSPIN)
      compatibleMoves << :WICKEDTORQUE if canLearnMove(:ROLLOUT) || canLearnMove(:UTURN) || canLearnMove(:RAPIDSPIN)
      compatibleMoves << :NOXIOUSTORQUE if canLearnMove(:ROLLOUT) || canLearnMove(:UTURN) || canLearnMove(:RAPIDSPIN)
      compatibleMoves << :COMBATTORQUE if canLearnMove(:ROLLOUT) || canLearnMove(:UTURN) || canLearnMove(:RAPIDSPIN)
      compatibleMoves << :MAGICALTORQUE if canLearnMove(:ROLLOUT) || canLearnMove(:UTURN) || canLearnMove(:RAPIDSPIN)
      compatibleMoves << :POPULATIONBOMB if is_fusion_of([:KANGASKHAN, :DODUO, :DODRIO, :SOLOSIS, :DUOSION, :REUNICLUS, :KOFFING, :WEEZING, :ALOLAWEEZING, :MAGNEMITE, :MAGNETON, :MAGNEZONE, :DIGLETT, :DUGTRIO, :ALOLADIGLETT, :ALOLADUGTRIO, :DEINO, :ZWEILOUS, :HYDREIGON, :BELDUM, :METANG, :METAGROSS, :VESPIQUEN, :EXEGGCUTE, :EXEGGUTOR, :ALOLAEXEGGUTOR, :SPIRITOMB])
      compatibleMoves << :BARRAGE if is_fusion_of([:MIMEJR, :MRMIME, :MRRIME, :GALARMRMIME, :KANTOMRRIME, :VOLTORB, :ELECTRODE, :HISUIVOLTORB, :HISUIELECTRODE, :RIOLU, :LUCARIO, :SENTRET, :FURRET, :SQUIRTLE, :WARTORTLE, :BLASTOISE])
    end
    if includeLegendaries
      #legendary moves (only available after a certain trigger, maybe a different npc)
      compatibleMoves << :HYPERSPACEFURY if is_fusion_of([:GIRATINA, :PALKIA, :DIALGA, :ARCEUS, :THEFORBIDDENONE])
      compatibleMoves << :COREENFORCER if is_fusion_of([:GIRATINA, :PALKIA, :DIALGA, :RAYQUAZA, :THEFORBIDDENONE])
      compatibleMoves << :PLASMAFISTS if is_fusion_of([:ELECTABUZZ, :ELECTIVIRE, :ZEKROM]) || (is_fusion_of([:ROTOM, :WASHROTOM, :HEATROTOM, :FROSTROTOM, :FANROTOM, :MOWROTOM, :STEREOROTOM, :DRONEROTOM, :BIKEROTOMMIRAIDON, :BIKEROTOMKORAIDON, :BIKEROTOMCYCLIZAR, :PHONEROTOM]) && canLearnMove(:THUNDERPUNCH))
      compatibleMoves << :LIGHTOFRUIN if is_fusion_of([:ARCEUS, :MEW, :CELEBI, :JIRACHI, :THEFORBIDDENONE])
      compatibleMoves << :FLEURCANNON if is_fusion_of([:GARDEVOIR, :GALLADE, :IRONVALIANT, :SYLVEON, :WIGGLYTUFF, :SCREAMTAIL, :DIANCIE, :MAGEARNA, :THEFORBIDDENONE])
      compatibleMoves << :NATURESMADNESS if is_fusion_of([:CELEBI, :KYOGRE, :GROUDON, :ABSOL, :THEFORBIDDENONE])
      compatibleMoves << :GEOMANCY if is_fusion_of([:CELEBI])
      compatibleMoves << :VCREATE if is_fusion_of([:ENTEI, :GOUGINGFIRE, :HOOH, :TYPHLOSION])
      compatibleMoves << :MAGMASTORM if is_fusion_of([:MAGCARGO, :TYPHLOSION, :MAGMORTAR, :MAGMAR, :ENTEI, :GOUGINGFIRE, :GROUDON]) || canLearnMove(:ERUPTION)
      compatibleMoves << :SEARINGSHOT if canLearnMove(:LAVAPLUME) || is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :OBLIVIONWING if is_fusion_of([:MURKROW, :HONCHKROW]) || (hasType(:DARK) && hasType(:FLYING))
      compatibleMoves << :MOONGEISTBEAM if (is_fusion_of([:CLEFFA, :CLEFAIRY, :CLEFABLE]) && hasType(:DARK)) || is_fusion_of([:DARKRAI, :MISDREAVUS, :MISMAGIUS, :FLUTTERMANE, :THEFORBIDDENONE])
      compatibleMoves << :SPECTRALTHIEF if is_fusion_of([:HAUNTER, :GENGAR, :BANETTE, :GIRATINA, :HONEDGE, :DOUBLADE, :AEGISLASH])
      compatibleMoves << :SEEDFLARE if is_fusion_of([:JUMPLUFF, :SUNFLORA, :TURTWIG, :GROTLE, :TORTERRA, :CELEBI])
      compatibleMoves << :LANDSWRATH if is_fusion_of([:GROUDON, :THEFORBIDDENONE])
      compatibleMoves << :THOUSANDARROWS if is_fusion_of([:SANDSLASH, :JOLTEON, :FERROTHORN]) && hasType(:GROUND)
      compatibleMoves << :THOUSANDWAVES if is_fusion_of([:STUNFISK, :QUAGSIRE, :SWAMPERT])
      compatibleMoves << :FREEZESHOCK if is_fusion_of([:KYUREM, :ARTICUNO]) && hasType(:ELECTRIC)
      compatibleMoves << :ICEBURN if is_fusion_of([:KYUREM, :ARTICUNO]) && hasType(:FIRE)
      compatibleMoves << :RELICSONG if is_fusion_of([:JYNX, :LAPRAS, :JIGGLYPUFF, :WIGGLYTUFF, :SCREAMTAIL, :MISDREAVUS, :MISMAGIUS, :FLUTTERMANE])
      compatibleMoves << :HAPPYHOUR if is_fusion_of([:MEOWTH, :JIRACHI, :DELIBIRD, :IRONBUNDLE, :MUNCHLAX, :SNORLAX, :PIKACHU, :RAICHU])
      compatibleMoves << :HOLDHANDS if is_fusion_of([:CHARMANDER, :BULBASAUR, :SQUIRTLE, :PIKACHU, :TOGEPI])
      compatibleMoves << :PRISMATICLASER if (is_fusion_of([:LANTURN, :AMPHAROS, :HOOH, :DEOXYS, :MEWTWO, :MEW]) && hasType(:PSYCHIC)) || is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :PHOTONGEYSER if (is_fusion_of([:LANTURN, :AMPHAROS, :HOOH, :MEW, :MEWTWO, :DEOXYS]) && hasType(:PSYCHIC)) || is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :LUNARDANCE if is_fusion_of([:CLEFAIRY, :CLEFABLE, :STARYU, :STARMIE])
      compatibleMoves << :DIAMONDSTORM if ((hasType(:FAIRY) && hasType(:ROCK)) || (hasType(:ROCK) && hasType(:STEEL))) || is_fusion_of([:DIALGA, :STEELIX])
      compatibleMoves << :SUNSTEELSTRIKE if is_fusion_of([:CHARIZARD, :VOLCARONA, :IRONMOTH, :SLITHERWING, :FLAREON, :NINETALES, :ENTEI, :GOUGINGFIRE, :HOOH, :RAPIDASH]) && hasType(:STEEL)
      compatibleMoves << :DOUBLEIRONBASH if canLearnMove(:DOUBLESLAP) && hasType(:STEEL)
      compatibleMoves << :STEAMERUPTION if (canLearnMove(:ERUPTION) && hasType(:WATER)) || is_fusion_of([:BLASTOISE, :MACHINEDRAMON])
      compatibleMoves << :SECRETSWORD if is_fusion_of([:HONEDGE, :DOUBLADE, :AEGISLASH, :GARDEVOIR, :GALLADE, :IRONVALIANT, :FARFETCHD, :ABSOL, :BISHARP, :DIANCIE, :MAGEARNA])
      compatibleMoves << :SHADOWFORCE if canLearnMove(:PHANTOMFORCE) || is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :THUNDEROUSKICK if hasType(:ELECTRIC) && hasType(:FIGHTING)
      compatibleMoves << :FREEZINGGLARE if (hasType(:ICE) && hasType(:PSYCHIC)) || is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :FIERYWRATH if (hasType(:DARK) && hasType(:FIRE)) || is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :HYDROSTEAM if (hasType(:WATER) && canLearnMove(:SUNNYDAY)) || canLearnMove(:SCALD) || is_fusion_of([:BLASTOISE, :MACHINEDRAMON])
      compatibleMoves << :THUNDERCLAP if hasType(:ELECTRIC) && canLearnMove(:SUCKERPUNCH)
      compatibleMoves << :BURNINGBULWARK if hasType(:FIRE) && canLearnMove(:PROTECT)
      compatibleMoves << :AEROBLAST if ((hasType(:WATER) || hasType(:PSYCHIC)) && canLearnMove(:HURRICANE)) || is_fusion_of([:ZAPDOS, :ARTICUNO, :MOLTRES, :GALARZAPDOS, :GALARARTICUNO, :GALARMOLTRES])
      compatibleMoves << :MIGHTYCLEAVE if hasType(:ROCK)
      compatibleMoves << :PSYBLADE if hasType(:PSYCHIC) || hasType(:ELECTRIC)
      compatibleMoves << :TACHYONCUTTER if hasType(:STEEL)
      compatibleMoves << :BEHEMOTHBASH if canLearnMove(:IRONHEAD) && canLearnMove(:IRONDEFENSE)
      compatibleMoves << :BEHEMOTHBLADE if (canLearnMove(:IRONHEAD) && canLearnMove(:SWORDSDANCE)) || is_fusion_of([:DIANCIE, :MAGEARNA])
      compatibleMoves << :MYSTICALPOWER if (hasType(:PSYCHIC) && canLearnMove(:CHARGEBEAM)) || is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :PSYCHOBOOST if (hasType(:PSYCHIC) && canLearnMove(:PSYCHIC)) || is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :DRAGONASCENT if (hasType(:FLYING) && canLearnMove(:OUTRAGE)) || (hasType(:DRAGON) && canLearnMove(:CLOSECOMBAT))
      compatibleMoves << :PRECIPICEBLADES if hasType(:ROCK) && canLearnMove(:ERUPTION)
      compatibleMoves << :ORIGINPULSE if hasType(:WATER) && (canLearnMove(:WATERSPOUT) || canLearnMove(:HYDROCANNON))
      compatibleMoves << :DARKVOID if (hasType(:DARK) && canLearnMove(:HYPNOSIS)) || is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :DYNAMAXCANNON if (hasType(:POISON) && canLearnMove(:DRAGONPULSE)) || (hasType(:DRAGON) && canLearnMove(:SLUDGEBOMB)) || is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :IVYCUDGEL if hasType(:GRASS) || hasType(:ROCK) || hasType(:FIRE) || hasType(:WATER) || hasType(:QMARKS)
      compatibleMoves << :COLLISIONCOURSE if (hasType(:DRAGON) && hasType(:FIGHTING)) || is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :ELECTRODRIFT if hasType(:DRAGON) && hasType(:ELECTRIC)
      compatibleMoves << :RUINATION if hasType(:DARK) || is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :JUNGLEHEALING if hasType(:GRASS)
      compatibleMoves << :SPACIALREND if (hasType(:WATER) && hasType(:DRAGON)) || is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :SACREDFIRE if is_fusion_of([:ENTEI, :SUICUNE, :RAIKOU, :GOUGINGFIRE, :WALKINGWAKE, :RAGINGBOLT])
      compatibleMoves << :WILDBOLTSTORM if hasType(:ELECTRIC)
      compatibleMoves << :BLEAKWINDSTORM if hasType(:FLYING)
      compatibleMoves << :SANDSEARSTORM if hasType(:GROUND)
      compatibleMoves << :SPRINGTIDESTORM if hasType(:FAIRY)
      compatibleMoves << :SACREDSWORD if is_fusion_of([:DIANCIE, :MAGEARNA])
      compatibleMoves << :CRUSHGRIP if is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :DOOMDESIRE if is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :ASTRALBARRAGE if is_fusion_of([:THEFORBIDDENONE]) || (hasType(:GHOST) && hasType(:PSYCHIC))
      compatibleMoves << :HYPERSPACEHOLE if is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :JUDGMENT if is_fusion_of([:THEFORBIDDENONE, :BIDOOF, :BIBAREL])
      compatibleMoves << :LUSTERPURGE if is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :MINDBLOWN if is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :PSYSTRIKE if is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :THUNDERCAGE if is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :MIKUMIKUBEAM if is_fusion_of([:THEFORBIDDENONE])
      compatibleMoves << :SOPRANO if hasType(:SOUND) || canLearnMove(:BOOMBURST)
      compatibleMoves << :JARONA if hasType(:GRASS)
      compatibleMoves << :KNIFEPLUS if is_fusion_of([:MAWILE])
      compatibleMoves << :KNIFEFAN if is_fusion_of([:MAWILE])
      compatibleMoves << :PETALDANCEPLUS if is_fusion_of([:MAWILE])
      compatibleMoves << :PRECIPICEBLADESPLUS if is_fusion_of([:MAWILE])
      compatibleMoves << :CRYSTALBARRAGE if is_fusion_of([:SABLEYE, :SHADOWSABLEYE])
      compatibleMoves << :BOARDREND if is_fusion_of([:SABLEYE, :SHADOWSABLEYE])
      compatibleMoves << :SANGUINESLASH if is_fusion_of([:SABLEYE, :SHADOWSABLEYE])
      compatibleMoves << :CRYSTALNOVA if is_fusion_of([:SABLEYE, :SHADOWSABLEYE])
      compatibleMoves << :TERASTARSTORM if is_fusion_of([:STARYU, :STARMIE])
      compatibleMoves << :MISTYMIST if is_fusion_of([:MISSINGNO])
      compatibleMoves << :MAXHYSTERIA if is_fusion_of([:MISSINGNO])
      compatibleMoves << :DIGITALIZEOFSOUL if is_fusion_of([:MISSINGNO])
      compatibleMoves << :NULLANDVOICD if is_fusion_of([:MISSINGNO])
      compatibleMoves << :CHAOSFLARE if is_fusion_of([:MISSINGNO])
      compatibleMoves << :MESMERIZER if is_fusion_of([:MISSINGNO])
      compatibleMoves << :ASTRALBARRAGE if hasType(:GHOST) && hasType(:PSYCHIC)
      compatibleMoves << :GLACIALLANCE if hasType(:ICE) && hasType(:PSYCHIC)
    end
    return compatibleMoves
  end

  def is_fusion_of(pokemonList)
    pokemonList = [pokemonList] if !pokemonList.is_a?(Array)
    return true if @show_full_list
    for fusionPokemon in pokemonList
      if @pokemon.isFusionOf(fusionPokemon)
        return true
      end
    end
    return false
  end

  def hasType(type)
    return true if @show_full_list
    return true if @pokemon.hasType?(type)
    @pokemon.materials.each do |material|
      return true if GameData::Species.get(material).hasType?(type)
    end
    return false
  end

  def canLearnMove(move)
    return true if @show_full_list
    return @pokemon.compatible_with_move?(move)
  end

  def canLearnMoveType(type)
    return true if @show_full_list
    GameData::Move.each do |move|
      next unless move.type == type
      return true if @pokemon.compatible_with_move?(move)
    end
    return false
  end
end



