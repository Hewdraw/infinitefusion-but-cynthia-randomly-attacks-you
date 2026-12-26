class PokeBattle_Battle
  #=============================================================================
  # Shifting a battler to another position in a battle larger than double
  #=============================================================================
  def pbCanShift?(idxBattler)
    return false if pbSideSize(0)<=2 && pbSideSize(1)<=2   # Double battle or smaller
    idxOther = -1
    case pbSideSize(idxBattler)
    when 1
      return false   # Only one battler on that side
    when 2
      idxOther = (idxBattler+2)%4
    when 3
      return false if idxBattler==2 || idxBattler==3   # In middle spot already
      idxOther = ((idxBattler%2)==0) ? 2 : 3
    end
    return false if @battlers[idxBattler].effects[PBEffects::Commander] || 
                    @battlers[idxOther].effects[PBEffects::Commander]
    return false if pbGetOwnerIndexFromBattlerIndex(idxBattler)!=pbGetOwnerIndexFromBattlerIndex(idxOther)
    return true
  end

  def pbRegisterShift(idxBattler)
    @choices[idxBattler][0] = :Shift
    @choices[idxBattler][1] = 0
    @choices[idxBattler][2] = nil
    return true
  end

  #=============================================================================
  # Calling at a battler
  #=============================================================================
  def pbRegisterCall(idxBattler)
    @choices[idxBattler][0] = :Call
    @choices[idxBattler][1] = 0
    @choices[idxBattler][2] = nil
    return true
  end

  def pbCall(idxBattler)
    battler = @battlers[idxBattler]
    trainerName = pbGetOwnerName(idxBattler)
    pbDisplay(_INTL("{1} called {2}!",trainerName,battler.pbThis(true)))
    pbDisplay(_INTL("{1}!",battler.name))
    if battler.shadowPokemon?
      if battler.inHyperMode?
        battler.pokemon.hyper_mode = false
        battler.pokemon.adjustHeart(-300)
        pbDisplay(_INTL("{1} came to its senses from the Trainer's call!",battler.pbThis))
      else
        pbDisplay(_INTL("But nothing happened!"))
      end
    elsif battler.status == :SLEEP
      battler.pbCureStatus
    elsif battler.pbCanRaiseStatStage?(:ACCURACY,battler)
      battler.pbRaiseStatStage(:ACCURACY,1,battler)
    else
      pbDisplay(_INTL("But nothing happened!"))
    end
  end

  #=============================================================================
  # Choosing to Mega Evolve a battler
  #=============================================================================
  def pbHasMegaRing?(idxBattler)
    return true if !pbOwnedByPlayer?(idxBattler)   # Assume AI trainer have a ring
    Settings::MEGA_RINGS.each { |item| return true if $PokemonBag.pbHasItem?(item) }
    return false
  end

  def pbGetMegaRingName(idxBattler)
    if pbOwnedByPlayer?(idxBattler)
      Settings::MEGA_RINGS.each do |item|
        return GameData::Item.get(item).name if $PokemonBag.pbHasItem?(item)
      end
    end
    # NOTE: Add your own Mega objects for particular NPC trainers here.
