class PokeBattle_Battler
  # Fundamental to this object
  attr_reader :battle
  attr_accessor :index
  # The Pokémon and its properties
  attr_reader :pokemon
  attr_accessor :pokemonIndex
  attr_accessor :species
  attr_accessor :type1
  attr_accessor :type2
  attr_accessor :ability_id
  attr_accessor :item_id
  attr_accessor :moves
  attr_accessor :gender
  attr_accessor :iv
  attr_accessor :speed
  attr_accessor :stages
  attr_reader :totalhp
  attr_reader :fainted # Boolean to mark whether self has fainted properly
  attr_accessor :captured # Boolean to mark whether self was captured
  attr_reader :dummy
  attr_accessor :effects
  # Things the battler has done in battle
  attr_accessor :turnCount
  attr_accessor :participants
  attr_accessor :lastAttacker
  attr_accessor :lastAttackTurn
  attr_accessor :lastFoeAttacker
  attr_accessor :lastHPLost
  attr_accessor :lastHPLostFromFoe
  attr_accessor :lastMoveUsed
  attr_accessor :lastMoveUsedType
  attr_accessor :lastRegularMoveUsed
  attr_accessor :lastRegularMoveTarget # For Instruct
  attr_accessor :lastRoundMoved
  attr_accessor :lastMoveFailed # For Stomping Tantrum
  attr_accessor :lastRoundMoveFailed # For Stomping Tantrum
  attr_accessor :movesUsed
  attr_accessor :currentMove # ID of multi-turn move currently being used
  attr_accessor :tookDamage # Boolean for whether self took damage this round
  attr_accessor :tookPhysicalHit
  attr_accessor :damageState
  attr_accessor :initialHP # Set at the start of each move's usage
  attr_accessor :original_ability
  attr_accessor :tera
  attr_accessor :willtera
  attr_accessor :stellarmoves
  attr_accessor :dynamax
  attr_accessor :ace
  attr_accessor :raid
  attr_accessor :hpbars
  attr_accessor :phasetwo
  attr_accessor :zmove
  attr_accessor :tempability
  attr_accessor :extraabilities

  #=============================================================================
  # Complex accessors
  #=============================================================================
  attr_reader :level

  def level=(value)
    @level = value
    @pokemon.level = value if @pokemon
  end

  def pokemon=(value)
    @pokemon = value
  end

  def stellarmoves=(value)
    @stellarmoves = value
  end

  def moves=(value)
    @moves = value
  end

  attr_reader :form

  def form=(value)
    @form = value
    @pokemon.form = value if @pokemon
  end

  def ability
    return GameData::Ability.try_get(@ability_id)
  end

  def hasHiddenAbility?
    return @pokemon.ability_index >= 2
  end

  def ability=(value)
    new_ability = GameData::Ability.try_get(value)
    @ability_id = (new_ability) ? new_ability.id : nil
  end

  def item
    return GameData::Item.try_get(@item_id)
  end

  def item=(value)
    new_item = GameData::Item.try_get(value)
    @item_id = (new_item) ? new_item.id : nil
    @pokemon.item = @item_id if @pokemon
    @battle.scene.pbRefreshOne(@index)
  end

  def attack
    return @spatk if hasActiveItem?([:ENCHANTINGTABLE, :RARESTBONE])
    return @attack
  end

  attr_writer :attack

  def defense
    return @spdef if @battle.field.effects[PBEffects::WonderRoom] > 0
    return @defense
  end

  attr_writer :defense

  def spatk
    return @attack if hasActiveItem?([:ENCHANTINGTABLE, :RARESTBONE])
    return @spatk
  end

  attr_writer :spatk

  def spdef
    return @defense if @battle.field.effects[PBEffects::WonderRoom] > 0
    return @spdef
  end

  attr_writer :spdef

  attr_reader :hp

  def hp=(value)
    checkHPRelatedFormChange(value)  #careful, setting @pokemon.hp also calls a method for changing the form on hp change so we should not change the form here, just update the graphics
    @hp = value.to_i
    @pokemon.hp = value.to_i if @pokemon
  end

  def fainted?
    return @hp <= 0;
  end

  alias isFainted? fainted?

  attr_reader :status

  def status=(value)
    @effects[PBEffects::Toxic] = 0 if value != :POISON
    @status = value
    @pokemon.status = value if @pokemon
    self.statusCount = 0 if value != :POISON && value != :SLEEP
    @battle.scene.pbRefreshOne(@index)
  end

  attr_reader :statusCount

  def statusCount=(value)
    @statusCount = value
    @pokemon.statusCount = value if @pokemon
    @battle.scene.pbRefreshOne(@index)
  end

  def hpbarcount
    return @hpbars if @hpbars
    return 1
  end

  def adjustedTotalhp
    return @totalhp * hpbarcount
  end

  def adjustedCurrenthp
    return @hp / hpbarcount
  end

  #=============================================================================
  # Properties from Pokémon
  #=============================================================================
  def happiness
    return @pokemon ? @pokemon.happiness : 0;
  end

  def nature
    return @pokemon ? @pokemon.nature : 0;
  end

  def pokerusStage
    return @pokemon ? @pokemon.pokerusStage : 0;
  end

  #=============================================================================
  # Mega Evolution, Primal Reversion, Shadow Pokémon
  #=============================================================================
  def hasMega?
    return false if @effects[PBEffects::Transform]
    return @pokemon && @pokemon.hasMegaForm?
  end

  def mega?
    return @pokemon && @pokemon.mega?;
  end

  alias isMega? mega?

  def hasPrimal?
    return false if @effects[PBEffects::Transform]
    return @pokemon && @pokemon.hasPrimalForm?
  end

  def primal?
    return @pokemon && @pokemon.primal?;
  end

  alias isPrimal? primal?

  def shadowPokemon?
    return false;
  end

  alias isShadow? shadowPokemon?

  def inHyperMode?
    return false;
  end

  #=============================================================================
  # Display-only properties
  #=============================================================================
  def name
    return @effects[PBEffects::Illusion].name if @effects[PBEffects::Illusion]
    return @name
  end

  attr_writer :name

  def displayPokemon
    return @effects[PBEffects::Illusion] if @effects[PBEffects::Illusion]
    return self.pokemon
  end

  def displaySpecies
    return @effects[PBEffects::Illusion].species if @effects[PBEffects::Illusion]
    return self.species
  end

  def displayGender
    return @effects[PBEffects::Illusion].gender if @effects[PBEffects::Illusion]
    return self.gender
  end

  def displayForm
    return @effects[PBEffects::Illusion].form if @effects[PBEffects::Illusion]
    return self.form
  end

  def shiny?
    return @effects[PBEffects::Illusion].shiny? if @effects[PBEffects::Illusion]
    return @pokemon && @pokemon.shiny?
  end

  alias isShiny? shiny?

  def glitter?
    return @pokemon.glitter
  end

  def owned?
    return false if !@battle.wildBattle?
    return $Trainer.owned?(displaySpecies)
  end

  alias owned owned?

  def abilityName
    abil = self.ability
    return (abil) ? abil.name : ""
  end

  def itemName
    itm = self.item
    return (itm) ? itm.name : ""
  end

  def pbThis(lowerCase = false)
    if opposes?
      if @battle.trainerBattle?
        return lowerCase ? _INTL("the Alpha {1}", name) : _INTL("The Alpha {1}", name) if @battle.pbGetOwnerFromBattlerIndex(@index).id == :ALPHA_POKEMON
        return lowerCase ? _INTL("the Legendary {1}", name) : _INTL("The Legendary {1}", name) if @battle.legendaryBattle?
        return lowerCase ? _INTL("the opposing {1}", name) : _INTL("The opposing {1}", name)
      else
        return lowerCase ? _INTL("the wild {1}", name) : _INTL("The wild {1}", name)
      end
    elsif !pbOwnedByPlayer?
      return lowerCase ? _INTL("the ally {1}", name) : _INTL("The ally {1}", name)
    end
    return name
  end

  def pbTeam(lowerCase = false)
    if opposes?
      return lowerCase ? _INTL("the opposing team") : _INTL("The opposing team")
    end
    return lowerCase ? _INTL("your team") : _INTL("Your team")
  end

  def pbOpposingTeam(lowerCase = false)
    if opposes?
      return lowerCase ? _INTL("your team") : _INTL("Your team")
    end
    return lowerCase ? _INTL("the opposing team") : _INTL("The opposing team")
  end

  #=============================================================================
  # Calculated properties
  #=============================================================================
  def pbSpeed
    return 1 if fainted?
    return 1 if @battle.field.effects[PBEffects::TrickRoom]>0 && [:REGIELEKI, :SNORUNT, :GLALIE].include?(self.species)
    stageMul = [2, 2, 2, 2, 2, 2, 2, 3, 4, 5, 6, 7, 8]
    stageDiv = [8, 7, 6, 5, 4, 3, 2, 2, 2, 2, 2, 2, 2]
    stage = @stages[:SPEED] + 6
    speed = @speed * stageMul[stage] / stageDiv[stage]
    speedMult = 1.0
    # Ability effects that alter calculated Speed
    if abilityActive?
      speedMult = BattleHandlers.triggerSpeedCalcAbility(self.ability, self, speedMult)
    end
    speedMult = BattleHandlers.triggerSpeedCalcAbility(:EMERA, self, speedMult)
    # Item effects that alter calculated Speed
    if itemActive?
      speedMult = BattleHandlers.triggerSpeedCalcItem(self.item, self, speedMult)
    end
    # Other effects
    speedMult *= 2 if pbOwnSide.effects[PBEffects::Tailwind] > 0
    speedMult /= 2 if pbOwnSide.effects[PBEffects::Swamp] > 0
    speedMult *= 1.5 if @battle.field.effects[PBEffects::Web] && pbHasType?(:BUG) && !airborne?
    speedMult *= 1.3 if @battle.field.terrain == :Shadow && isShadowPokemon? && affectedByTerrain?
    # Paralysis
    if status == :PARALYSIS && !hasActiveAbility?([:QUICKFEET, :GUTSPLUS]) && !hasActiveItem?(:SHUDDERORB)
      speedMult /= 2
    end
    # Badge multiplier
    if @battle.internalBattle && pbOwnedByPlayer? &&
      @battle.pbPlayer.badge_count >= Settings::NUM_BADGES_BOOST_SPEED
      speedMult *= 1.1
    end
    # Calculation
    return [(speed * speedMult).round, 1].max
  end

  def pbWeight
    ret = (@pokemon) ? @pokemon.weight : 500
    ret += @effects[PBEffects::WeightChange]
    ret = 1 if ret < 1
    if abilityActive? && !@battle.moldBreaker
      ret = BattleHandlers.triggerWeightCalcAbility(self.ability, self, ret)
    end
    if itemActive?
      ret = BattleHandlers.triggerWeightCalcItem(self.item, self, ret)
    end
    return [ret, 1].max
  end

  #=============================================================================
  # Queries about what the battler has
  #=============================================================================
  def plainStats
    ret = {}
    ret[:ATTACK] = self.attack
    ret[:DEFENSE] = self.defense
    ret[:SPECIAL_ATTACK] = self.spatk
    ret[:SPECIAL_DEFENSE] = self.spdef
    ret[:SPEED] = self.speed
    return ret
  end

  def isSpecies?(species)
    return @pokemon && @pokemon.isSpecies?(species)
  end

  def hasBodyOf?(check_species)
    return @pokemon.hasBodyOf?(check_species)
  end

  def hasHeadOf?(check_species)
    return @pokemon.hasHeadOf?(check_species)
  end

  def isFusionOf(check_species, check_triple=true)
    return @pokemon.isFusionOf(check_species, check_triple)
  end

  def isFusion?()
    return @pokemon.isFusion?()
  end

  # Returns the active types of this Pokémon. The array should not include the
  # same type more than once, and should not include any invalid type numbers
  # (e.g. -1).
  def pbTypes(withType3 = false)
    return [@effects[PBEffects::RKSSystem]] if @effects[PBEffects::RKSSystem]
    return [:DARK] if @battle.field.effects[PBEffects::DarkWorld] != 0 && !@pokemon.hasType?(:FAIRY) && !@pokemon.hasType?(:DARK) && !isShadowPokemon?
    return [:QMARKS] if hasActiveItem?(:PYRITE) || hasActiveAbility?(:ELECTRUMBELT)
    return [:GUN] if hasActiveItem?(:ILLEGALGUNPARTS)
    ret = [@type1]
    ret.push(@type2) if @type2 != @type1
    # Add the third type specially.
    if withType3 && @effects[PBEffects::Type3]
      ret.push(@effects[PBEffects::Type3]) if !ret.include?(@effects[PBEffects::Type3])
    end
    ret.push(:FLYING) if !ret.include?(:FLYING) && (hasActiveItem?([:ELYTRA, :ENCHANTEDELYTRA]) || hasActiveAbility?(:EARLYBIRDGLITCH))
    ret.push(:FAIRY) if !ret.include?(:FAIRY) && hasActiveItem?(:WHIPPEDDREAM)
    ret.push(:GHOST) if !ret.include?(:GHOST) && @pokemon.baseStats[:HP] <= 50 && hasActiveAbility?(:REVENANT)
    ret.push(pbHiddenPower(self,@pokemon.hiddenPowerType)[0]) if !ret.include?(pbHiddenPower(self,@pokemon.hiddenPowerType)[0]) if hasActiveEmera?(:TERACRYSTAL)
    # Roost erases the Flying-type. If there are no types left, adds the Normal-
    # type.
    if @effects[PBEffects::Roost]
      ret.delete(:FLYING)
      ret.push(:NORMAL) if ret.length == 0
    end
    # Burn Up erases the Fire-type.
    ret.delete(:FIRE) if @effects[PBEffects::BurnUp]
    return ret
  end

  def pbHasType?(type)
    return false if !type
    return true if hasActiveEmera?(:ARCEUSRING)
    activeTypes = pbTypes(true)
    case type
    when :NORMAL
      return true if hasActiveItem?([:BLANKPLATE, :UPGRADE, :OVALSTONE, :QUICKPOWDER, :METALPOWDER])
    when :FIGHTING
      return true if hasActiveItem?([:FIRSTPLATE, :LUCKYPUNCH, :LIGHTNINGSPHERE])
    when :FLYING
      return true if hasActiveItem?([:SKYPLATE])
    when :POISON
      return true if hasActiveItem?([:TOXICPLATE])
    when :GROUND
      return true if hasActiveItem?([:EARTHPLATE, :THICKCLUB, :RAREBONE, :RARESTBONE])
      return true if hasActiveItem?(:SOFTSAND) && isFusionOf([:CACNEA, :CACTURNE])
    when :ROCK
      return true if hasActiveItem?([:STONEPLATE, :PROTECTOR, :DESERTEDROCK])
      return true if hasActiveItem?(:SOFTSAND) && isFusionOf([:CACNEA, :CACTURNE])
    when :BUG
      return true if hasActiveItem?([:INSECTPLATE])
    when :GHOST
      return true if hasActiveItem?([:SPOOKYPLATE])
      return true if hasActiveItem?(:ROTOMCATALOG) && isFusionOf([:ROTOM, :WASHROTOM, :HEATROTOM, :FROSTROTOM, :FANROTOM, :MOWROTOM, :STEREOROTOM, :DRONEROTOM, :BIKEROTOMMIRAIDON, :BIKEROTOMKORAIDON, :BIKEROTOMCYCLIZAR, :PHONEROTOM])
    when :STEEL
      return true if hasActiveItem?([:IRONPLATE, :MILLENNIUMCOMETSHARD, :PUREINCENSE, :GIMMIGHOULCOIN])
    when :FIRE
      return true if hasActiveItem?([:FLAMEPLATE, :MAGMARIZER, :FIRESPHERE])
      return true if hasActiveAbility?(:WIRED)
    when :WATER
      return true if hasActiveItem?([:SPLASHPLATE, :PRISMSCALE, :DEEPSEATOOTH, :DEEPSEASCALE])
    when :GRASS
      return true if hasActiveEmera?(:FLOWERWREATH) && activeTypes.include?(:FAIRY)
      return true if hasActiveItem?([:MEADOWPLATE, :STICK, :AQUAKNIFE])
    when :ELECTRIC
      return true if hasActiveItem?([:ZAPPLATE, :LIGHTBALL, :ELECTIRIZER, :LIGHTNINGSPHERE])
      return true if hasActiveAbility?(:WIRED)
    when :PSYCHIC
      return true if hasActiveItem?([:MINDPLATE, :QUICKPOWDER, :METALPOWDER, :ICESPHERE, :MILLENNIUMCOMETSHARD, :SILVERWING, :THUNDERBALL])
      return true if hasActiveAbility?(:WIRED)
    when :ICE
      return true if hasActiveItem?([:ICICLEPLATE, :REAPERCLOTH, :ICESPHERE, :DESERTEDROCK])
    when :DRAGON
      return true if hasActiveItem?([:DRACOPLATE, :DRAGONSCALE])
    when :DARK
      return true if hasActiveItem?([:DREADPLATE, :FIRESPHERE])
    when :FAIRY
      return true if hasActiveItem?([:PIXIEPLATE])
    when :GUN
      return true if hasActiveItem?([:AMMOPLATE])
      return true if hasActiveAbility?([:SNIPER, :FULLMETALBODY, :FULLMETALBODY])
    when :SOUND
      return true if hasActiveItem?([:REVERBPLATE])
    when :QMARKS
      return true if hasActiveItem?([:MYSTERYPLATE])
    end
    TRIPLETYPES.each do |tripletype, material|
      next if !activeTypes.include?(tripletype)
      return true if material.include?(type)
    end
    return activeTypes.include?(GameData::Type.get(type).id)
  end

  def pbHasOtherType?(type)
    return false if !type
    activeTypes = pbTypes(true)
    activeTypes.delete(GameData::Type.get(type).id)
    return activeTypes.length > 0
  end

  # NOTE: Do not create any held item which affects whether a Pokémon's ability
  #       is active. The ability Klutz affects whether a Pokémon's item is
  #       active, and the code for the two combined would cause an infinite loop
  #       (regardless of whether any Pokémon actualy has either the ability or
  #       the item - the code existing is enough to cause the loop).
  def abilityActive?(ignore_fainted = false, ability = nil)
    ability = @ability_id if !ability
    return false if fainted? && !ignore_fainted
    return true if unstoppableAbility?(ability)
    @battle.battlers.each do |battler|
      next if !battler
      next if battler.fainted? || battler.effects[PBEffects::GastroAcid]
      return false if battler && battler.ability_id == :NEUTRALIZINGGAS
    end
    return false if @effects[PBEffects::GastroAcid]
    return true
  end

  def hasActiveAbility?(check_ability, ignore_fainted = false)
    check_ability = [check_ability] if !check_ability.is_a?(Array)
    @tempability = nil
    getAllAbilities.each do |ability|
      next if !abilityActive?(ignore_fainted, ability)
      next if !check_ability.include?(ability)
      next if ability == :ALPHAINFORCE && !(@pokemon.alpha || isFusionOf([:ARCEUS, :ALPHAMON, :CYNTHIA, :KYOGRE, :UNOWN]))
      @tempability = GameData::Ability.get(ability).real_name if ability != @ability_id
      return true
    end
    return false
  end

  alias hasWorkingAbility hasActiveAbility?

  def getAllAbilities
    list = [@ability_id]
    return list if @effects[PBEffects::Transform]
    list += @extraabilities if @extraabilities
    list += @pokemon.getAllAbilities(false) if @pokemon
    return list.uniq
  end

  # Applies to both losing self's ability (i.e. being replaced by another) and
  # having self's ability be negated.
  def unstoppableAbility?(abil = nil)
    abil = @ability_id if !abil
    abil = GameData::Ability.try_get(abil)
    return false if !abil
    ability_blacklist = [
      # Form-changing abilities
      :BATTLEBOND,
      :DISGUISE,
      #      :FLOWERGIFT,                                        # This can be stopped
      #      :FORECAST,                                          # This can be stopped
      :MULTITYPE,
      :POWERCONSTRUCT,
      :SCHOOLING,
      :SHIELDSDOWN,
      :STANCECHANGE,
      :ZENMODE,
      # Abilities intended to be inherent properties of a certain species
      :COMATOSE,
      :RKSSYSTEM,
      :CHARGEDEXPLOSIVE,
      :LEGENDARYPRESSURE,
      :PROTOSYNTHESIS,
      :QUARKDRIVE,
      :NEUTRALIZINGGAS,
      :ASONE,
      :EON,
      :FORCEDEVOLUTION,
      :ASONEROTOM,
      :COMMANDERPLUS,
      :GENERATIONAL,
    ]
    return ability_blacklist.include?(abil.id)
  end

  # Applies to gaining the ability.
  def ungainableAbility?(abil = nil)
    abil = @ability_id if !abil
    abil = GameData::Ability.try_get(abil)
    return false if !abil
    ability_blacklist = [
      # Form-changing abilities
      :BATTLEBOND,
      :DISGUISE,
      :FLOWERGIFT,
      :FORECAST,
      :MULTITYPE,
      :POWERCONSTRUCT,
      :SCHOOLING,
      :SHIELDSDOWN,
      :STANCECHANGE,
      :ZENMODE,
      # Appearance-changing abilities
      :ILLUSION,
      :IMPOSTER,
      # Abilities intended to be inherent properties of a certain species
      :COMATOSE,
      :RKSSYSTEM,
      :LEGENDARYPRESSURE,
      :PROTOSYNTHESIS,
      :QUARKDRIVE,
      :NEUTRALIZINGGAS,
      :ASONE,
      :EON,
      :FORCEDEVOLUTION,
      :POWEROFALCHEMY,
      :RECIEVER,
      :TRACE,
      :WONDERGUARD,
      :WONDERTRADE,
      :ASONEROTOM,
      :COMMANDERPLUS,
      :BREAKTHESEAL,
      :GENERATIONAL,
    ]
    return ability_blacklist.include?(abil.id)
  end

  def itemActive?(ignoreFainted = false)
    return false if fainted? && !ignoreFainted
    return false if @effects[PBEffects::Embargo] > 0
    return false if @battle.field.effects[PBEffects::MagicRoom] > 0
    return false if hasActiveAbility?([:KLUTZ, :GENERATIONAL, :GENERATIONALPLUS], ignoreFainted)
    return false if hyperReversed? && !isShadowPokemon?
    return true
  end

  def hasActiveItem?(check_item, ignore_fainted = false)
    return false if !itemActive?(ignore_fainted)
    return check_item.include?(@item_id) if check_item.is_a?(Array)
    return self.item == check_item
  end

  alias hasWorkingItem hasActiveItem?

  # Returns whether the specified item will be unlosable for this Pokémon.
  def unlosableItem?(check_item)
    return false if !check_item
    return true if GameData::Item.get(check_item).is_mail?
    return false if @effects[PBEffects::Transform]
    # Items that change a Pokémon's form
    if mega? # Check if item was needed for this Mega Evolution
      return true if @pokemon.species_data.mega_stone == check_item
    else
      # Check if item could cause a Mega Evolution
      GameData::Species.each do |data|
        next if data.species != @species || data.unmega_form != @form
        return true if data.mega_stone == check_item
      end
    end
    return true if check_item.name[-3..-1] == "ite" && !["Eviolite", "Pyrite"].include?(check_item.name)
    return true if check_item.name[-5..-1] == "ite Z" || check_item.name[-6..-1] == "ite ZZ"
    return true if check_item.name[-5..-1] == "ium Z"
    return true if ["Thunder Stone", "Ice Sphere", "Lightning Sphere", "Fire Sphere", "Mega Shard", "Rotom Catalog", "Modified Booster Energy", "Ancestral Gene", "Wellspring Mask", "Hearthflame Mask", "Cornerstone Mask", "Douse Drive", "Chill Drive", "Burn Drive", "Shock Drive", "Elytra", "Electirizer", "Magmarizer", "Protector", "Lucky Punch", "Oval Stone", "Thick Club", "Prism Scale", "Dragon Scale", "Leek", "Quick Powder", "Metal Powder", "God Orb", "Millennium Comet Shard", "Sinnoh Coin"].include?(check_item.name)
    # Other unlosable items
    return GameData::Item.get(check_item).unlosable?(@species, self.ability)
  end

  def hasActiveEmera?(emera)
    return true if hasEmera?(emera) && pbOwnedByPlayer?
  end

  def eachMove
    @moves.each { |m| yield m }
  end

  def eachMoveWithIndex
    @moves.each_with_index { |m, i| yield m, i }
  end

  def pbHasMove?(move_id)
    return false if !move_id
    eachMove { |m| return true if m.id == move_id }
    return false
  end

  def pbHasMoveType?(check_type)
    return false if !check_type
    check_type = GameData::Type.get(check_type).id
    eachMove { |m| return true if m.type == check_type }
    return false
  end

  def pbHasMoveFunction?(*arg)
    return false if !arg
    eachMove do |m|
      arg.each { |code| return true if m.function == code }
    end
    return false
  end

  def hasMoldBreaker?
    return hasActiveAbility?([:MOLDBREAKER, :SCALEBREAKER, :SHEERFORCEPLUS, :TERAVOLT, :TURBOBLAZE, :TETRAFORCE, :TOTALFREEZE, :CHARGEDEXPLOSIVE, :OBLITERATE, :NOMERCY])
  end

  def canChangeType?
    return false if isTerastallized?
    return ![:MULTITYPE, :RKSSYSTEM].include?(@ability_id)
  end

  def isMegad?
    return true if @species.to_s.include?("MEGA")
    return true if hasActiveItem?([:MEGASHARD, :PUREINCENSE])
    return true if hasActiveAbility?([:EON, :EARLYBIRDGLITCH])
    return false
  end

  def isTerastallized?
    return true if hasActiveEmera?(:TERACRYSTAL)
    return true if @pokemon.unteraTypes != []
    return true if hasActiveItem?([:GIMMIGHOULCOIN, :PYRITE, :WELLSPRINGMASK, :HEARTHFLAMEMASK, :CORNERSTONEMASK, :ILLEGALGUNPARTS, :ELYTRA, :ENCHANTEDELYTRA, :WHIPPEDDREAM, :FISTPLATE, :SKYPLATE, :TOXICPLATE, :EARTHPLATE, :STONEPLATE, :INSECTPLATE, :SPOOKYPLATE, :IRONPLATE, :FLAMEPLATE, :SPLASHPLATE, :MEADOWPLATE, :ZAPPLATE, :MINDPLATE, :ICICLEPLATE, :DRACOPLATE, :DREADPLATE, :PIXIEPLATE, :AMMOPLATE, :REVERBPLATE, :MYSTERYPLATE, :FIREGEM, :WATERGEM, :ELECTRICGEM, :GRASSGEM, :ICEGEM, :FIGHTINGGEM, :POISONGEM, :GROUNDGEM, :FLYINGGEM, :PSYCHICGEM, :BUGGEM, :ROCKGEM, :GHOSTGEM, :DRAGONGEM, :DARKGEM, :STEELGEM, :NORMALGEM, :FAIRYGEM, :SHADOWGEM])
    return true if hasActiveAbility?([:EARLYBIRDGLITCH, :ELECTRUMBELT])
    return false
  end

  def isDynamaxed?
    return true if [:HATSUNEMECHU].include?(@species)
    return true if @effects[PBEffects::Dynamax] > 0
    return true if hasActiveAbility?(:EARLYBIRDGLITCH)
    return false
  end

  def isShadowPokemon?(real = false)
    return true if @species.to_s.include?("SHADOW")
    return false if real
    return true if hasActiveAbility?([:DARKMATTER, :SUPERSHADOW, :UBBLACK, :EARLYBIRDGLITCH])
    return false
  end

  def isAffection?
    return false if isShadowPokemon?(true)
    return true if @pokemon.affection
    return true if hasActiveEmera?(:SYNCSTONEULTIMATE)
    return true if hasActiveAbility?([:EARLYBIRDGLITCH, :BATTLEBONDPLUS])
    return false
  end

  def isTraded?
    return true if @pokemon.traded
    preevo = GameData::Species.get(@pokemon.species).get_previous_species
    evolutions = GameData::Species.get(preevo).get_evolutions(true)
    evolutions.each do |evolution|
      return true if evolution[2] == :LINKINGCORD && evolution[0] == @pokemon.species
    end
    return true if @pokemon.species.to_s.include?("PORYGON2") || @species.to_s.include?("PORYGONZ") || @species.to_s.include?("MILOTIC")
    return true if isFusionOf(:HUNTAIL) || isFusionOf(:GOREBYSS)
    return true if [:ASANDSLASHMACHAMP, :AGOLEMLUCARIO, :GENGARTOXTRICITY, :GENGARGENGAR, :MEGAGENGARGENGAR, :DRAMPAPOLITOED, :CLOYSTERGSLOWKING, :STEELIXALOMOMOLA, :TORKOALMAGMORTAR, :GIGALITH, :GARCHOMPGIGALITH].include?(@pokemon.species)
    return false
  end

  def airborne?
    return true if isFusionOf(:FANROTOM)
    return false if hasActiveItem?(:IRONBALL)
    return false if @effects[PBEffects::Ingrain]
    return false if @effects[PBEffects::SmackDown]
    return false if @battle.field.effects[PBEffects::Gravity] > 0
    return false if hasActiveEmera?(:HEAVYCORE)
    return true if pbHasType?(:FLYING) && @battle.field.effects[PBEffects::InverseRoom] == 0
    return true if hasLevitate? && !@battle.moldBreaker
    return true if hasActiveItem?([:AIRBALLOON, :BUNDLEOFBALLOONS, :FLIGHTLESSWINGSUIT])
    return true if @effects[PBEffects::MagnetRise] > 0
    return true if @effects[PBEffects::Telekinesis] > 0
    return false
  end

  def hasLevitate?
    return true if hasActiveAbility?([:LEVITATE, :EELEVATE, :ENDER, :EONBOOST, :LEVITATIONGUARD, :LEVITATIONAURA, :AERILATEPLUS, :ELECTRUMBELT])
    return true if pbHasType?(:DRAGON) && @battle.pbWeather == :IntenseSand
    return false
  end

  def affectedByTerrain?
    return false if airborne?
    return false if semiInvulnerable?
    return true
  end

  def takesIndirectDamage?(showMsg = false)
    return false if fainted?
    if hasActiveAbility?([:MAGICGUARD, :SHADOWSTREAM])
      if showMsg
        @battle.pbShowAbilitySplash(self)
        if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
          @battle.pbDisplay(_INTL("{1} is unaffected!", pbThis))
        else
          @battle.pbDisplay(_INTL("{1} is unaffected because of its {2}!", pbThis, abilityName))
        end
        @battle.pbHideAbilitySplash(self)
      end
      return false
    end
    return true
  end

  def takesSandstormDamage?
    return false if !takesIndirectDamage?
    return false if pbHasType?(:GROUND) || pbHasType?(:ROCK) || pbHasType?(:STEEL)
    return false if inTwoTurnAttack?("0CA", "0CB") # Dig, Dive
    return false if hasActiveAbility?([:OVERCOAT, :SANDFORCE, :SANDRUSH, :SANDVEIL, :SANDSTREAM, :ADAPTINGSANDS, :PIXELATEDSANDS, :POWERFULSANDS])
    return false if hasActiveItem?(:SAFETYGOGGLES)
    return true
  end

  def takesHailDamage?
    return false if !takesIndirectDamage?
    return false if pbHasType?(:ICE)
    return false if inTwoTurnAttack?("0CA", "0CB") # Dig, Dive
    return false if hasActiveAbility?([:OVERCOAT, :ICEBODY, :SNOWCLOAK, :SLUSHRUSH, :SNOWWARNING, :SNOWWWARNING, :ICEFACE])
    return false if hasActiveItem?(:SAFETYGOGGLES)
    return true
  end

  def takesShadowSkyDamage?
    return false if fainted?
    return false if isShadowPokemon?
    return true
  end

  def affectedByPowder?(showMsg = false)
    return false if fainted?
    if pbHasType?(:GRASS) && Settings::MORE_TYPE_EFFECTS
      @battle.pbDisplay(_INTL("{1} is unaffected!", pbThis)) if showMsg
      return false
    end
    if hasActiveAbility?(:OVERCOAT) && !@battle.moldBreaker
      if showMsg
        @battle.pbShowAbilitySplash(self)
        if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
          @battle.pbDisplay(_INTL("{1} is unaffected!", pbThis))
        else
          @battle.pbDisplay(_INTL("{1} is unaffected because of its {2}!", pbThis, abilityName))
        end
        @battle.pbHideAbilitySplash(self)
      end
      return false
    end
    if hasActiveItem?(:SAFETYGOGGLES)
      if showMsg
        @battle.pbDisplay(_INTL("{1} is unaffected because of its {2}!", pbThis, itemName))
      end
      return false
    end
    return true
  end

  def canHeal?
    return false if fainted? || @hp >= adjustedTotalhp
    return false if @effects[PBEffects::HealBlock] > 0
    return true
  end

  def affectedByContactEffect?(showMsg = false)
    return false if fainted?
    if hasActiveItem?(:PROTECTIVEPADS)
      @battle.pbDisplay(_INTL("{1} protected itself with the {2}!", pbThis, itemName)) if showMsg
      return false
    end
    return true
  end

  def movedThisRound?
    return @lastRoundMoved && @lastRoundMoved == @battle.turnCount
  end

  def usingMultiTurnAttack?
    return true if @effects[PBEffects::TwoTurnAttack]
    return true if @effects[PBEffects::HyperBeam] > 0
    return true if @effects[PBEffects::Rollout] > 0
    return true if @effects[PBEffects::Outrage] > 0
    return true if @effects[PBEffects::Uproar] > 0
    return true if @effects[PBEffects::Bide] > 0
    return false
  end

  def inTwoTurnAttack?(*arg)
    return false if !@effects[PBEffects::TwoTurnAttack]
    ttaFunction = GameData::Move.get(@effects[PBEffects::TwoTurnAttack]).function_code
    arg.each { |a| return true if a == ttaFunction }
    return false
  end

  def semiInvulnerable?
    return inTwoTurnAttack?("0C9", "0CA", "0CB", "0CC", "0CD", "0CE", "14D")
  end

  def pbEncoredMoveIndex
    return -1 if @effects[PBEffects::Encore] == 0 || !@effects[PBEffects::EncoreMove]
    ret = -1
    eachMoveWithIndex do |m, i|
      next if m.id != @effects[PBEffects::EncoreMove]
      ret = i
      break
    end
    return ret
  end

  def initialItem
    return @battle.initialItems[@index & 1][@pokemonIndex]
  end

  def setInitialItem(newItem)
    @battle.initialItems[@index & 1][@pokemonIndex] = newItem
  end

  def recycleItem
    return @battle.recycleItems[@index & 1][@pokemonIndex]
  end

  def setRecycleItem(newItem)
    @battle.recycleItems[@index & 1][@pokemonIndex] = newItem
  end

  def belched?
    return @battle.belch[@index & 1][@pokemonIndex]
  end

  def setBelched
    @battle.belch[@index & 1][@pokemonIndex] = true
  end
  
  def isCommander?
    commander = @effects[PBEffects::Commander]
    return commander && commander.length == 1
  end
  
  def isCommanderHost?
    commander = @effects[PBEffects::Commander]
    return commander && commander.length == 2
  end  

  #=============================================================================
  # Methods relating to this battler's position on the battlefield
  #=============================================================================
  # Returns whether the given position belongs to the opposing Pokémon's side.
  def opposes?(i = 0)
    i = i.index if i.respond_to?("index")
    return (@index & 1) != (i & 1)
  end

  # Returns whether the given position/battler is near to self.
  def near?(i)
    i = i.index if i.respond_to?("index")
    return @battle.nearBattlers?(@index, i)
  end

  # Returns whether self is owned by the player.
  def pbOwnedByPlayer?
    return @battle.pbOwnedByPlayer?(@index)
  end

  # Returns 0 if self is on the player's side, or 1 if self is on the opposing
  # side.
  def idxOwnSide
    return @index & 1
  end

  # Returns 1 if self is on the player's side, or 0 if self is on the opposing
  # side.
  def idxOpposingSide
    return (@index & 1) ^ 1
  end

  # Returns the data structure for this battler's side.
  def pbOwnSide
    return @battle.sides[idxOwnSide]
  end

  # Returns the data structure for the opposing Pokémon's side.
  def pbOpposingSide
    return @battle.sides[idxOpposingSide]
  end

  # Yields each unfainted ally Pokémon.
  def eachAlly
    @battle.battlers.each do |b|
      yield b if b && !b.fainted? && !b.opposes?(@index) && b.index != @index
    end
  end

  # Yields each unfainted opposing Pokémon.
  def eachOpposing
    @battle.battlers.each { |b| yield b if b && !b.fainted? && b.opposes?(@index) }
  end

  # Returns the battler that is most directly opposite to self. unfaintedOnly is
  # whether it should prefer to return a non-fainted battler.
  def pbDirectOpposing(unfaintedOnly = false)
    @battle.pbGetOpposingIndicesInOrder(@index).each do |i|
      next if !@battle.battlers[i]
      break if unfaintedOnly && @battle.battlers[i].fainted?
      return @battle.battlers[i]
    end
    # Wanted an unfainted battler but couldn't find one; make do with a fainted
    # battler
    @battle.pbGetOpposingIndicesInOrder(@index).each do |i|
      return @battle.battlers[i] if @battle.battlers[i]
    end
    return @battle.battlers[(@index ^ 1)]
  end

  #Changes the form VISUALLY in battles. The species is changed in the equivalent method in Pokemon class
  def checkHPRelatedFormChange(new_hp)
    if @ability_id == :SHIELDSDOWN
      if @pokemon.isFusionOf(:MINIOR_M)
        if new_hp <= (adjustedTotalhp / 2)
          changeBattlerForm(:MINIOR_M, :MINIOR_C,nil, :SHELLSMASH)
          @battle.pbDisplay(_INTL("{1} changed to the Core Form!", pbThis))
        end
      end
      if @pokemon.isFusionOf(:MINIOR_C)
        if new_hp > (adjustedTotalhp / 2)
          changeBattlerForm(:MINIOR_C, :MINIOR_M,nil, :SHELLSMASH)
          @battle.pbDisplay(_INTL("{1} changed to the Meteor Form!", pbThis))
        end
      end

      if @pokemon.species == :TRIPLE_CELESTIAL_M
        if new_hp <= (@totalhp / 2)
          changeBattlerForm(:TRIPLE_CELESTIAL_M, :TRIPLE_CELESTIAL_C,nil, :SHELLSMASH)
          @battle.pbDisplay(_INTL("{1} changed to the Core Form!", pbThis))
        end
      end

      if @pokemon.species == :TRIPLE_CELESTIAL_C
        if new_hp > (@totalhp / 2)
          changeBattlerForm(:TRIPLE_CELESTIAL_C, :TRIPLE_CELESTIAL_M,nil, :SHELLSMASH)
          @battle.pbDisplay(_INTL("{1} changed to the Meteor Form!", pbThis))
        end
      end

    end
  end


  def changeBattlerForm(oldForm, newForm,commonAnimation=nil,moveAnimation=nil)
    @pokemon.changeFormSpecies(oldForm, newForm)
    if moveAnimation
      changeFormSpeciesMoveAnimation(oldForm, newForm,moveAnimation)
    else
      changeFormSpeciesCommonAnimation(oldForm, newForm, commonAnimation)
    end
  end


  #These methods only play the animation and change the graphics.
  # To also change the species, call changeFormSpecies() instead
  def changeFormSpeciesCommonAnimation(oldForm, newForm, animation = "UltraBurst2")
    @battle.scene.pbChangePokemon(self, @pokemon)
    @battle.scene.pbCommonAnimation(animation, self)
    @battle.scene.pbRefreshOne(@index)
  end

  def changeFormSpeciesMoveAnimation(oldForm, newForm, moveID=:REFRESH)
    @battle.scene.pbChangePokemon(self, @pokemon)
    @battle.scene.pbAnimation(moveID, self,self)
    @battle.scene.pbRefreshOne(@index)
  end


end
