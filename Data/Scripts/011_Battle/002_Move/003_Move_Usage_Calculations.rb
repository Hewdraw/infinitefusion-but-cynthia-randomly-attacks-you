class PokeBattle_Move
  #=============================================================================
  # Move's type calculation
  #=============================================================================
  def pbBaseType(user)
    ret = @type
    if user.hasActiveItem?(:DUBIOUSDISC) && user.pokemon.battlevariables[:dubiousdisc]
      user.moves.each_with_index do |move, i|
        break if i > 3
        if move.name == @name
          ret = user.pokemon.battlevariables[:dubiousdisc][i]
        end
      end
    end
    if ret && user.abilityActive?
      ret = BattleHandlers.triggerMoveBaseTypeModifierAbility(user.ability,user,self,ret)
    end
    if ret && soundMove? && user.hasActiveItem?(:MMICROPHONE)
      ret = :SOUND
    end
    return ret
  end

  def pbCalcType(user)
    @powerBoost = false
    ret = pbBaseType(user)
    if ret && GameData::Type.exists?(:ELECTRIC)
      if @battle.field.effects[PBEffects::IonDeluge] && ret == :NORMAL
        ret = :ELECTRIC
        @powerBoost = false
      end
      if user.effects[PBEffects::Electrify]
        ret = :ELECTRIC
        @powerBoost = false
      end
    end
    return ret
  end

  #=============================================================================
  # Type effectiveness calculation
  #=============================================================================
  def pbCalcTypeModSingle(moveType,defType,user,target)
    ret = Effectiveness.calculate_one(moveType, defType)
    if @battle.pbCheckGlobalAbility([:GENERATIONAL, :GENERATIONALPLUS])
      case defType
      when :DARK
        ret = Effectiveness::NORMAL_EFFECTIVE_ONE if moveType == :PSYCHIC
      when :STEEL
        ret = Effectiveness::NORMAL_EFFECTIVE_ONE if moveType == :PSYCHIC
        ret = Effectiveness::NORMAL_EFFECTIVE_ONE if moveType == :NORMAL
      when :PSYCHIC
        ret = Effectiveness::INEFFECTIVE if moveType == :GHOST
      when :BUG
        ret = Effectiveness::SUPER_EFFECTIVE_ONE if moveType == :POISON
      when :POISON
        ret = Effectiveness::SUPER_EFFECTIVE_ONE if moveType == :BUG
      when :FAIRY
        ret = Effectiveness::NORMAL_EFFECTIVE_ONE if moveType == :DRAGON
      when :FIRE
        ret = Effectiveness::NORMAL_EFFECTIVE_ONE if moveType == :ICE
      end
    end
    # Ring Target
    if target.hasActiveItem?(:RINGTARGET)
      ret = Effectiveness::NORMAL_EFFECTIVE_ONE if Effectiveness.ineffective_type?(moveType, defType)
    end
    # Foresight
    if user.hasActiveAbility?([:SCRAPPY, :MINDSEYE, :TRUANTPLUS]) || target.effects[PBEffects::Foresight]
      ret = Effectiveness::NORMAL_EFFECTIVE_ONE if defType == :GHOST &&
                                                   Effectiveness.ineffective_type?(moveType, defType)
    end
    if user.hasActiveAbility?([:CORROSIONPLUS])
      ret = Effectiveness::SUPER_EFFECTIVE_ONE if defType == :STEEL &&
                                                   Effectiveness.ineffective_type?(moveType, defType)
    end
    if user.hasActiveAbility?([:DRAGONSMAWPLUS])
      ret = Effectiveness::NOT_VERY_EFFECTIVE_ONE if defType == :FAIRY &&
                                                   Effectiveness.ineffective_type?(moveType, defType)
    end
    if user.hasActiveAbility?([:SHADOWBOXER])
      ret = Effectiveness::SUPER_EFFECTIVE_ONE if [:DARK, :GHOST].include?(defType) &&
                                                   Effectiveness.ineffective_type?(moveType, defType) && punchingMove?
    end
    # Miracle Eye
    if target.effects[PBEffects::MiracleEye]
      ret = Effectiveness::NORMAL_EFFECTIVE_ONE if defType == :DARK &&
                                                   Effectiveness.ineffective_type?(moveType, defType)
    end
    # Delta Stream's weather
    if @battle.pbWeather == :StrongWinds
      ret = Effectiveness::NORMAL_EFFECTIVE_ONE if defType == :FLYING &&
                                                   Effectiveness.super_effective_type?(moveType, defType)
    end
    if @battle.pbWeather == :IntenseSand
      ret = Effectiveness::NORMAL_EFFECTIVE_ONE if defType == :GROUND &&
                                                   Effectiveness.super_effective_type?(moveType, defType)
    end
    # Grounded Flying-type Pokémon become susceptible to Ground moves
    if !target.airborne?
      ret = Effectiveness::NORMAL_EFFECTIVE_ONE if defType == :FLYING && moveType == :GROUND
    end
    if user.hasActiveAbility?(:CHARGEDEXPLOSIVE)
      ret = Effectiveness::NOT_VERY_EFFECTIVE_ONE if defType == :GROUND &&
                                                   Effectiveness.ineffective_type?(moveType, defType)
    end
    if user.hasActiveAbility?(:DEVOTIONTOTHECREATOR)
      ret = Effectiveness::NOT_VERY_EFFECTIVE_ONE if defType == :NORMAL &&
                                                   Effectiveness.ineffective_type?(moveType, defType)
    end
    if user.hasActiveAbility?(:THEMOON)
      ret = Effectiveness::INEFFECTIVE if moveType == :POSON
    end
    if target.hasActiveEmera?(:DEFENDGLOBE)
      ret = Effectiveness::INEFFECTIVE if defType == :BUG && moveType == :FLYING
    end
    if user.hasActiveItem?([:BLACKSHARD, :BLACKKNIFE])
      ret = Effectiveness::SUPER_EFFECTIVE_ONE if defType == :DARK
      ret = Effectiveness::SUPER_EFFECTIVE_ONE if defType == :GHOST
    end
    return ret
  end

  def pbCalcTypeMod(moveType,user,target,tera=nil)
    return Effectiveness::NORMAL_EFFECTIVE if !moveType
    return Effectiveness::NORMAL_EFFECTIVE if moveType == :GROUND &&
       (target.pbHasType?(:FLYING) || (target == tera && target.tera == :FLYING)) && target.hasActiveItem?(:IRONBALL) && @battle.field.effects[PBEffects::InverseRoom] == 0
    # Determine types
    tTypes = target.pbTypes(true)
    tTypes = [target.tera] if target == tera
    tTypes = [:QMARKS] if target.effects[PBEffects::VoidShadow] > 0
    # Get effectivenesses
    typeMods = [Effectiveness::NORMAL_EFFECTIVE_ONE] * 4   # 3 types max
    if (target.isShadowPokemon? || target.effects[PBEffects::VoidShadow] > 0) && (user.hasActiveItem?([:BLACKSHARD, :BLACKKNIFE]) || (user.hasActiveAbility?(:SHADOWBOXER) && punchingMove?)) 
      typeMods[0] = Effectiveness::SUPER_EFFECTIVE_ONE
    elsif (target.isShadowPokemon? || target.effects[PBEffects::VoidShadow] > 0) && [:SHADOWBALL, :SHADOWPUNCH, :SHADOWCLAW, :SHADOWSNEAK, :SHADOWFORCE, :SHADOWBONE].include?(@id)
      typeMods[0] = Effectiveness::NOT_VERY_EFFECTIVE_ONE
    elsif shadowMove?(user) || (user.hasActiveAbility?(:SUPERSHADOW) && user.stages[:EVASION] >= 1)
      if target.isShadowPokemon? || target.effects[PBEffects::VoidShadow] > 0 || target.hasActiveAbility?([:SHADOWSHIELD, :SHADOWSHIELDPLUS])
        typeMods[0] = Effectiveness::NOT_VERY_EFFECTIVE_ONE
      else
        typeMods[0] = Effectiveness::SUPER_EFFECTIVE_ONE
      end
    else
      if target == tera && target.tera == :FLYING
        target.effects[PBEffects::MagnetRise] += 1 #temporary airborne
        tTypes.each_with_index do |type,i|
          typeMods[i] = pbCalcTypeModSingle(moveType,type,user,target)
        end
        target.effects[PBEffects::MagnetRise] -= 1
      else
        tTypes.each_with_index do |type,i|
          type = :WATER if type == :GRASS && target.hasActiveItem?(:WELLSPRINGMASK)
          type = :FIRE if type == :GRASS && target.hasActiveItem?(:HEARTHFLAMEMASK)
          type = :ROCK if type == :GRASS && target.hasActiveItem?(:CORNERSTONEMASK)
          typeMods[i] = pbCalcTypeModSingle(moveType,type,user,target)
        end
      end
    end
    # Multiply all effectivenesses together
    ret = 1
    if @battle.field.effects[PBEffects::InverseRoom] > 0
      typeMods.each { |m| ret *= (Effectiveness::NORMAL_EFFECTIVE_ONE * Effectiveness::NORMAL_EFFECTIVE_ONE) / [m, 1].max}
    else
      typeMods.each { |m| ret *= m }
    end
    return ret
  end

  #=============================================================================
  # Accuracy check
  #=============================================================================
  def pbBaseAccuracy(user,target); return @accuracy; end

  # Accuracy calculations for one-hit KO moves and "always hit" moves are
  # handled elsewhere.
  def pbAccuracyCheck(user,target)
    return false if target.isCommander?
    # "Always hit" effects and "always hit" accuracy
    return true if target.effects[PBEffects::Telekinesis]>0
    return true if target.effects[PBEffects::Minimize] && tramplesMinimize?(1)
    baseAcc = pbBaseAccuracy(user,target)
    return true if baseAcc==0
    return false if @battle.pbCheckGlobalAbility([:GENERATIONAL, :GENERATIONALPLUS]) && @battle.pbRandom(256, user, target) == 255
    # Calculate all multiplier effects
    modifiers = {}
    modifiers[:base_accuracy]  = baseAcc
    modifiers[:accuracy_stage] = user.stages[:ACCURACY]
    modifiers[:evasion_stage]  = target.stages[:EVASION]
    modifiers[:accuracy_multiplier] = 1.0
    modifiers[:evasion_multiplier]  = 1.0
    pbCalcAccuracyModifiers(user,target,modifiers)
    # Check if move can't miss
    return true if modifiers[:base_accuracy] == 0
    # Calculation
    accStage = [[modifiers[:accuracy_stage], -6].max, 6].min + 6
    evaStage = [[modifiers[:evasion_stage], -6].max, 6].min + 6
    stageMul = [3,3,3,3,3,3, 3, 4,5,6,7,8,9]
    stageDiv = [9,8,7,6,5,4, 3, 3,3,3,3,3,3]
    accuracy = 100.0 * stageMul[accStage] / stageDiv[accStage]
    evasion  = 100.0 * stageMul[evaStage] / stageDiv[evaStage]
    accuracy = (accuracy * modifiers[:accuracy_multiplier]).round
    evasion  = (evasion  * modifiers[:evasion_multiplier]).round
    evasion = 1 if evasion < 1
    # Calculation
    randnumber = @battle.pbRandom(100, user, target)
    if target.isAffection? && randnumber >= (modifiers[:base_accuracy] - 10) * accuracy / evasion && randnumber < modifiers[:base_accuracy] * accuracy / evasion
      target.damageState.affectionmiss = true
      return false
    end
    return randnumber < modifiers[:base_accuracy] * accuracy / evasion
  end

  def pbCalcAccuracyModifiers(user,target,modifiers)
    # Ability effects that alter accuracy calculation
    if user.abilityActive?
      BattleHandlers.triggerAccuracyCalcUserAbility(user.ability,
         user,modifiers,target,self,@calcType)
      @battle.pbShowAbilitySplash(user) if user.hasActiveAbility?([:NOGUARD, :NOMERCY])
      @battle.pbHideAbilitySplash(user) if user.hasActiveAbility?([:NOGUARD, :NOMERCY])
    end
    BattleHandlers.triggerAccuracyCalcUserAbility(:EMERA,
       user,modifiers,target,self,@calcType)
    user.eachAlly do |b|
      next if !b.abilityActive?
      BattleHandlers.triggerAccuracyCalcUserAllyAbility(b.ability,
         user,modifiers,target,self,@calcType)
    end
    if target.abilityActive? && !@battle.moldBreaker
      BattleHandlers.triggerAccuracyCalcTargetAbility(target.ability,
         target,modifiers,user,self,@calcType)
      @battle.pbShowAbilitySplash(target) if target.hasActiveAbility?([:NOGUARD, :NOMERCY])
      @battle.pbHideAbilitySplash(target) if target.hasActiveAbility?([:NOGUARD, :NOMERCY])
    end
    # Item effects that alter accuracy calculation
    if user.itemActive?
      BattleHandlers.triggerAccuracyCalcUserItem(user.item,
         user,modifiers,target,self,@calcType)
    end
    if target.itemActive?
      BattleHandlers.triggerAccuracyCalcTargetItem(target.item,
         target,modifiers,user,self,@calcType)
    end
    # Other effects, inc. ones that set accuracy_multiplier or evasion_stage to
    # specific values
    if @battle.field.effects[PBEffects::Gravity] > 0 || target.hasActiveEmera?(:HEAVYCORE)
      modifiers[:accuracy_multiplier] *= 5 / 3.0
    end
    if user.effects[PBEffects::MicleBerry]
      user.effects[PBEffects::MicleBerry] = false
      modifiers[:accuracy_multiplier] *= 1.2
    end
    modifiers[:evasion_stage] = 0 if target.effects[PBEffects::Foresight] && modifiers[:evasion_stage] > 0
    modifiers[:evasion_stage] = 0 if target.effects[PBEffects::MiracleEye] && modifiers[:evasion_stage] > 0
  end

  #=============================================================================
  # Critical hit check
  #=============================================================================
  # Return values:
  #   -1: Never a critical hit.
  #    0: Calculate normally.
  #    1: Always a critical hit.
  def pbCritialOverride(user,target); return 0; end

  # Returns whether the move will be a critical hit.
  def pbIsCritical?(user,target)
    return false if target.pbOwnSide.effects[PBEffects::LuckyChant]>0
    # Set up the critical hit ratios
    ratios = (Settings::NEW_CRITICAL_HIT_RATE_MECHANICS) ? [24,8,2,1] : [16,8,4,3,2]
    c = 0
    # Ability effects that alter critical hit rate
    if c>=0 && user.abilityActive?
      c = BattleHandlers.triggerCriticalCalcUserAbility(user.ability,user,target,c)
      c += 1 if c >= 0 && user.hasActiveAbility?(:SHADOWLAUNCHEr) && pulseMove?
    end
    c = BattleHandlers.triggerCriticalCalcUserAbility(:EMERA,user,target,c) if c >= 0
    if c>=0 && target.abilityActive? && !@battle.moldBreaker
      c = BattleHandlers.triggerCriticalCalcTargetAbility(target.ability,target,user,c)
    end
    c = BattleHandlers.triggerCriticalCalcTargetAbility(:EMERA,target,user,c) if c >= 0
    # Item effects that alter critical hit rate
    if c>=0 && user.itemActive?
      c = BattleHandlers.triggerCriticalCalcUserItem(user.item,user,target,c)
    end
    c += 1 if c >= 0 && user.hasActiveItem?(:REAPERCLOTH) && punchingMove?
    c += 1 if c >= 0 && user.hasActiveItem?(:GUNDRIVE) && [:TECHNOBLAST, :TECHNOBLASTPLUS].include?(@id) && user.isFusionOf([:GENESECT, :ROTOM, :WASHROTOM, :HEATROTOM, :FROSTROTOM, :FANROTOM, :MOWROTOM, :STEREOROTOM, :DRONEROTOM, :BIKEROTOMMIRAIDON, :BIKEROTOMKORAIDON, :BIKEROTOMCYCLIZAR, :PHONEROTOM])
    if c>=0 && target.itemActive?
      c = BattleHandlers.triggerCriticalCalcTargetItem(target.item,target,user,c)
    end
    return false if c<0
    c += 1 if highCriticalRate?
    c += user.effects[PBEffects::FocusEnergy]
    c += 1 if user.hyperReversed?
    if @id == :SHADOWABYSS
      ohkoratio = [24, 16, 8, 4]
      tempc = [c, ohkoratio.length-1].min
      if @battle.pbRandom(ohkoratio[c], user, target) == 0
        target.damageState.abyssohko = true
      end
    end
    # Move-specific "always/never a critical hit" effects
    case pbCritialOverride(user,target)
    when 1,true  then return true
    when -1 then return false
    end
    # Other effects
    return true if user.hasActiveItem?(:MANKEYPAW)
    return true if c>50   # Merciless
    return true if user.effects[PBEffects::LaserFocus]>0
    if user.hasActiveItem?(:SITRUSPAW)
      @battle.pbCommonAnimation("EatBerry",user)
      user.pbRemoveItem()
      return true
    end
    c = ratios.length-1 if c>=ratios.length
    # Calculation
    if user.hasActiveAbility?([:GENERATIONAL, :GENERATIONALPLUS])
      return true if c > 0
      return @battle.pbRandom(100, user, target) < user.pokemon.species_data.base_stats[:SPEED] * 100 / 512
    end
    randnumber = @battle.pbRandom(ratios[c], user, target)
    if user.isAffection? && randnumber == 1
      target.damageState.affectioncritical = true
      return true
    end
    return randnumber==0
  end

  #=============================================================================
  # Damage calculation
  #=============================================================================
  def pbBaseDamage(baseDmg,user,target);              return baseDmg;    end
  def pbBaseDamageMultiplier(damageMult,user,target); return damageMult; end
  def pbModifyDamage(damageMult,user,target);         return damageMult; end

  def pbGetAttackStats(user,target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if user.hasActiveAbility?(:KEYCHANGE)
      if attack > spatk
        return user.attack, user.stages[:ATTACK] + 6
      end
      return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
    end
    special = specialMove?
    special = [:FIRE, :WATER, :GRASS, :DRAGON, :ELECTRIC, :DARK, :PSYCHIC, :ICE, :FAIRY, :SOUND].include?(@type) if user.hasActiveAbility?([:GENERATIONAL, :GENERATIONALPLUS])
    if special
      return user.attack, user.stages[:ATTACK] if user.hasActiveAbility?(:OBLITERATE)
      return target.spatk, target.stages[:SPECIAL_ATTACK] + 6 if user.hasActiveItem?(:LUCKYPUNCH) && user.isFusionOf([:HAPPINY, :CHANSEY, :BLISSEY])
      return user.attack * 0.9, user.stages[:ATTACK] + 6 if user.hasActiveEmera?(:AURORDROP) && attack * 0.9 > spatk
      return user.spatk, user.stages[:SPECIAL_ATTACK]+6
    end
    return user.spatk * 0.9, user.stages[:SPECIAL_ATTACK] + 6 if user.hasActiveEmera?(:AURORDROP) && spatk * 0.9 > attack
    return user.attack, user.stages[:ATTACK]+6
  end

  def pbGetDefenseStats(user,target)
    special = specialMove?
    special = [:FIRE, :WATER, :GRASS, :DRAGON, :ELECTRIC, :DARK, :PSYCHIC, :ICE, :FAIRY, :SOUND].include?(@type) if user.hasActiveAbility?([:GENERATIONAL, :GENERATIONALPLUS])
    if special
      return target.defense, target.stages[:DEFENSE]+6 if user.hasActiveItem?(:DEEPSEATOOTH)
      return target.spdef, target.stages[:SPECIAL_DEFENSE]+6
    end
    return target.defense, target.stages[:DEFENSE]+6
  end

  def pbCalcDamage(user,target,numTargets=1)
    return if statusMove?
    if target.damageState.disguise
      target.damageState.calcDamage = 1
      return
    end
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    # Get the move's type
    type = @calcType   # nil is treated as physical
    type = :QMARKS if type == :STELLAR
    # Calculate whether this hit deals critical damage
    target.damageState.critical = pbIsCritical?(user,target)
    # Calcuate base power of move
    baseDmg = pbBaseDamage(@baseDamage,user,target)
    # Calculate user's attack stat
    atk, atkStage = pbGetAttackStats(user,target)
    if !target.hasActiveAbility?(:UNAWARE) || @battle.moldBreaker
      atkStage = 6 if target.damageState.critical && atkStage<6
      atk = (atk.to_f*stageMul[atkStage]/stageDiv[atkStage]).floor
    end
    # Calculate target's defense stat
    defense, defStage = pbGetDefenseStats(user,target)
    if !user.hasActiveAbility?(:UNAWARE)
      defStage = 6 if target.damageState.critical && defStage>6
      defense = (defense.to_f*stageMul[defStage]/stageDiv[defStage]).floor
    end
    # Calculate all multiplier effects
    multipliers = {
      :base_damage_multiplier  => 1.0,
      :attack_multiplier       => 1.0,
      :defense_multiplier      => 1.0,
      :final_damage_multiplier => 1.0
    }
    pbCalcDamageMultipliers(user,target,numTargets,type,baseDmg,multipliers)
    # Main damage calculation
    baseDmg = [(baseDmg * multipliers[:base_damage_multiplier]).round, 1].max
    atk     = [(atk     * multipliers[:attack_multiplier]).round, 1].max
    defense = [(defense * multipliers[:defense_multiplier]).round, 1].max
    damage  = (((2.0 * user.level / 5 + 2).floor * baseDmg * atk / defense).floor / 50).floor + 2
    damage  = [(damage  * multipliers[:final_damage_multiplier]).round, 1].max
    target.damageState.calcDamage = damage
  end

  def pbCalcDamageMultipliers(user,target,numTargets,type,baseDmg,multipliers)
    # Global abilities
    if (@battle.pbCheckGlobalAbility(:DARKAURA) && type == :DARK) ||
       (@battle.pbCheckGlobalAbility([:FAIRYAURA, :LEVITATIONAURA]) && type == :FAIRY)
      if @battle.pbCheckGlobalAbility(:AURABREAK)
        multipliers[:base_damage_multiplier] /= 4 / 3.0
      else
        multipliers[:base_damage_multiplier] *= 4 / 3.0
      end
    end
    if (@battle.pbCheckGlobalAbility(:DARKAURAPLUS) && type == :DARK) ||
       (@battle.pbCheckGlobalAbility(:FAIRYAURAPLUS) && type == :FAIRY)
      if @battle.pbCheckGlobalAbility(:AURABREAK)
        multipliers[:base_damage_multiplier] /= 3 / 2.0
      else
        multipliers[:base_damage_multiplier] *= 3 / 2.0
      end
    end
    if @battle.pbCheckGlobalAbility([:GENERATIONAL, :GENERATIONALPLUS]) && explosionMove?
      multipliers[:base_damage_multiplier] *= 2
    end
    if @battle.pbCheckGlobalAbility([:SWORDOFRUIN, :HUGESHADOW]) && !target.hasActiveAbility?([:SWORDOFRUIN, :HUGESHADOW])
      multipliers[:defense_multiplier] *= 0.75
    end
    if @battle.pbCheckGlobalAbility(:DARKNOVA) && !target.hasActiveAbility?(:DARKNOVA)
      multipliers[:defense_multiplier] *= 0.7
    end
    # Ability effects that alter damage
    if user.abilityActive?
      BattleHandlers.triggerDamageCalcUserAbility(user.ability,
         user,target,self,multipliers,baseDmg,type)
    end
    BattleHandlers.triggerDamageCalcUserAbility(:EMERA,
       user,target,self,multipliers,baseDmg,type)
    if !@battle.moldBreaker
      # NOTE: It's odd that the user's Mold Breaker prevents its partner's
      #       beneficial abilities (i.e. Flower Gift boosting Atk), but that's
      #       how it works.
      user.eachAlly do |b|
        next if !b.abilityActive?
        BattleHandlers.triggerDamageCalcUserAllyAbility(b.ability,
           b,user,target,self,multipliers,baseDmg,type)
      end
      if target.abilityActive?
        BattleHandlers.triggerDamageCalcTargetAbility(target.ability,
           target,user,self,multipliers,baseDmg,type) if !@battle.moldBreaker
        BattleHandlers.triggerDamageCalcTargetAbilityNonIgnorable(target.ability,
           target,user,self,multipliers,baseDmg,type)
      end
      target.eachAlly do |b|
        next if !b.abilityActive?
        BattleHandlers.triggerDamageCalcTargetAllyAbility(b.ability,
           b,user,target,self,multipliers,baseDmg,type)
      end
    end
    BattleHandlers.triggerDamageCalcTargetAbility(:EMERA,
       target,user,self,multipliers,baseDmg,type)

    # Item effects that alter damage
    if user.itemActive?
      BattleHandlers.triggerDamageCalcUserItem(user.item,
         user,target,self,multipliers,baseDmg,type)
    end
    if target.itemActive?
      BattleHandlers.triggerDamageCalcTargetItem(target.item,
         target,user,self,multipliers,baseDmg,type)
    end
    # Parental Bond's second attack
    if user.effects[PBEffects::ParentalBond]==1
      multipliers[:base_damage_multiplier] /= 4.0
    end
    if user.effects[PBEffects::ParentalBond]==11
      multipliers[:base_damage_multiplier] /= 2.0
    end
    # Other
    if user.effects[PBEffects::MeFirst]
      multipliers[:base_damage_multiplier] *= 1.5
    end
    if user.effects[PBEffects::HelpingHand] && !self.is_a?(PokeBattle_Confusion)
      multipliers[:base_damage_multiplier] *= 1.5
    end
    if user.effects[PBEffects::Charge]>0 && type == :ELECTRIC
      multipliers[:base_damage_multiplier] *= 2.0
    end
    # Mud Sport
    if type == :ELECTRIC
      @battle.eachBattler do |b|
        next if !b.effects[PBEffects::MudSport]
        multipliers[:base_damage_multiplier] /= 3.0
        break
      end
      if @battle.field.effects[PBEffects::MudSportField]>0
        multipliers[:base_damage_multiplier] /= 3.0
      end
    end
    # Water Sport
    if type == :FIRE
      @battle.eachBattler do |b|
        next if !b.effects[PBEffects::WaterSport]
        multipliers[:base_damage_multiplier] /= 3.0
        break
      end
      if @battle.field.effects[PBEffects::WaterSportField]>0
        multipliers[:base_damage_multiplier] /= 3.0
      end
    end
    # Terrain moves
    case @battle.field.terrain
    when :Electric
      multipliers[:base_damage_multiplier] *= 1.5 if (type == :ELECTRIC || @id == [:HYDROBURST].include?(@id)) && user.affectedByTerrain?
    when :Grassy
      multipliers[:base_damage_multiplier] *= 1.5 if type == :GRASS && user.affectedByTerrain?
    when :Psychic
      multipliers[:base_damage_multiplier] *= 1.5 if type == :PSYCHIC && user.affectedByTerrain?
    when :Misty
      multipliers[:base_damage_multiplier] /= 1.3 if target.pbHasType?(:FAIRY) && target.affectedByTerrain?
    end
    multipliers[:base_damage_multiplier] *= 1.5 if type == :BUG && @battle.field.effects[PBEffects::Web]
    # Badge multipliers
    if @battle.internalBattle
      if user.pbOwnedByPlayer?
        if physicalMove? && @battle.pbPlayer.badge_count >= Settings::NUM_BADGES_BOOST_ATTACK
          multipliers[:attack_multiplier] *= 1.1
        elsif specialMove? && @battle.pbPlayer.badge_count >= Settings::NUM_BADGES_BOOST_SPATK
          multipliers[:attack_multiplier] *= 1.1
        end
      end
      if target.pbOwnedByPlayer?
        if physicalMove? && @battle.pbPlayer.badge_count >= Settings::NUM_BADGES_BOOST_DEFENSE
          multipliers[:defense_multiplier] *= 1.1
        elsif specialMove? && @battle.pbPlayer.badge_count >= Settings::NUM_BADGES_BOOST_SPDEF
          multipliers[:defense_multiplier] *= 1.1
        end
      end
    end
    if user.isShadowPokemon? || user.hasActiveEmera?(:MINIREMO)
      multipliers[:attack_multiplier] *= 1.2
    end
    if target.isShadowPokemon? || user.hasActiveEmera?(:MINIREMO)
      multipliers[:defense_multiplier] /= 1.2
    end
    if @battle.hasSubstitute(target) && @id == :SHADOWBREAK
      multipliers[:final_damage_multiplier] *= 0.5
    end
    # Multi-targeting attacks
    if numTargets>1
      multipliers[:final_damage_multiplier] *= 0.75
    end
    # Weather
    case @battle.pbWeather
    when :Sun, :HarshSun
      if type == :FIRE || [:HYDROSTEAM, :HYDROSTEAMPLUS, :HYDROBURST].include?(@id)
        multipliers[:final_damage_multiplier] *= 1.5
      elsif type == :WATER
        multipliers[:final_damage_multiplier] /= 2
      end
    when :Rain, :HeavyRain
      if type == :FIRE
        multipliers[:final_damage_multiplier] /= 2
      elsif type == :WATER
        multipliers[:final_damage_multiplier] *= 1.5
      end
    when :Sandstorm, :IntenseSand
      if (target.hasActiveAbility?(:ADAPTINGSANDS) || target.pbHasType?(:ROCK)) && specialMove? && @function != "122"   # Psyshock
        multipliers[:defense_multiplier] *= 1.5
      end
      if @battle.pbWeather == :IntenseSand
        if target.pbHasType?(:DRAGON) && physicalMove?
          multipliers[:defense_multiplier] *= 1.5
        end
        if target.pbHasType?(:GROUND) && specialMove?
          multipliers[:defense_multiplier] *= 1.5
        end
        if type == :GROUND
          multipliers[:final_damage_multiplier] *= 1.5
        end
      end
    when :Snow
      if target.pbHasType?(:ICE) && physicalMove? && @function != "202"
        multipliers[:defense_multiplier] *= 1.5
      end
    when :ShadowSky
      if shadowMove?(user)
        multipliers[:final_damage_multiplier] *= 1.5
      end
    end
    # Critical hits
    if target.damageState.critical
      if Settings::NEW_CRITICAL_HIT_RATE_MECHANICS
        multipliers[:final_damage_multiplier] *= 1.5
      else
        multipliers[:final_damage_multiplier] *= 2
      end
      multipliers[:final_damage_multiplier] * 0.3 if target.hasActiveAbility?(:ANGERPOINTPLUS)
    end
    # Random variance
    if !self.is_a?(PokeBattle_Confusion)
      random = 100 - @battle.pbRandom(16, user, target)
      multipliers[:final_damage_multiplier] *= random / 100.0
    end
    # STAB
    if type && user.pbHasType?(type) || (user.hasActiveEmera?(:KNIFE) && [:KNIFE, :KNIFEPLUS].include?(@id))
      if user.hasActiveAbility?([:ADAPTABILITY, :ADAPTINGPIXELS, :ADAPTIVETECHNICIAN])
        multipliers[:final_damage_multiplier] *= 2
      else
        multipliers[:final_damage_multiplier] *= 1.5
      end
    end
    if type && user.pokemon.unteraTypes != []
      if user.pokemon.unteraTypes.include?(:STELLAR)
        if user.stellarmoves == nil
          user.stellarmoves = []
        end
        if !user.stellarmoves.include?(type)
          user.stellarmoves.append(type)
          if type && user.pokemon.unteraTypes.include?(type)
            multipliers[:final_damage_multiplier] *= 1.5
          else
            multipliers[:final_damage_multiplier] *= 1.2
          end
        end
      else
        if type && user.pokemon.unteraTypes.include?(type)
          multipliers[:final_damage_multiplier] *= 1.5
        end
      end
    end
    # Type effectiveness
    multipliers[:final_damage_multiplier] *= target.damageState.typeMod.to_f / Effectiveness::NORMAL_EFFECTIVE
    # Burn
    if user.status == :BURN && physicalMove? && damageReducedByBurn? &&
       !user.hasActiveAbility?([:GUTS, :GUTSPLUS, :WILDFIRE])
      multipliers[:final_damage_multiplier] /= 2.0
    end
    # Frostbite
    if user.status == :FROZEN && specialMove? && !user.hasActiveAbility?([:ICEBODY, :GUTSPLUS])
      multipliers[:final_damage_multiplier] /= 2.0
    end
    # Drowsy
    if target.status == :SLEEP && !(((target.pbHasMove?(:SLEEPTALK) || target.pbHasMove?(:SNORE)) && !target.hasActiveEmera?([:STICKYKEY, :KEY])) || target.hasActiveAbility?([:TRUEEYE, :GUTSPLUS]))
      multipliers[:final_damage_multiplier] *= 4.0/3.0
    end
    # Aurora Veil, Reflect, Light Screen
    if !ignoresReflect? && !target.damageState.critical &&
       !(user.hasActiveAbility?([:INFILTRATOR, :CHARGEDEXPLOSIVE, :TRUANTPLUS, :GOLDENRATIO]) || ["201", "213", "353"].include?(@function)) && !(user && user.hasActiveAbility?(:VOCALOID) && soundMove?)
      if target.pbOwnSide.effects[PBEffects::AuroraVeil] > 0
        if @battle.pbSideBattlerCount(target)>1
          multipliers[:final_damage_multiplier] *= 2 / 3.0
        else
          multipliers[:final_damage_multiplier] /= 2
        end
      elsif target.pbOwnSide.effects[PBEffects::Reflect] > 0 && physicalMove?
        if @battle.pbSideBattlerCount(target)>1
          multipliers[:final_damage_multiplier] *= 2 / 3.0
        else
          multipliers[:final_damage_multiplier] /= 2.0
        end
      elsif target.pbOwnSide.effects[PBEffects::LightScreen] > 0 && specialMove?
        if @battle.pbSideBattlerCount(target) > 1
          multipliers[:final_damage_multiplier] *= 2 / 3.0
        else
          multipliers[:final_damage_multiplier] /= 2.0
        end
      end
    end
    if user.pbOwnSide.effects[PBEffects::ShadowVeil] > 0 && specialMove?
        if @battle.pbSideBattlerCount(target) > 1
          multipliers[:final_damage_multiplier] *= 1.35
        else
          multipliers[:final_damage_multiplier] *= 1.5
        end
    end
    if target.effects[PBEffects::ShadowBlock]
      multipliers[:final_damage_multiplier] /= 2.0
    end
    # Minimize
    if target.effects[PBEffects::Minimize] && tramplesMinimize?(2)
      multipliers[:final_damage_multiplier] *= 2
    end
    if protectPenalty? && (target.effects[PBEffects::Protect] || target.effects[PBEffects::KingsShield] || target.effects[PBEffects::Obstruct] || target.effects[PBEffects::SpikyShield] || target.effects[PBEffects::BanefulBunker] || target.effects[PBEffects::BurningBulwark] || target.pbOwnSide.effects[PBEffects::MatBlock] || target.effects[PBEffects::ShieldAndCounter])
      multipliers[:final_damage_multiplier] /= 4.0
    end
    if @id == :SHADOWBREAK && (target.effects[PBEffects::Protect] || target.effects[PBEffects::KingsShield] || target.effects[PBEffects::Obstruct] || target.effects[PBEffects::SpikyShield] || target.effects[PBEffects::BanefulBunker] || target.effects[PBEffects::BurningBulwark] || target.pbOwnSide.effects[PBEffects::MatBlock] || target.effects[PBEffects::ShieldAndCounter])
      multipliers[:final_damage_multiplier] /= 2.0
    end
    # Move-specific base damage modifiers
    multipliers[:base_damage_multiplier] = pbBaseDamageMultiplier(multipliers[:base_damage_multiplier], user, target)
    # Move-specific final damage modifiers
    multipliers[:final_damage_multiplier] = pbModifyDamage(multipliers[:final_damage_multiplier], user, target)
  end

  #=============================================================================
  # Additional effect chance
  #=============================================================================
  def pbAdditionalEffectChance(user,target,effectChance=0)
    return 0 if target.hasActiveAbility?([:SHIELDDUST, :TYRANNY, :DISCORD]) && !@battle.moldBreaker
    ret = (effectChance>0) ? effectChance : @addlEffect
    ret *= 2 if user.hasActiveAbility?(:SERENEGRACE)
    ret *= 2 if user.pbOwnSide.effects[PBEffects::Rainbow]>0
    if [:Snow, :Hail].include?(@battle.pbWeather)
      if ["00C", "00D", "00E", "017", "0A4", "0C5", "0C6", "135", "187", "235", "284", "291", "293"].include?(@function)
        ret *= 1.5
      end
      if @function == "237" && user.item_id == :CHILLDRIVE
        ret *= 1.5
      end
    end
    if [:Sun, :HarshSun].include?(@battle.pbWeather)
      if ["00A", "00B", "017", "0A4", "0C6", "0FE", "235"].include?(@function)
        ret *= 1.5
      end
      if @function == "237" && user.item_id == :BURNDRIVE
        ret *= 1.5
      end
    end
    if [:Rain, :HeavyRain].include?(@battle.pbWeather)
      if ["007", "008", "009", "017", "0A4", "0C5", "0CC", "0FD", "235", "291"].include?(@function)
        ret *= 1.5
      end
      if @function == "237" && user.item_id == :SHOCKDRIVE
        ret *= 1.5
      end
    end
    if [:Sandstorm, :IntenseSand].include?(@battle.pbWeather)
      if ["005", "006", "0BE", "159"].include?(@function)
        ret *= 1.5
      end
    end
    if [:ShadowSky].include?(@battle.pbWeather)
      if ["444"].include?(@function)
        ret *= 1.5
      end
    end
    if [:Shadow].include?(@battle.field.terrain)
      if ["444"].include?(@function)
        ret *= 2
      end
    end
    ret *= 2 if user.hasActiveEmera?(:HAMBURGERSTEAK) && @id == :ROCKSMASH
    ret /= 2 if target.hasActiveEmera?(:LUCKYCHARM)
    ret += 10 if user.hasActiveItem?(:UPGRADE) if ret > 0
    ret = 100 if $DEBUG && Input.press?(Input::CTRL)
    return ret
  end

  # NOTE: Flinching caused by a move's effect is applied in that move's code,
  #       not here.
  def pbFlinchChance(user,target)
    return 0 if flinchingMove?
    return 0 if target.hasActiveAbility?([:SHIELDDUST, :TYRANNY, :DISCORD]) && !@battle.moldBreaker
    ret = 0
    if user.hasActiveAbility?([:STENCH, :TYRANNY],true)
      ret = 10
    elsif user.hasActiveItem?([:KINGSROCK,:RAZORFANG],true)
      ret = 10
    end
    ret *= 2 if user.hasActiveAbility?(:SERENEGRACE) ||
                user.pbOwnSide.effects[PBEffects::Rainbow]>0
    ret /= 2 if target.hasActiveEmera?(:LUCKYCHARM)
    return ret
  end
end