#    if pbGetOwnerFromBattlerIndex(idxBattler).trainer_type == :BUGCATCHER
#      return "Mega Net"
#    end
    return _INTL("Mega Ring")
  end

  def pbCanMegaEvolve?(idxBattler)
    return false if pbOwnedByPlayer?(idxBattler)
    # return false if $game_switches[Settings::NO_MEGA_EVOLUTION]
    return false if !@battlers[idxBattler].hasMega?
    return false if wildBattle? && opposes?(idxBattler)
    # return true if $DEBUG && Input.press?(Input::CTRL)
    # return false if @battlers[idxBattler].effects[PBEffects::SkyDrop]>=0
    return false if !pbHasMegaRing?(idxBattler)
    side  = @battlers[idxBattler].idxOwnSide
    owner = pbGetOwnerIndexFromBattlerIndex(idxBattler)
    return true
  end

  def pbRegisterMegaEvolution(idxBattler)
    side  = @battlers[idxBattler].idxOwnSide
    owner = pbGetOwnerIndexFromBattlerIndex(idxBattler)
    @megaEvolution[side][owner] = idxBattler
  end

  def pbUnregisterMegaEvolution(idxBattler)
    side  = @battlers[idxBattler].idxOwnSide
    owner = pbGetOwnerIndexFromBattlerIndex(idxBattler)
    @megaEvolution[side][owner] = -1 if @megaEvolution[side][owner]==idxBattler
  end

  def pbToggleRegisteredMegaEvolution(idxBattler)
    side  = @battlers[idxBattler].idxOwnSide
    owner = pbGetOwnerIndexFromBattlerIndex(idxBattler)
    if @megaEvolution[side][owner]==idxBattler
      @megaEvolution[side][owner] = -1
    else
      @megaEvolution[side][owner] = idxBattler
    end
  end

  def pbRegisteredMegaEvolution?(idxBattler)
    side  = @battlers[idxBattler].idxOwnSide
    owner = pbGetOwnerIndexFromBattlerIndex(idxBattler)
    return @megaEvolution[side][owner]==idxBattler
  end

  #=============================================================================
  # Mega Evolving a battler
  #=============================================================================
  def pbMegaEvolve(idxBattler, force=false)
    battler = @battlers[idxBattler]
    return if !battler || !battler.pokemon
    if !force
      return if !battler.hasMega? || battler.mega?
    end
    trainerName = pbGetOwnerName(idxBattler)
    # Break Illusion
    if battler.hasActiveAbility?(:ILLUSION)
      BattleHandlers.triggerTargetAbilityOnHit(battler.ability,battler,nil,nil,self)
    end
    # Mega Evolve
    if !force
      case battler.pokemon.species
      when :RAYQUAZA, :RAYQUAZAROTOM   # Rayquaza
        pbDisplay(_INTL("{1}'s fervent wish has reached {2}!",trainerName,battler.pbThis))
      when :CREEPER
        pbDisplay(_INTL("{1} got charged by its {2}!",
           battler.pbThis,battler.itemName))
      else
        pbDisplay(_INTL("{1}'s {2} is reacting to {3}'s {4}!",
           battler.pbThis,battler.itemName,trainerName,pbGetMegaRingName(idxBattler)))
      end
    end
    pbCommonAnimation("MegaEvolution",battler)
    tempspecies = ("MEGA" + battler.pokemon.species.to_s)
    tempspecies += "Z" if battler.itemName[-5..-1] == "ite Z"
    tempspecies += "ZZ" if battler.itemName[-6..-1] == "ite ZZ"
    tempspecies = ("MEGAFORCED" + battler.pokemon.species.to_s) if battler.pokemon.species == :SHADOWBLASTOISE && battler.hasActiveAbility?([:FORCEDEVOLUTION, :FORCEDEVOLUTIONPLUS])
    battleTransForm(battler, tempspecies.to_sym)
    pbCommonAnimation("MegaEvolution2",battler)
    megaName = battler.pokemon.megaName
    megaName = _INTL("Mega {1}", battler.pokemon.speciesName) if nil_or_empty?(megaName)
    pbDisplay(_INTL("{1} has Mega Evolved into {2}!",battler.pbThis,megaName))
    side  = battler.idxOwnSide
    owner = pbGetOwnerIndexFromBattlerIndex(idxBattler)
    @megaEvolution[side][owner] = -2 if !force
    if battler.isSpecies?(:MEGAGENGAR) && battler.mega?
      battler.effects[PBEffects::Telekinesis] = 0
    end
    # Trigger ability
    battler.pbEffectsOnSwitchIn
    @battleAI.pbDefaultChooseEnemyCommand(idxBattler) if !battler.pbOwnedByPlayer?
    pbCalculatePriority(false,[idxBattler]) if Settings::RECALCULATE_TURN_ORDER_AFTER_MEGA_EVOLUTION
  end

  def pbTerastallize(idxBattler)
    battler = @battlers[idxBattler]
    return if !battler || !battler.pokemon
    return if battler.pokemon.unteraTypes != []
    trainerName = pbGetOwnerName(idxBattler)
    # Break Illusion
    if battler.hasActiveAbility?(:ILLUSION)
      BattleHandlers.triggerTargetAbilityOnHit(battler.ability,battler,nil,nil,self)
    end
    #pbDisplay(_INTL("{1} is Terastallizing into the {2}-Type!", battler.pbThis, battler.pokemon.tera))
    #pbCommonAnimation("MegaEvolution",battler)
    battler.pokemon.hiddenPowerType = battler.pokemon.tera
    ability = battler.ability
    ability = :EMBODYASPECT if [:OGERPON, :OGERPONWELLSPRING, :OGERPONHEARTHFLAME, :OGERPONCORNERSTONE].include?(battler.pokemon.species)
    types = [battler.pokemon.type1, battler.pokemon.type2]
    if battler.pokemon.tera == :STELLAR
      types = [battler.pokemon.tera]
    end
    battleTransForm(battler, (battler.pokemon.species.to_s + battler.pokemon.tera.to_s).to_sym)
    battler.ability = ability
    battler.pokemon.ability = ability
    battler.pokemon.unteraTypes = types
    @scene.pbRefreshOne(idxBattler)
    pbCommonAnimation("MegaEvolution2",battler)
    battler.pbEffectsOnSwitchIn if [:OGERPONGRASS, :OGERPONWELLSPRINGWATER, :OGERPONHEARTHFLAMEFIRE, :OGERPONCORNERSTONEROCK].include?(battler.pokemon.species)
    @battleAI.pbDefaultChooseEnemyCommand(idxBattler)
    pbDisplay(_INTL("{1} has Terastallized into the {2}-Type!",battler.pbThis, battler.pokemon.tera.to_s.capitalize))
    pbCalculatePriority(false,[idxBattler]) if Settings::RECALCULATE_TURN_ORDER_AFTER_MEGA_EVOLUTION
  end

  def pbDynamax(idxBattler, force=false)
    maxmoves = {
      :NORMAL => :MAXSTRIKE,
      :FIGHTING => :MAXKNUCKLE,
      :FLYING => :MAXAIRSTREAM,
      :POISON => :MAXOOZE,
      :GROUND => :MAXQUAKE,
      :ROCK => :MAXROCKFALL,
      :BUG => :MAXFLUTTERBY,
      :GHOST => :MAXPHANTASM,
      :STEEL => :MAXSTEELSPIKE,
      :FIRE => :MAXFLARE,
      :WATER => :MAXGEYSER,
      :GRASS => :MAXOVERGROWTH,
      :ELECTRIC => :MAXLIGHTNING,
      :PSYCHIC => :MAXMINDSTORM,
      :ICE => :MAXHAILSTORM,
      :DRAGON => :MAXWYRMWIND,
      :DARK => :MAXDARKNESS,
      :FAIRY => :MAXSTARFALL,
      :GUN => :MAXGUSTAV,
      :SOUND => :MAXREVERB,
      :QMARKS => :MAXHYSTERIA,
    }
    battler = @battlers[idxBattler]
    return if !battler || !battler.pokemon
    return if battler.pokemon.dynamax != true
    if battler.pokemon.species == :SHADOWBLASTOISE && battler.hasActiveAbility?([:FORCEDEVOLUTION, :FORCEDEVOLUTIONPLUS])
      battler.pokemon.setOriginalForm
      pbMegaEvolve(idxBattler, true)
      pbSEPlay("weirdjingle")
    end
    trainerName = pbGetOwnerName(idxBattler)
    sprite = @scene.sprites["pokemon_" + idxBattler.to_s]
    @scene.pbRefreshOne(idxBattler)
    battler.effects[PBEffects::Dynamax] = 3
    battler.effects[PBEffects::Encore] = 0
    battler.effects[PBEffects::Torment] = false
    if battler.pokemon.gigantamax
      battler.pokemon.setOriginalForm
      tempspecies = ("GMAX" + battler.pokemon.species.to_s).to_sym
      battleTransForm(battler, tempspecies)
      pbCommonAnimation("MegaEvolution2",battler)
      case tempspecies
      when :GMAXHATTERENEALCREMIE
        maxmoves[:FAIRY] = :GMAXSMITEFINALE
      when tempspecies == :GMAXB6H131
        maxmoves[:FIRE] = :GMAXWILDFIRE
        maxmoves[:ICE] = :GMAXRESONANCE
      when :GMAXSHADOWBLASTOISE
        maxmoves[:WATER] = :GMAXCANNONADE
      when :GMAXMEGAFORCEDSHADOWBLASTOISE
        maxmoves[:WATER] = :GMAXCANNONADE
        battler.ability = :FORCEDEVOLUTIONPLUS
        battler.pokemon.ability = :FORCEDEVOLUTIONPLUS
        battler.pokemon.calc_stats
      end
    end
    pbCommonAnimation("StatUp",battler)
    pbSEPlay(pbStringToAudioFile("dynamaxbig"))
    oldhp = battler.hp.to_f
    endhp = oldhp * 2
    battler.hpbars = 1 if battler.hpbars.nil?
    battler.hpbars += battler.hpbarcount
    time = 64
    for i in 0..(time-1)
      sprite.zoom_x += 0.03125
      sprite.zoom_y += 0.03125
      sprite.y += 2
      if oldhp+((endhp-oldhp) * i/time).round >= battler.hp + 1
        battler.hp = oldhp+((endhp-oldhp) * i/time).round
      end
      @scene.pbRefreshOne(idxBattler)
      pbWait(1)
    end
    battler.pokemon.dynamax = 3
    battler.hp = endhp
    sprite.zoom_x -= 2
    sprite.zoom_y -= 2
    sprite.y -= 128
    sprite.setPokemonBitmap(battler.pokemon, sprite.back)
    @scene.pbRefreshOne(idxBattler)
    battler.moves = []
    battler.pokemon.moves.each_with_index do |move,i|
      if move.category != 2
        move = Pokemon::Move.new(maxmoves[move.type])
      else
        move = Pokemon::Move.new(:MAXGUARD)
      end
      battler.moves[i] = PokeBattle_Move.from_pokemon_move(self,move)
      battler.moves[i].category = battler.pokemon.moves[i].category
    end
    pbDisplay(_INTL("{1} has Dynamaxed?!",battler.pbThis))
    @battleAI.pbDefaultChooseEnemyCommand(idxBattler) if !force
    pbCalculatePriority(false,[idxBattler]) if Settings::RECALCULATE_TURN_ORDER_AFTER_MEGA_EVOLUTION if !force
  end

  def pbUnDynamax(idxBattler)
    battler = @battlers[idxBattler]
    return if !battler || !battler.pokemon
    return if battler.pokemon.dynamax == nil || battler.pokemon.dynamax == true
    trainerName = pbGetOwnerName(idxBattler)
    sprite = @scene.sprites["pokemon_" + idxBattler.to_s]
    @scene.pbRefreshOne(idxBattler)
    battler.effects[PBEffects::Dynamax] = 0
    pbCommonAnimation("StatDown",battler)
    pbSEPlay(pbStringToAudioFile("dynamaxsmall"))
    oldhp = battler.hp
    endhp = oldhp / 2
    time = 40
    for i in 0..(time-1)
      sprite.zoom_x -= 0.0165
      sprite.zoom_y -= 0.0165
      sprite.y -= 3.2
      if oldhp-((endhp - oldhp) * i/time/2).round <= battler.hp - 1
        battler.hp = oldhp-((endhp - oldhp) * i/time/2).round
      end
      @scene.pbRefreshOne(idxBattler)
      pbWait(1)
    end
    battler.pokemon.dynamax = nil
    battler.hp = endhp
    battler.hpbars /= 2
    if battler.hp > battler.adjustedTotalhp
      battler.hp = battler.adjustedTotalhp
    end
    sprite.zoom_x += 0.64
    sprite.zoom_y += 0.64
    sprite.y += 32
    sprite.setPokemonBitmap(battler.pokemon, sprite.back)
    @scene.pbRefreshOne(idxBattler)
    if battler.pokemon.gigantamax
      tempspecies = (battler.pokemon.species.to_s[4..-1]).to_sym
      battleTransForm(battler, tempspecies)
      pbCommonAnimation("MegaEvolution2",battler)
      if battler.pokemon.species == :MEGAFORCEDSHADOWBLASTOISE
        battler.ability = :FORCEDEVOLUTIONPLUS
        battler.pokemon.ability = :FORCEDEVOLUTIONPLUS
        battler.pokemon.calc_stats
      end
    end
    battler.moves = []
    battler.pokemon.moves.each_with_index do |move,i|
      battler.moves[i] = PokeBattle_Move.from_pokemon_move(self,move)
    end
    #pbDisplay(_INTL("{1} has Dynamaxed?!",battler.pbThis))
    pbCalculatePriority(false,[idxBattler]) if Settings::RECALCULATE_TURN_ORDER_AFTER_MEGA_EVOLUTION
  end

  def pbGetZMoves(battler)
    item = battler.item_id
    typezmoves = {
      :NORMALIUMZ => :NORMAL,
      :FIGHTINIUMZ => :FIGHTING,
      :FLYINIUMZ => :FLYING,
      :POISONIUMZ => :POISON,
      :GROUNDIUMZ => :GROUND,
      :ROCKIUMZ => :ROCK,
      :BUGINIUMZ => :BUG,
      :GHOSTIUMZ => :GHOST,
      :STEELIUMZ => :STEEL,
      :FIRIUMZ => :FIRE,
      :WATERIUMZ => :WATER,
      :GRASSIUMZ => :GRASS,
      :ELECTRIUMZ => :ELECTRIC,
      :PSYCHIUMZ => :PSYCHIC,
      :ICIUMZ => :ICE,
      :DRAGONIUMZ => :DRAGON,
      :DARKINIUMZ => :DARK,
      :FAIRIUMZ => :FAIRY
    }
    movezmoves = {
      :PIKANIUMZ => :VOLTTACKLE,
      :PIKASHUNIUMZ => :THUNDERBOLT,
      :ALORAICHIUMZ => :THUNDERBOLT,
      :EEVIUMZ => :LASTRESORT,
      :PRIMARIUMZ => :SPARKLINGARIA,
      :KOMMONIUMZ => :CLANGINGSCALES
    }
    itemtable = nil
    if typezmoves[item]
      itemtable = typezmoves
    end
    if movezmoves[item]
      itemtable = movezmoves
    end
    return [] if !itemtable
    zmovelist = []
    battler.moves.each do |move|
      next if ![move.type, move.id].include?(itemtable[item]) 
      zmovelist.append(move)
    end
    return [] if zmovelist.length() == 0
    retlist = []
    zmovelist.each do |move|
      zmove = pbZMove(move, item)
      next if !zmove
      retlist.append(zmove)
    end
    return retlist
  end

  def pbZMove(move, item=nil)
    movezmoves = {
      :PIKANIUMZ => :CATASTROPIKA,
      :PIKASHUNIUMZ => :TENMILLIONVOLTTHUNDERBOLT,
      :ALORAICHIUMZ => :STOKEDSPARKSURFER,
      :EEVIUMZ => :EXTREMEEVOBOOST,
      :PRIMARIUMZ => :OCEANICOPERETTA,
      :KOMMONIUMZ => :CLANGOROUSSOULBLAZE
    }
    if movezmoves[item]
      zmove = PokeBattle_Move.from_pokemon_move(self,Pokemon::Move.new(movezmoves[item]))
      return zmove
    end
    statuszmoves = {
      :CONVERSION => :ZCONVERSION,
      :SLEEPTALK => :ZSLEEPTALK
    }
    if move.statusMove?
      return false if !statuszmoves[move.id]
      zmove = PokeBattle_Move.from_pokemon_move(self,Pokemon::Move.new(statuszmoves[move.id]))
      return zmove
    end
    typezmoves = {
      :NORMAL => :BREAKNECKBLITZ,
      :FIGHTING => :ALLOUTPUMMELING,
      :FLYING => :SUPERSONICSKYSTRIKE,
      :POISON => :ACIDDOWNPOUR,
      :GROUND => :TECTONICRAGE,
      :ROCK => :CONTINENTALCRUSH,
      :BUG => :SAVAGESPINOUT,
      :GHOST => :NEVERENDINGNIGHTMARE,
      :STEEL => :CORKSCREWCRASH,
      :FIRE => :INFERNOOVERDRIVE,
      :WATER => :HYDROVORTEX,
      :GRASS => :BLOOMDOOM,
      :ELECTRIC => :GIGAVOLTHAVOC,
      :PSYCHIC => :SHATTEREDPSYCHE,
      :ICE => :SUBZEROSLAMMER,
      :DRAGON => :DEVASTATINGDRAKE,
      :DARK => :BLACKHOLEECLIPSE,
      :FAIRY => :TWINKLETACKLE,
      :GUN => :ORBITALBOMBARDMENT,
      :SOUND => :CATACLYSMICCACOPHANY,
      :QMARKS => :NULLANDVOID,
    }
    return false if !typezmoves[move.type]
    zmove = PokeBattle_Move.from_pokemon_move(self,Pokemon::Move.new(typezmoves[move.type]))
    zmove.category = move.category
    powertable = {
      0...60 => 100,
      60...70 => 120,
      70...80 => 140,
      80...90 => 160,
      90...100 => 175,
      100...110 => 180,
      110...120 => 185,
      120...130 => 190,
      130...140 => 195,
      140.. => 200
    }
    powertable.each do |key, value|
      next if !key.include?(move.baseDamage)
      zmove.baseDamage = value
      break
    end
    return zmove
  end

  #=============================================================================
  # Primal Reverting a battler
  #=============================================================================
  def pbPrimalReversion(idxBattler)
    battler = @battlers[idxBattler]
    return if !battler || !battler.pokemon
    return if !battler.hasPrimal?
    if battler.isSpecies?(:KYOGRE)
      pbCommonAnimation("PrimalKyogre",battler)
    elsif battler.isSpecies?(:GROUDON)
      pbCommonAnimation("PrimalGroudon",battler)
    else
      pbCommonAnimation("MegaEvolution",battler)
    end
    tempspecies = ("PRIMAL" + battler.pokemon.species.to_s).to_sym
    battleTransForm(battler, tempspecies)
    if battler.isSpecies?(:KYOGRE)
      pbCommonAnimation("PrimalKyogre2",battler)
    elsif battler.isSpecies?(:GROUDON)
      pbCommonAnimation("PrimalGroudon2",battler)
    else
      pbCommonAnimation("MegaEvolution2",battler)
    end
    pbDisplay(_INTL("{1}'s Primal Reversion!\nIt reverted to its primal form!",battler.pbThis))
  end
end
