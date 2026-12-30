#===============================================================================
# SpeedCalcAbility handlers
#===============================================================================

BattleHandlers::SpeedCalcAbility.add(:CHLOROPHYLL,
  proc { |ability,battler,mult|
    next mult * 2 if [:Sun, :HarshSun].include?(battler.battle.pbWeather)
  }
)

BattleHandlers::SpeedCalcAbility.copy(:CHLOROPHYLL, :CHLOROPHYLLPLUS)

BattleHandlers::SpeedCalcAbility.add(:COMPETITIVEPLUS,
  proc { |ability,battler,mult|
    next mult * 1.1
  }
)

BattleHandlers::SpeedCalcAbility.add(:FLAREBOOSTPLUS,
  proc { |ability,battler,mult|
    next mult * 1.1 if user.burned?
  }
)

BattleHandlers::SpeedCalcAbility.add(:CURSEDBODYPLUS,
  proc { |ability,battler,mult|
    next mult*2.0/3.0
  }
)


BattleHandlers::SpeedCalcAbility.add(:PROTOSYNTHESIS,
  proc { |ability,battler,mult|
    next mult*1.5 if battler.effects[PBEffects::Protosynthesis] % 10 == 5
  }
)

BattleHandlers::SpeedCalcAbility.add(:QUARKDRIVE,
  proc { |ability,battler,mult|
    next mult*1.5 if battler.effects[PBEffects::QuarkDrive] % 10 == 5
  }
)

BattleHandlers::SpeedCalcAbility.add(:BEASTBOOSTPLUS,
  proc { |ability,battler,mult|
    userStats = battler.plainStats
    lowestStatValue = 9999
    loweststat = nil
    userStats.each_value { |value| lowestStatValue = value if lowestStatValue > value }
    GameData::Stat.each_main_battle do |s|
      next if userStats[s.id] > lowestStatValue
      loweststat = s.id
      break
    end
    next mult*1.2 if loweststat == :SPEED
  }
)

BattleHandlers::SpeedCalcAbility.add(:QUICKFEET,
  proc { |ability,battler,mult|
    next mult*1.5 if battler.pbHasAnyStatus?
  }
)

BattleHandlers::SpeedCalcAbility.add(:RAVENOUS,
  proc { |ability,battler,mult|
    next mult*1.3 if battler.pbHasAnyStatus?
  }
)

BattleHandlers::SpeedCalcAbility.add(:SANDRUSH,
  proc { |ability,battler,mult|
    next mult * 2 if [:Sandstorm, :IntenseSand].include?(battler.battle.pbWeather)
  }
)

BattleHandlers::SpeedCalcAbility.add(:SHADOWSTREAM,
  proc { |ability,battler,mult|
    next mult * 2 if [:Sandstorm, :IntenseSand, :ShadowSky].include?(battler.battle.pbWeather)
  }
)

BattleHandlers::SpeedCalcAbility.add(:DARKRUSH,
  proc { |ability,battler,mult|
    next mult * 2 if [:ShadowSky].include?(battler.battle.pbWeather)
    next mult*2 if battler.battle.field.terrain == :Shadow
  }
)

BattleHandlers::SpeedCalcAbility.add(:SLOWSTART,
  proc { |ability,battler,mult|
    next mult/2 if battler.effects[PBEffects::SlowStart]>0
  }
)

BattleHandlers::SpeedCalcAbility.add(:SLUSHRUSH,
  proc { |ability,battler,mult|
    next mult * 2 if [:Hail, :Snow].include?(battler.battle.pbWeather)
  }
)

BattleHandlers::SpeedCalcAbility.add(:SURGESURFER,
  proc { |ability,battler,mult|
    next mult*2 if battler.battle.field.terrain == :Electric
  }
)

BattleHandlers::SpeedCalcAbility.add(:SWIFTSWIM,
  proc { |ability,battler,mult|
    next mult * 2 if [:Rain, :HeavyRain].include?(battler.battle.pbWeather)
  }
)

BattleHandlers::SpeedCalcAbility.add(:DARKMATTER,
  proc { |ability,battler,mult|
    next mult * 2 if [:ShadowSky].include?(battler.battle.pbWeather)
  }
)

BattleHandlers::SpeedCalcAbility.add(:ANTHOCYANIDIN,
  proc { |ability,battler,mult|
    next mult * 2 if [:ShadowSky].include?(battler.battle.pbWeather) || battler.battle.field.terrain == :Shadow
  }
)

BattleHandlers::SpeedCalcAbility.add(:SHADOWDISH,
  proc { |ability,battler,mult|
    next mult * 1.1 if [:Rain, :HeavyRain, :ShadowSky].include?(battler.battle.pbWeather)
  }
)

BattleHandlers::SpeedCalcAbility.add(:UNBURDEN,
  proc { |ability,battler,mult|
    next mult*2 if battler.effects[PBEffects::Unburden] && !battler.item
  }
)

BattleHandlers::SpeedCalcAbility.add(:PINHITTER,
  proc { |ability,battler,mult|
    next mult*1.3
  }
)

BattleHandlers::SpeedCalcAbility.add(:TOOFASTTOOSOON,
  proc { |ability,battler,mult|
    mults[:attack_multiplier] *= 1 + (0.4 * user.effects[PBEffects::TooFastTooSoon])
  }
)

#===============================================================================
# WeightCalcAbility handlers
#===============================================================================

BattleHandlers::WeightCalcAbility.add(:HEAVYMETAL,
  proc { |ability,battler,w|
    next w*2
  }
)

BattleHandlers::WeightCalcAbility.copy(:HEAVYMETAL, :FULLMETALBODYPLUS)

BattleHandlers::WeightCalcAbility.add(:LIGHTMETAL,
  proc { |ability,battler,w|
    next [w/2,1].max
  }
)

#===============================================================================
# AbilityOnHPDroppedBelowHalf handlers
#===============================================================================

BattleHandlers::AbilityOnHPDroppedBelowHalf.add(:EMERGENCYEXIT,
  proc { |ability,battler,battle|
    next false if battler.effects[PBEffects::SkyDrop]>=0 || battler.inTwoTurnAttack?("0CE")   # Sky Drop
    # In wild battles
    if battle.wildBattle?
      next false if battler.opposes? && battle.pbSideBattlerCount(battler.index)>1
      next false if !battle.pbCanRun?(battler.index)
      battle.pbShowAbilitySplash(battler,true)
      battle.pbHideAbilitySplash(battler)
      pbSEPlay("Battle flee")
      battle.pbDisplay(_INTL("{1} fled from battle!",battler.pbThis))
      battle.decision = 3   # Escaped
      next true
    end
    # In trainer battles
    next false if battle.pbAllFainted?(battler.idxOpposingSide)
    next false if !battle.pbCanSwitch?(battler.index)   # Battler can't switch out
    next false if !battle.pbCanChooseNonActive?(battler.index)   # No Pokémon can switch in
    battle.pbShowAbilitySplash(battler,true)
    battle.pbHideAbilitySplash(battler)
    if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("{1}'s {2} activated!",battler.pbThis,battler.abilityName))
    end
    battle.pbDisplay(_INTL("{1} went back to {2}!",
       battler.pbThis,battle.pbGetOwnerName(battler.index)))
    if battle.endOfRound   # Just switch out
      battle.scene.pbRecall(battler.index) if !battler.fainted?
      battler.pbAbilitiesOnSwitchOut   # Inc. primordial weather check
      next true
    end
    newPkmn = battle.pbGetReplacementPokemonIndex(battler.index)   # Owner chooses
    next false if newPkmn<0   # Shouldn't ever do this
    battle.pbRecallAndReplace(battler.index,newPkmn)
    battle.pbClearChoice(battler.index)   # Replacement Pokémon does nothing this round
    next true
  }
)

BattleHandlers::AbilityOnHPDroppedBelowHalf.copy(:EMERGENCYEXIT,:WIMPOUT,:VOICEOFTHEFOREST)

#===============================================================================
# StatusCheckAbilityNonIgnorable handlers
#===============================================================================

BattleHandlers::StatusCheckAbilityNonIgnorable.add(:COMATOSE,
  proc { |ability,battler,status|
    next false if !battler.isSpecies?(:KOMALA)
    next true if status.nil? || status == :SLEEP
  }
)

#===============================================================================
# StatusImmunityAbility handlers
#===============================================================================

BattleHandlers::StatusImmunityAbility.add(:FLOWERVEIL,
  proc { |ability,battler,status|
    next true if battler.pbHasType?(:GRASS)
  }
)

BattleHandlers::StatusImmunityAbility.add(:IMMUNITY,
  proc { |ability,battler,status|
    next true if status == :POISON
  }
)

BattleHandlers::StatusImmunityAbility.add(:INSOMNIA,
  proc { |ability,battler,status|
    next true if status == :SLEEP
  }
)

BattleHandlers::StatusImmunityAbility.copy(:INSOMNIA,:SWEETVEIL,:VITALSPIRIT,:PSYCHOBREAK,:PSYCHOTICBREAKER)

BattleHandlers::StatusImmunityAbility.add(:LEAFGUARD,
  proc { |ability,battler,status|
    next true if [:Sun, :HarshSun].include?(battler.battle.pbWeather)
  }
)

BattleHandlers::StatusImmunityAbility.add(:LIMBER,
  proc { |ability,battler,status|
    next true if status == :PARALYSIS
  }
)

BattleHandlers::StatusImmunityAbility.add(:MAGMAARMOR,
  proc { |ability,battler,status|
    next true if status == :FROZEN
  }
)

BattleHandlers::StatusImmunityAbility.add(:WATERVEIL,
  proc { |ability,battler,status|
    next true if status == :BURN
  }
)

BattleHandlers::StatusImmunityAbility.copy(:WATERVEIL,:WATERBUBBLE)

BattleHandlers::StatusImmunityAbility.add(:PURIFYINGSALT,
  proc { |ability,battler,status|
    next true
  }
)

BattleHandlers::StatusImmunityAbility.add(:THICKFATPLUS,
  proc { |ability,battler,status|
    next true if [:BURN, :FROZEN].include?(status)
  }
)

#===============================================================================
# StatusImmunityAbilityNonIgnorable handlers
#===============================================================================

BattleHandlers::StatusImmunityAbilityNonIgnorable.add(:COMATOSE,
  proc { |ability,battler,status|
    next true if battler.isSpecies?(:KOMALA)
  }
)

BattleHandlers::StatusImmunityAbilityNonIgnorable.add(:SHIELDSDOWN,
  proc { |ability,battler,status|
    next true if battler.isFusionOf(:MINIOR_C) && battler.form<7
  }
)

#===============================================================================
# StatusImmunityAllyAbility handlers
#===============================================================================

BattleHandlers::StatusImmunityAllyAbility.add(:FLOWERVEIL,
  proc { |ability,battler,status|
    next true if battler.pbHasType?(:GRASS)
  }
)

BattleHandlers::StatusImmunityAbility.add(:SWEETVEIL,
  proc { |ability,battler,status|
    next true if status == :SLEEP
  }
)

#===============================================================================
# AbilityOnStatusInflicted handlers
#===============================================================================

BattleHandlers::AbilityOnStatusInflicted.add(:SYNCHRONIZE,
  proc { |ability,battler,user,status|
    next if !user || user.index==battler.index
    status = :WITHER if status == :POISON && battler.hasActiveEmera?(:WITHERSKULL)
    battler.battle.pbShowAbilitySplash(battler)
    case status
    when :POISON
      if user.pbCanInflictStatus?(:POISON, battler, false, nil, false, true)
        user.pbPoison()
      end
    when :BURN
      if user.pbCanInflictStatus?(:BURN, battler, false, nil, false, true)
        user.pbBurn()
      end
    when :PARALYSIS
      if user.pbCanInflictStatus?(:PARALYSIS, battler, false, nil, false, true)
        user.pbParalyze()
      end
    when :SLEEP
      if user.pbCanInflictStatus?(:SLEEP, battler, false, nil, false, true)
        user.pbSleep()
      end
    when :FROZEN
      if user.pbCanInflictStatus?(:FROZEN, battler, false, nil, false, true)
        user.pbFreeze()
      end
    when :WITHER
      if user.pbCanInflictStatus?(:WITHER, battler, false, nil, false, true)
        user.pbWither()
      end
    when :HYPERREVERSE
      if user.pbCanInflictStatus?(:HYPERREVERSE, battler, false, nil, false, true)
        user.pbHyperReverse()
      end
    end
    battler.battle.pbHideAbilitySplash(battler)
  }
)

#===============================================================================
# StatusCureAbility handlers
#===============================================================================

BattleHandlers::StatusCureAbility.add(:IMMUNITY,
  proc { |ability,battler|
    next if battler.status != :POISON
    battler.battle.pbShowAbilitySplash(battler)
    battler.pbCureStatus(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
    if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battler.battle.pbDisplay(_INTL("{1}'s {2} cured its poisoning!",battler.pbThis,battler.abilityName))
    end
    battler.battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::StatusCureAbility.add(:INSOMNIA,
  proc { |ability,battler|
    next if battler.status != :SLEEP
    battler.battle.pbShowAbilitySplash(battler)
    battler.pbCureStatus(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
    if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battler.battle.pbDisplay(_INTL("{1}'s {2} woke it up!",battler.pbThis,battler.abilityName))
    end
    battler.battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::StatusCureAbility.copy(:INSOMNIA,:VITALSPIRIT)

BattleHandlers::StatusCureAbility.add(:LIMBER,
  proc { |ability,battler|
    next if battler.status != :PARALYSIS
    battler.battle.pbShowAbilitySplash(battler)
    battler.pbCureStatus(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
    if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battler.battle.pbDisplay(_INTL("{1}'s {2} cured its paralysis!",battler.pbThis,battler.abilityName))
    end
    battler.battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::StatusCureAbility.add(:MAGMAARMOR,
  proc { |ability,battler|
    next if battler.status != :FROZEN
    battler.battle.pbShowAbilitySplash(battler)
    battler.pbCureStatus(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
    if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battler.battle.pbDisplay(_INTL("{1}'s {2} defrosted it!",battler.pbThis,battler.abilityName))
    end
    battler.battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::StatusCureAbility.add(:OBLIVIOUS,
  proc { |ability,battler|
    next if battler.effects[PBEffects::Attract]<0 &&
            (battler.effects[PBEffects::Taunt]==0)
    battler.battle.pbShowAbilitySplash(battler)
    if battler.effects[PBEffects::Attract]>=0
      battler.pbCureAttract
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battler.battle.pbDisplay(_INTL("{1} got over its infatuation.",battler.pbThis))
      else
        battler.battle.pbDisplay(_INTL("{1}'s {2} cured its infatuation status!",
           battler.pbThis,battler.abilityName))
      end
    end
    if battler.effects[PBEffects::Taunt]>0
      battler.effects[PBEffects::Taunt] = 0
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battler.battle.pbDisplay(_INTL("{1}'s Taunt wore off!",battler.pbThis))
      else
        battler.battle.pbDisplay(_INTL("{1}'s {2} made its taunt wear off!",
           battler.pbThis,battler.abilityName))
      end
    end
    battler.battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::StatusCureAbility.add(:OWNTEMPO,
  proc { |ability,battler|
    next if battler.effects[PBEffects::Confusion]==0
    battler.battle.pbShowAbilitySplash(battler)
    battler.pbCureConfusion
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battler.battle.pbDisplay(_INTL("{1} snapped out of its confusion.",battler.pbThis))
    else
      battler.battle.pbDisplay(_INTL("{1}'s {2} snapped it out of its confusion!",
         battler.pbThis,battler.abilityName))
    end
    battler.battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::StatusCureAbility.add(:WATERVEIL,
  proc { |ability,battler|
    next if battler.status != :BURN
    battler.battle.pbShowAbilitySplash(battler)
    battler.pbCureStatus(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
    if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battler.battle.pbDisplay(_INTL("{1}'s {2} healed its burn!",battler.pbThis,battler.abilityName))
    end
    battler.battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::StatusCureAbility.copy(:WATERVEIL,:WATERBUBBLE)

#===============================================================================
# StatLossImmunityAbility handlers
#===============================================================================

BattleHandlers::StatLossImmunityAbility.add(:BIGPECKS,
  proc { |ability,battler,stat,battle,showMessages|
    next false if stat!=:DEFENSE
    if showMessages
      battle.pbShowAbilitySplash(battler)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s {2} cannot be lowered!",battler.pbThis,GameData::Stat.get(stat).name))
      else
        battle.pbDisplay(_INTL("{1}'s {2} prevents {3} loss!",battler.pbThis,
           battler.abilityName,GameData::Stat.get(stat).name))
      end
      battle.pbHideAbilitySplash(battler)
    end
    next true
  }
)

BattleHandlers::StatLossImmunityAbility.copy(:BIGPECKS, :BIGPECKSPLUS)

BattleHandlers::StatLossImmunityAbility.add(:CLEARBODY,
  proc { |ability,battler,stat,battle,showMessages|
    if showMessages
      battle.pbShowAbilitySplash(battler)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s stats cannot be lowered!",battler.pbThis))
      else
        battle.pbDisplay(_INTL("{1}'s {2} prevents stat loss!",battler.pbThis,battler.abilityName))
      end
      battle.pbHideAbilitySplash(battler)
    end
    next true
  }
)

BattleHandlers::StatLossImmunityAbility.copy(:CLEARBODY,:WHITESMOKE,:BATTLEARMORPLUS)

BattleHandlers::StatLossImmunityAbility.add(:FLOWERVEIL,
  proc { |ability,battler,stat,battle,showMessages|
    next false if !battler.pbHasType?(:GRASS)
    if showMessages
      battle.pbShowAbilitySplash(battler)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s stats cannot be lowered!",battler.pbThis))
      else
        battle.pbDisplay(_INTL("{1}'s {2} prevents stat loss!",battler.pbThis,battler.abilityName))
      end
      battle.pbHideAbilitySplash(battler)
    end
    next true
  }
)

BattleHandlers::StatLossImmunityAbility.add(:HYPERCUTTER,
  proc { |ability,battler,stat,battle,showMessages|
    next false if stat!=:ATTACK
    if showMessages
      battle.pbShowAbilitySplash(battler)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s {2} cannot be lowered!",battler.pbThis,GameData::Stat.get(stat).name))
      else
        battle.pbDisplay(_INTL("{1}'s {2} prevents {3} loss!",battler.pbThis,
           battler.abilityName,GameData::Stat.get(stat).name))
      end
      battle.pbHideAbilitySplash(battler)
    end
    next true
  }
)

BattleHandlers::StatLossImmunityAbility.copy(:HYPERCUTTER, :HYPERCUTTERPLUS)

BattleHandlers::StatLossImmunityAbility.add(:KEENEYE,
  proc { |ability,battler,stat,battle,showMessages|
    next false if stat!=:ACCURACY
    if showMessages
      battle.pbShowAbilitySplash(battler)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s {2} cannot be lowered!",battler.pbThis,GameData::Stat.get(stat).name))
      else
        battle.pbDisplay(_INTL("{1}'s {2} prevents {3} loss!",battler.pbThis,
           battler.abilityName,GameData::Stat.get(stat).name))
      end
      battle.pbHideAbilitySplash(battler)
    end
    next true
  }
)

BattleHandlers::StatLossImmunityAbility.copy(:KEENEYE, :ILLUMINATE, :MINDSEYE, :CHARGEDEXPLOSIVE)

#===============================================================================
# StatLossImmunityAbilityNonIgnorable handlers
#===============================================================================

BattleHandlers::StatLossImmunityAbilityNonIgnorable.add(:FULLMETALBODY,
  proc { |ability,battler,stat,battle,showMessages|
    if showMessages
      battle.pbShowAbilitySplash(battler)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s stats cannot be lowered!",battler.pbThis))
      else
        battle.pbDisplay(_INTL("{1}'s {2} prevents stat loss!",battler.pbThis,battler.abilityName))
      end
      battle.pbHideAbilitySplash(battler)
    end
    next true
  }
)

BattleHandlers::StatLossImmunityAbilityNonIgnorable.copy(:FULLMETALBODY, :FULLMETALBODYPLUS)

#===============================================================================
# StatLossImmunityAllyAbility handlers
#===============================================================================

BattleHandlers::StatLossImmunityAllyAbility.add(:FLOWERVEIL,
  proc { |ability,bearer,battler,stat,battle,showMessages|
    next false if !battler.pbHasType?(:GRASS)
    if showMessages
      battle.pbShowAbilitySplash(bearer)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s stats cannot be lowered!",battler.pbThis))
      else
        battle.pbDisplay(_INTL("{1}'s {2} prevents {3}'s stat loss!",
           bearer.pbThis,bearer.abilityName,battler.pbThis(true)))
      end
      battle.pbHideAbilitySplash(bearer)
    end
    next true
  }
)

#===============================================================================
# AbilityOnStatGain handlers
#===============================================================================

# There aren't any!

#===============================================================================
# AbilityOnStatLoss handlers
#===============================================================================

BattleHandlers::AbilityOnStatLoss.add(:COMPETITIVE,
  proc { |ability,battler,stat,user|
    next if user && !user.opposes?(battler)
    battler.pbRaiseStatStageByAbility(:SPECIAL_ATTACK,2,battler,true,GameData::Ability.get(ability).name)
  }
)

BattleHandlers::AbilityOnStatLoss.copy(:COMPETITIVE, :COMPETITIVEPLUS)

BattleHandlers::AbilityOnStatLoss.add(:DEFIANT,
  proc { |ability,battler,stat,user|
    next if user && !user.opposes?(battler)
    battler.pbRaiseStatStageByAbility(:ATTACK,2,battler,true,GameData::Ability.get(ability).name)
  }
)

BattleHandlers::AbilityOnStatLoss.copy(:DEFIANT, :DEFIANTPLUS)

#===============================================================================
# PriorityChangeAbility handlers
#===============================================================================

BattleHandlers::PriorityChangeAbility.add(:GALEWINGS,
  proc { |ability,battler,move,pri|
    next pri+1 if battler.hp==battler.adjustedTotalhp && move.type == :FLYING
  }
)

BattleHandlers::PriorityChangeAbility.copy(:GALEWINGS, :EARLYBIRDGLITCH)

BattleHandlers::PriorityChangeAbility.add(:GALEWINGSPLUS,
  proc { |ability,battler,move,pri|
    next pri+1 if move.type == :FLYING
  }
)

BattleHandlers::PriorityChangeAbility.add(:STORMWINDS,
  proc { |ability,battler,move,pri|
    next pri+1 if [:Rain, :HeavyRain].include?(battler.battle.pbWeather) && move.type == :FLYING
  }
)

BattleHandlers::PriorityChangeAbility.add(:PRANKSTER,
  proc { |ability,battler,move,pri|
    if move.statusMove?
      battler.effects[PBEffects::Prankster] = true
      next pri+1
    end
  }
)

BattleHandlers::PriorityChangeAbility.copy(:PRANKSTER, :PRANKINGMIRROR)

BattleHandlers::PriorityChangeAbility.add(:PRANKSTER,
  proc { |ability,battler,move,pri|
    if move.statusMove?
      next pri+1
    end
  }
)

BattleHandlers::PriorityChangeAbility.add(:TRIAGE,
  proc { |ability,battler,move,pri|
    next pri+3 if move.healingMove?
  }
)

#===============================================================================
# PriorityBracketChangeAbility handlers
#===============================================================================

BattleHandlers::PriorityBracketChangeAbility.add(:STALL,
  proc { |ability,battler,subPri,battle|
    next -1 if subPri==0
  }
)

BattleHandlers::PriorityBracketChangeAbility.add(:QUICKDRAW,
  proc { |item,battler,subPri,battle|
    next 1 if subPri<1 && battle.pbRandom(100, battler)<30
  }
)

#===============================================================================
# PriorityBracketUseAbility handlers
#===============================================================================

# There aren't any!

#===============================================================================
# AbilityOnFlinch handlers
#===============================================================================

BattleHandlers::AbilityOnFlinch.add(:STEADFAST,
  proc { |ability,battler,battle|
    battler.pbRaiseStatStageByAbility(:SPEED,1,battler,true,GameData::Ability.get(ability).name)
  }
)

BattleHandlers::AbilityOnFlinch.copy(:STEADFAST, :PSYCHOBREAK,:PSYCHOTICBREAKER)

#===============================================================================
# MoveBlockingAbility handlers
#===============================================================================

BattleHandlers::MoveBlockingAbility.add(:DAZZLING,
  proc { |ability,bearer,user,targets,move,battle|
    next false if !battle.choices[user.index][4]
    next false if battle.choices[user.index][4]<=0
    next false if !bearer.opposes?(user)
    ret = false
    targets.each do |b|
      next if !b.opposes?(user)
      ret = true
    end
    next ret
  }
)

BattleHandlers::MoveBlockingAbility.copy(:DAZZLING, :QUEENLYMAJESTY, :ARMORTAIL, :ARMORTAILPLUS, :TYRANNY)

#===============================================================================
# MoveImmunityTargetAbility handlers
#===============================================================================

BattleHandlers::MoveImmunityTargetAbility.add(:BULLETPROOF,
  proc { |ability,target,user,move,type,battle|
    next false if !move.bombMove?
    battle.pbShowAbilitySplash(target)
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("It doesn't affect {1}...",target.pbThis(true)))
    else
      battle.pbDisplay(_INTL("{1}'s {2} made {3} ineffective!",
         target.pbThis,target.abilityName,move.name))
    end
    battle.pbHideAbilitySplash(target)
    next true
  }
)

BattleHandlers::MoveImmunityTargetAbility.copy(:BULLETPROOF, :BULLETPROOFPLUS,:ENDER, :HEAVYMETAL)

BattleHandlers::MoveImmunityTargetAbility.add(:EARTHEATER,
  proc { |ability,target,user,move,type,battle|
    next pbBattleMoveImmunityHealAbility(user,target,move,type,:GROUND,battle)
  }
)

BattleHandlers::MoveImmunityTargetAbility.copy(:EARTHEATER, :EARTHEATERPLUS)

BattleHandlers::MoveImmunityTargetAbility.add(:FLASHFIRE,
  proc { |ability,target,user,move,type,battle|
    next false if user.index==target.index
    next false if type != :FIRE
    battle.pbShowAbilitySplash(target)
    if !target.effects[PBEffects::FlashFire]
      target.effects[PBEffects::FlashFire] = true
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("The power of {1}'s Fire-type moves rose!",target.pbThis(true)))
      else
        battle.pbDisplay(_INTL("The power of {1}'s Fire-type moves rose because of its {2}!",
           target.pbThis(true),target.abilityName))
      end
    else
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("It doesn't affect {1}...",target.pbThis(true)))
      else
        battle.pbDisplay(_INTL("{1}'s {2} made {3} ineffective!",
           target.pbThis,target.abilityName,move.name))
      end
    end
    battle.pbHideAbilitySplash(target)
    next true
  }
)

BattleHandlers::MoveImmunityTargetAbility.copy(:FLASHFIRE, :FLASHFIREPLUS, :WILDFIRE)

BattleHandlers::MoveImmunityTargetAbility.add(:WIRED,
  proc { |ability,target,user,move,type,battle|
    next false if user.index==target.index
    next false if type != :FIRE
    battle.pbShowAbilitySplash(target)
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("It doesn't affect {1}...",target.pbThis(true)))
    else
      battle.pbDisplay(_INTL("{1}'s {2} made {3} ineffective!",
         target.pbThis,target.abilityName,move.name))
    end
    battle.pbHideAbilitySplash(target)
    next true
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:LIGHTNINGROD,
  proc { |ability,target,user,move,type,battle|
    next pbBattleMoveImmunityStatAbility(user,target,move,type,:ELECTRIC,:SPECIAL_ATTACK,1,battle)
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:HEATSINK,
  proc { |ability,target,user,move,type,battle|
    next pbBattleMoveImmunityStatAbility(user,target,move,type,:FIRE,:SPECIAL_ATTACK,1,battle)
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:POLAR,
  proc { |ability,target,user,move,type,battle|
    next pbBattleMoveImmunityStatAbility(user,target,move,type,:ICE,:SPECIAL_ATTACK,1,battle)
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:MOTORDRIVE,
  proc { |ability,target,user,move,type,battle|
    next pbBattleMoveImmunityStatAbility(user,target,move,type,:ELECTRIC,:SPEED,1,battle)
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:WELLBAKEDBODY,
  proc { |ability,target,user,move,type,battle|
    next pbBattleMoveImmunityStatAbility(user,target,move,type,:FIRE,:DEFENSE,2,battle)
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:VOCALOID,
  proc { |ability,target,user,move,type,battle|
    next true if pbBattleMoveImmunityStatAbility(user,target,move,type,:ELECTRIC,:SPEED,1,battle)
    next false if !move.soundMove?
    battle.pbShowAbilitySplash(target)
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("It doesn't affect {1}...",target.pbThis(true)))
    else
      battle.pbDisplay(_INTL("{1}'s {2} blocks {3}!",target.pbThis,target.abilityName,move.name))
    end
    battle.pbHideAbilitySplash(target)
    next true
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:SAPSIPPER,
  proc { |ability,target,user,move,type,battle|
    next pbBattleMoveImmunityStatAbility(user,target,move,type,:GRASS,:ATTACK,1,battle)
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:SOUNDPROOF,
  proc { |ability,target,user,move,type,battle|
    next false if !move.soundMove?
    battle.pbShowAbilitySplash(target)
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("It doesn't affect {1}...",target.pbThis(true)))
    else
      battle.pbDisplay(_INTL("{1}'s {2} blocks {3}!",target.pbThis,target.abilityName,move.name))
    end
    battle.pbHideAbilitySplash(target)
    next true

  }
)

BattleHandlers::MoveImmunityTargetAbility.copy(:SOUNDPROOF, :LIGHTMETAL)

BattleHandlers::MoveImmunityTargetAbility.add(:STORMDRAIN,
  proc { |ability,target,user,move,type,battle|
    next pbBattleMoveImmunityStatAbility(user,target,move,type,:WATER,:SPECIAL_ATTACK,1,battle)
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:BECKON,
  proc { |ability,target,user,move,type,battle|
    next pbBattleMoveImmunityStatAbility(user,target,move,type,:DARK,:ATTACK,1,battle)
    next pbBattleMoveImmunityStatAbility(user,target,move,type,:GHOST,:ATTACK,1,battle)
    next pbBattleMoveImmunityStatAbility(user,target,move,type,:QMARKS,:ATTACK,1,battle)
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:TELEPATHY,
  proc { |ability,target,user,move,type,battle|
    next false if move.statusMove?
    next false if user.index==target.index || target.opposes?(user)
    battle.pbShowAbilitySplash(target)
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("{1} avoids attacks by its ally Pokémon!",target.pbThis(true)))
    else
      battle.pbDisplay(_INTL("{1} avoids attacks by its ally Pokémon with {2}!",
         target.pbThis,target.abilityName))
    end
    battle.pbHideAbilitySplash(target)
    next true
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:VOLTABSORB,
  proc { |ability,target,user,move,type,battle|
    next pbBattleMoveImmunityHealAbility(user,target,move,type,:ELECTRIC,battle)
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:CHARGEDEXPLOSIVE,
  proc { |ability,target,user,move,type,battle|
    motordrive = pbBattleMoveImmunityStatAbility(user,target,move,type,:ELECTRIC,:SPEED,1,battle)
    voltabsorb = pbBattleMoveImmunityHealAbility(user,target,move,type,:ELECTRIC,battle)
    next motordrive || voltabsorb 
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:WATERABSORB,
  proc { |ability,target,user,move,type,battle|
    next pbBattleMoveImmunityHealAbility(user,target,move,type,:WATER,battle)
  }
)

BattleHandlers::MoveImmunityTargetAbility.copy(:WATERABSORB,:DRYSKIN)

BattleHandlers::MoveImmunityTargetAbility.add(:DRYSKINPLUS,
  proc { |ability,target,user,move,type,battle|
    if pbBattleMoveImmunityHealAbility(user,target,move,type,:WATER,battle)
      next pbBattleMoveImmunityStatAbility(user,target,move,type,:WATER,:SPECIAL_ATTACK,1,battle)
    end
    next false
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:WONDERGUARD,
  proc { |ability,target,user,move,type,battle|
    next false if ["Fire Fang", "Subzero Ice Fang"].include?(move.name)
    next false if move.type == :QMARKS
    next false if move.statusMove?
    next false if !type || Effectiveness.super_effective?(target.damageState.typeMod)
    battle.pbShowAbilitySplash(target)
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("It doesn't affect {1}...",target.pbThis(true)))
    else
      battle.pbDisplay(_INTL("{1} avoided damage with Wonder Guard!",target.pbThis))
    end
    battle.pbHideAbilitySplash(target)
    next true
  }
)

BattleHandlers::MoveImmunityTargetAbility.copy(:WONDERGUARD)

BattleHandlers::MoveImmunityTargetAbility.add(:THICKFATPLUS,
  proc { |ability,target,user,move,type,battle|
    next false if ![:FIRE, :ICE].include?(move.type)
    battle.pbShowAbilitySplash(target)
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("It doesn't affect {1}...",target.pbThis(true)))
    else
      battle.pbDisplay(_INTL("{1}'s {2} made {3} ineffective!",
         target.pbThis,target.abilityName,move.name))
    end
    battle.pbHideAbilitySplash(target)
    next true
  }
)

BattleHandlers::MoveImmunityTargetAbility.add(:COMMANDERPLUS,
  proc { |ability,target,user,move,type,battle|
    next false if !target.isCommander?
    battle.pbDisplay(_INTL("{1} avoided the attack!", target.pbThis))
    next true
  }
)


#===============================================================================
# MoveBaseTypeModifierAbility handlers
#===============================================================================

BattleHandlers::MoveBaseTypeModifierAbility.add(:AERILATE,
  proc { |ability,user,move,type|
    next if type != :NORMAL || !GameData::Type.exists?(:FLYING)
    move.powerBoost = true
    next :FLYING
  }
)

BattleHandlers::MoveBaseTypeModifierAbility.copy(:AERILATE,:AERILATEPLUS)

BattleHandlers::MoveBaseTypeModifierAbility.add(:GALVANIZE,
  proc { |ability,user,move,type|
    next if type != :NORMAL || !GameData::Type.exists?(:ELECTRIC)
    move.powerBoost = true
    next :ELECTRIC
  }
)

BattleHandlers::MoveBaseTypeModifierAbility.copy(:GALVANIZE,:CHARGEDEXPLOSIVE)

BattleHandlers::MoveBaseTypeModifierAbility.add(:GUNVANIZE,
  proc { |ability,user,move,type|
    next if type != :NORMAL || !GameData::Type.exists?(:GUN)
    move.powerBoost = true
    next :GUN
  }
)

BattleHandlers::MoveBaseTypeModifierAbility.add(:IMMOLATE,
  proc { |ability,user,move,type|
    next if type != :NORMAL || !GameData::Type.exists?(:FIRE)
    move.powerBoost = true
    next :FIRE
  }
)

BattleHandlers::MoveBaseTypeModifierAbility.add(:LIQUIDVOICE,
  proc { |ability,user,move,type|
    next :WATER if GameData::Type.exists?(:WATER) && move.soundMove?
  }
)

BattleHandlers::MoveBaseTypeModifierAbility.add(:NORMALIZE,
  proc { |ability,user,move,type|
    next if !GameData::Type.exists?(:NORMAL)
    move.powerBoost = true
    next :NORMAL
  }
)

BattleHandlers::MoveBaseTypeModifierAbility.add(:PIXILATE,
  proc { |ability,user,move,type|
    next if type != :NORMAL || !GameData::Type.exists?(:FAIRY)
    move.powerBoost = true
    next :FAIRY
  }
)

BattleHandlers::MoveBaseTypeModifierAbility.copy(:PIXILATE,:ADAPTINGPIXELS,:PIXELATEDSANDS,:PIXELTAG,:PIXELBOUNCE,:PIXAERILATE)

BattleHandlers::MoveBaseTypeModifierAbility.add(:REFRIGERATE,
  proc { |ability,user,move,type|
    next if type != :NORMAL || !GameData::Type.exists?(:ICE)
    move.powerBoost = true
    next :ICE
  }
)

BattleHandlers::MoveBaseTypeModifierAbility.add(:VOCALIZE,
  proc { |ability,user,move,type|
    next if type != :NORMAL || !GameData::Type.exists?(:SOUND)
    move.powerBoost = true
    next :SOUND
  }
)

BattleHandlers::MoveBaseTypeModifierAbility.copy(:VOCALIZE,:VOCALOID, :SCULK)

BattleHandlers::MoveBaseTypeModifierAbility.add(:DRAGONIZE,
  proc { |ability,user,move,type|
    next if type != :NORMAL || !GameData::Type.exists?(:DRAGON)
    move.powerBoost = true
    next :DRAGON
  }
)

BattleHandlers::MoveBaseTypeModifierAbility.add(:OBFUSCATE,
  proc { |ability,user,move,type|
    next if type != :NORMAL || !GameData::Type.exists?(:QMARKS)
    move.powerBoost = true
    next :QMARKS
  }
)

BattleHandlers::MoveBaseTypeModifierAbility.add(:MANOWAR,
  proc { |ability,user,move,type|
    next if type != :NORMAL || !GameData::Type.exists?(:POISON)
    move.powerBoost = true
    next :POISON
  }
)

#===============================================================================
# AccuracyCalcUserAbility handlers
#===============================================================================

BattleHandlers::AccuracyCalcUserAbility.add(:COMPOUNDEYES,
  proc { |ability,user,mods,target,move,type|
    mods[:accuracy_multiplier] *= 1.3
  }
)

BattleHandlers::AccuracyCalcUserAbility.add(:CHARGEDEXPLOSIVE,
  proc { |ability,user,mods,target,move,type|
    mods[:evasion_stage] = 0 if mods[:evasion_stage] > 0
    mods[:accuracy_multiplier] *= 1.3
  }
)


BattleHandlers::AccuracyCalcUserAbility.add(:COMPOUNDEYESPLUS,
  proc { |ability,user,mods,target,move,type|
    mods[:base_accuracy] = 0 if move.function != "070"
  }
)


BattleHandlers::AccuracyCalcUserAbility.add(:HUSTLE,
  proc { |ability,user,mods,target,move,type|
    mods[:accuracy_multiplier] *= 0.8 if move.physicalMove?
  }
)

BattleHandlers::AccuracyCalcUserAbility.add(:KEENEYE,
  proc { |ability,user,mods,target,move,type|
    mods[:evasion_stage] = 0 if mods[:evasion_stage] > 0
  }
)

BattleHandlers::AccuracyCalcUserAbility.copy(:KEENEYE, :ILLUMINATE)

BattleHandlers::AccuracyCalcUserAbility.add(:NOGUARD,
  proc { |ability,user,mods,target,move,type|
    mods[:base_accuracy] = 0
  }
)

BattleHandlers::AccuracyCalcUserAbility.copy(:NOGUARD, :NOMERCY)

BattleHandlers::AccuracyCalcUserAbility.add(:UNAWARE,
  proc { |ability,user,mods,target,move,type|
    mods[:evasion_stage] = 0 if move.damagingMove?
  }
)

BattleHandlers::AccuracyCalcUserAbility.add(:VICTORYSTAR,
  proc { |ability,user,mods,target,move,type|
    mods[:accuracy_multiplier] *= 1.1
  }
)

#===============================================================================
# AccuracyCalcUserAllyAbility handlers
#===============================================================================

BattleHandlers::AccuracyCalcUserAllyAbility.add(:VICTORYSTAR,
  proc { |ability,user,mods,target,move,type|
    mods[:accuracy_multiplier] *= 1.1
  }
)

#===============================================================================
# AccuracyCalcTargetAbility handlers
#===============================================================================

BattleHandlers::AccuracyCalcTargetAbility.add(:LIGHTNINGROD,
  proc { |ability,target,mods,user,move,type|
    mods[:base_accuracy] = 0 if type == :ELECTRIC
  }
)

BattleHandlers::AccuracyCalcTargetAbility.add(:HEATSINK,
  proc { |ability,target,mods,user,move,type|
    mods[:base_accuracy] = 0 if type == :FIRE
  }
)

BattleHandlers::AccuracyCalcTargetAbility.add(:POLAR,
  proc { |ability,target,mods,user,move,type|
    mods[:base_accuracy] = 0 if type == :ICE
  }
)

BattleHandlers::AccuracyCalcTargetAbility.add(:NOGUARD,
  proc { |ability,target,mods,user,move,type|
    mods[:base_accuracy] = 0
  }
)

BattleHandlers::AccuracyCalcTargetAbility.copy(:NOGUARD, :NOMERCY)

BattleHandlers::AccuracyCalcTargetAbility.add(:SANDVEIL,
  proc { |ability,target,mods,user,move,type|
    mods[:evasion_multiplier] *= 1.25 if [:Sandstorm, :IntenseSand].include?(target.battle.pbWeather)
  }
)

BattleHandlers::AccuracyCalcTargetAbility.add(:SANDVEIL,
  proc { |ability,target,mods,user,move,type|
    mods[:evasion_multiplier] *= 1.25 if [:ShadowSky].include?(battler.battle.pbWeather)
    mods[:evasion_multiplier] *= 1.25 if battler.battle.field.terrain == :Shadow
  }
)

BattleHandlers::AccuracyCalcTargetAbility.add(:STORMDRAIN,
  proc { |ability,target,mods,user,move,type|
    mods[:base_accuracy] = 0 if type == :WATER
  }
)

BattleHandlers::AccuracyCalcTargetAbility.copy(:STORMDRAIN,:DRYSKINPLUS)

BattleHandlers::AccuracyCalcTargetAbility.add(:STORMDRAIN,
  proc { |ability,target,mods,user,move,type|
    mods[:base_accuracy] = 0 if [:GHOST, :DARK, :QMARKS].include?(type)
  }
)


BattleHandlers::AccuracyCalcTargetAbility.add(:TANGLEDFEET,
  proc { |ability,target,mods,user,move,type|
    mods[:accuracy_multiplier] /= 2 if target.effects[PBEffects::Confusion] > 0
  }
)

BattleHandlers::AccuracyCalcTargetAbility.add(:UNAWARE,
  proc { |ability,target,mods,user,move,type|
    mods[:accuracy_stage] = 0 if move.damagingMove?
  }
)

BattleHandlers::AccuracyCalcTargetAbility.add(:WONDERSKIN,
  proc { |ability,target,mods,user,move,type|
    if move.statusMove? && user.opposes?(target)
      mods[:base_accuracy] = 50 if mods[:base_accuracy] > 50
    end
  }
)

#===============================================================================
# DamageCalcUserAbility handlers
#===============================================================================

BattleHandlers::DamageCalcUserAbility.add(:AERILATE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if move.powerBoost
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:AERILATE,:AERILATEPLUS,:PIXILATE,:REFRIGERATE,:GALVANIZE, :GUNVANIZE,:ADAPTINGPIXELS,:PIXELTAG,:PIXELBOUNCE,:VOCALIZE, :SCULK, :IMMOLATE, :DRAGONIZE)

BattleHandlers::DamageCalcUserAbility.add(:PIXAERILATE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.4 if move.powerBoost
  }
)

BattleHandlers::DamageCalcUserAbility.add(:OBFUSCATE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.5 if move.powerBoost
  }
)

BattleHandlers::DamageCalcUserAbility.add(:MANOWAR,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if move.powerBoost
    mults[:base_damage_multiplier] *= 1.2 if target.pbHasAnyStatus?
  }
)

BattleHandlers::DamageCalcUserAbility.add(:ANALYTIC,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if (target.battle.choices[target.index][0]!=:UseMove &&
       target.battle.choices[target.index][0]!=:Shift) ||
       target.movedThisRound?
      mults[:base_damage_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:ANALYTICPLUS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if (target.battle.choices[target.index][0]!=:UseMove &&
       target.battle.choices[target.index][0]!=:Shift) ||
       target.movedThisRound?
      mults[:base_damage_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:BLAZE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.hp <= user.adjustedTotalhp / 3 && type == :FIRE
      mults[:attack_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:BLAZEPLUS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.hp <= user.adjustedTotalhp / 3 && type == :FIRE
      mults[:attack_multiplier] *= 1.5
    end
    mults[:attack_multiplier] *= 1.3 if type == :FIRE
  }
)

BattleHandlers::DamageCalcUserAbility.add(:TRANSISTOR,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if type == :ELECTRIC
      mults[:attack_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:TOTALFREEZE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if [:GLACIATE, :GLACIATEPLUS].include?(move.id)
      mults[:attack_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:DRAGONSMAW,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if type == :DRAGON
      mults[:attack_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:DRAGONSMAW, :DRAGONSMAWPLUS)

BattleHandlers::DamageCalcUserAbility.add(:EARTHEATERPLUS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if type == :GROUND
      mults[:attack_multiplier] *= 1.2
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:ADAPTINGSANDS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if type == :DRAGON || type == :FIGHTING || type == :STEEL || type == :GROUND
      mults[:attack_multiplier] *= 4/3.0
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:DEFEATIST,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] /= 2 if user.hp <= user.adjustedTotalhp / 2
  }
)

BattleHandlers::DamageCalcUserAbility.add(:FLAREBOOST,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.burned? && move.specialMove?
      mults[:base_damage_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:FLAREBOOST, :FLAREBOOST, :WILDFIRE)

BattleHandlers::DamageCalcUserAbility.add(:FLASHFIRE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.effects[PBEffects::FlashFire] && type == :FIRE
      mults[:attack_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:FLASHFIRE, :FLASHFIREPLUS, :WILDFIRE)

BattleHandlers::DamageCalcUserAbility.add(:FLOWERGIFT,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if move.physicalMove? && [:Sun, :HarshSun].include?(user.battle.pbWeather)
      mults[:attack_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserItem.add(:GORILLATACTICS,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.5 if move.physicalMove?
  }
)

BattleHandlers::DamageCalcUserAbility.add(:GUTS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.pbHasAnyStatus? && move.physicalMove?
      mults[:attack_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:GUTS, :GUTSPLUS)

BattleHandlers::DamageCalcUserAbility.add(:RAVENOUS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.pbHasAnyStatus?
      mults[:attack_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:HUGEPOWER,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 2 if move.physicalMove?
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:HUGEPOWER,:PUREPOWER, :POWEREDSANDS, :POWERBOUNCE)

BattleHandlers::DamageCalcUserAbility.add(:POWERFULSANDS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 2 if move.physicalMove?
    if [:Sandstorm, :IntenseSand].include?(user.battle.pbWeather) &&
       [:ROCK, :GROUND, :STEEL].include?(type)
      mults[:base_damage_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:THEROARING,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 2
  }
)

BattleHandlers::DamageCalcUserAbility.add(:HUSTLE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 1.5 if move.physicalMove?
  }
)

BattleHandlers::DamageCalcUserAbility.add(:IRONFIST,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if move.punchingMove?
  }
)

BattleHandlers::DamageCalcUserAbility.add(:SHADOWBOXER,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.5 if move.punchingMove?
  }
)

BattleHandlers::DamageCalcUserAbility.add(:MEGALAUNCHER,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.5 if move.pulseMove?
  }
)

BattleHandlers::DamageCalcUserAbility.add(:SHADOWLAUNCHER,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if move.pulseMove?
    if user.hp <= user.adjustedTotalhp / 3 && move.shadowMove?(user)
      mults[:base_damage_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:MINUS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    next if !move.specialMove?
    user.eachAlly do |b|
      next if !b.hasActiveAbility?([:MINUS, :PLUS,:VOCALOID])
      mults[:attack_multiplier] *= 1.5
      break
    end
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:MINUS,:PLUS)

BattleHandlers::DamageCalcUserAbility.add(:VOCALOID,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if move.soundMove?
    mults[:base_damage_multiplier] *= 1.2 if move.powerBoost
    next if !move.specialMove?
    user.eachAlly do |b|
      next if !b.hasActiveAbility?([:MINUS, :PLUS,:VOCALOID])
      mults[:attack_multiplier] *= 1.5
      break
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:NEUROFORCE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if Effectiveness.super_effective?(target.damageState.typeMod)
      mults[:final_damage_multiplier] *= 1.25
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:OVERGROW,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.hp <= user.adjustedTotalhp / 3 && type == :GRASS
      mults[:attack_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:PROTOSYNTHESIS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if (user.effects[PBEffects::Protosynthesis] % 10 == 1 && move.physicalMove?) || (user.effects[PBEffects::Protosynthesis] % 10 == 3 && move.specialMove?)
      mults[:attack_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:QUARKDRIVE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if (user.effects[PBEffects::QuarkDrive] % 10 == 1 && move.physicalMove?) || (user.effects[PBEffects::QuarkDrive] % 10 == 3 && move.specialMove?)
      mults[:attack_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:BEASTBOOSTPLUS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    userStats = user.plainStats
    lowestStatValue = 9999
    loweststat = nil
    userStats.each_value { |value| lowestStatValue = value if lowestStatValue > value }
    GameData::Stat.each_main_battle do |s|
      next if userStats[s.id] > lowestStatValue
      loweststat = s.id
      break
    end
    mults[:attack_multiplier] *= 1.2 if (loweststat == :ATTACK && move.physicalMove?) || (loweststat == :SPECIAL_ATTACK && move.specialMove?)
  }
)


BattleHandlers::DamageCalcUserAbility.add(:RECKLESS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if move.recoilMove?
  }
)

BattleHandlers::DamageCalcUserAbility.add(:PUNKROCK,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if move.soundMove?
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:PUNKROCK, :DISCORD)

BattleHandlers::DamageCalcUserAbility.add(:RIVALRY,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.gender!=2 && target.gender!=2
      if user.gender==target.gender
        mults[:base_damage_multiplier] *= 1.25
      else
        mults[:base_damage_multiplier] *= 0.75
      end
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:SANDFORCE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if [:Sandstorm, :IntenseSand].include?(user.battle.pbWeather) &&
       [:ROCK, :GROUND, :STEEL].include?(type)
      mults[:base_damage_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:SHADOWSTEEL,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if [:Sandstorm, :IntenseSand].include?(user.battle.pbWeather)
      mults[:base_damage_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:PIXELATEDSANDS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if move.powerBoost
    if [:Sandstorm, :IntenseSand].include?(user.battle.pbWeather) &&
       [:ROCK, :GROUND, :STEEL, :FAIRY].include?(type)
      mults[:base_damage_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:SHARPNESS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.5 if move.slicingMove?
  }
)
BattleHandlers::DamageCalcUserAbility.add(:HYPERCUTTERPLUS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 2 if move.slicingMove?
  }
)

BattleHandlers::DamageCalcUserAbility.add(:TEMPEST,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.5 if move.windMove?
  }
)

BattleHandlers::DamageCalcUserAbility.add(:SHEERFORCE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    next if target.isDynamaxed?
    mults[:base_damage_multiplier] *= 1.3 if move.addlEffect > 0 || move.id == :JARONA
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:SHEERFORCE, :SHEERFORCEPLUS)

BattleHandlers::DamageCalcUserAbility.add(:SLOWSTART,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] /= 2 if user.effects[PBEffects::SlowStart] > 0 && move.physicalMove?
  }
)

BattleHandlers::DamageCalcUserAbility.add(:SOLARPOWER,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if move.specialMove? && [:Sun, :HarshSun].include?(user.battle.pbWeather)
      mults[:attack_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:DARKPOWER,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if move.shadowMove?(user) && [:Sun, :HarshSun, :ShadowSky].include?(user.battle.pbWeather)
      mults[:attack_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:MEGASOUL,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 1.5 if move.shadowMove?(user)
  }
)


BattleHandlers::DamageCalcUserAbility.add(:ORICHALCUMPULSE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if move.physicalMove? && [:Sun, :HarshSun].include?(user.battle.pbWeather)
      mults[:attack_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:ORICHALCUMPULSE, :TIMEFLOWSOVERHISUI)

BattleHandlers::DamageCalcUserAbility.add(:HADRONENGINE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if move.specialMove? && [:Electric].include?(user.battle.terrain)
      mults[:attack_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:BREAKER,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if move.physicalMove? && [:Shadow].include?(user.battle.terrain)
      mults[:attack_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:SHADOWSTREAM,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if [:Shadow].include?(user.battle.terrain)
      mults[:attack_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:SNIPER,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if target.damageState.critical
      mults[:final_damage_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:SNIPER, :SUPERSNIPER, :GUTSPLUS)

BattleHandlers::DamageCalcUserAbility.add(:STAKEOUT,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 2 if target.battle.choices[target.index][0] == :SwitchOut
  }
)

BattleHandlers::DamageCalcUserAbility.add(:FEAR,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 2 if target.battle.choices[target.index][0] == :SwitchOut
    mults[:attack_multiplier] *= 1 + (0.1 * user.effects[PBEffects::SupremeOverlord])
  }
)

BattleHandlers::DamageCalcUserAbility.add(:STEELWORKER,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 1.5 if type == :STEEL
  }
)

BattleHandlers::DamageCalcUserAbility.add(:MYTHRIL,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 1.3 if type == :STEEL
  }
)

BattleHandlers::DamageCalcUserAbility.add(:STRONGJAW,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.5 if move.bitingMove?
  }
)

BattleHandlers::DamageCalcUserAbility.add(:SUPREMEOVERLORD,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 1 + (0.1 * user.effects[PBEffects::SupremeOverlord])
  }
)

BattleHandlers::DamageCalcUserAbility.add(:SWARM,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.hp <= user.adjustedTotalhp / 3 && type == :BUG
      mults[:attack_multiplier] *= 1.5
    end
  }
)
BattleHandlers::DamageCalcUserAbility.copy(:SWARM, :SHADOWSWARM)

BattleHandlers::DamageCalcUserAbility.add(:TECHNICIAN,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.index != target.index && move && move.id != :STRUGGLE &&
       baseDmg * mults[:base_damage_multiplier] <= 60
      mults[:base_damage_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:TECHNICIAN, :ADAPTIVETECHNICIAN)

BattleHandlers::DamageCalcUserAbility.add(:TINTEDLENS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] *= 2 if Effectiveness.resistant?(target.damageState.typeMod)
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:TINTEDLENS, :TYRANNY)

BattleHandlers::DamageCalcUserAbility.add(:TORRENT,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.hp <= user.adjustedTotalhp / 3 && type == :WATER
      mults[:attack_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:TOUGHCLAWS,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 4 / 3.0 if move.contactMove?
  }
)

BattleHandlers::DamageCalcUserAbility.add(:EXPLOSIVE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 4 / 3.0 if move.explosionMove?
  }
)

BattleHandlers::DamageCalcUserAbility.copy(:EXPLOSIVE,:CHARGEDEXPLOSIVE)

BattleHandlers::DamageCalcUserAbility.add(:TOXICBOOST,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.poisoned? && move.physicalMove?
      mults[:base_damage_multiplier] *= 2
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:WATERBUBBLE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 2 if type == :WATER
  }
)

BattleHandlers::DamageCalcUserAbility.add(:DEVOTIONTOTHECREATOR,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 2 if type == :GHOST
  }
)

BattleHandlers::DamageCalcUserAbility.add(:MARTINETE,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 1.2 if !user.item
  }
)

BattleHandlers::DamageCalcUserAbility.add(:ELECTRUMBELT,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] /= 1.2
  }
)

BattleHandlers::DamageCalcUserAbility.add(:NOMERCY,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 1.2
  }
)

BattleHandlers::DamageCalcUserAbility.add(:THEMOON,
  proc { |ability,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 2 if target.pbHasType?(:NORMAL) || target.pokemon.baseStats.values.sum <= 500
  }
)

BattleHandlers::DamageCalcUserAbility.add(:REVENANT,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.pokemon.baseStats[:HP] <= 50
      mults[:attack_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:REVENANT,
  proc { |ability,user,target,move,mults,baseDmg,type|
    power = 1
    battle.pbOpposingParty(battler).each do |mon|
      power += 0.15 if !mon.fainted?
    end
    mults[:attack_multiplier] *= power
  }
)


BattleHandlers::AbilityOnSwitchIn.add(:TOOFASTTOOSOON,
  proc { |ability,battler,battle|
  }
)
#===============================================================================
# DamageCalcUserAllyAbility handlers
#===============================================================================

BattleHandlers::DamageCalcUserAllyAbility.add(:BATTERY,
  proc { |ability,bearer,user,target,move,mults,baseDmg,type|
    next if !move.specialMove?
    mults[:final_damage_multiplier] *= 1.3
  }
)

BattleHandlers::DamageCalcUserAllyAbility.add(:FLOWERGIFT,
  proc { |ability,bearer,user,target,move,mults,baseDmg,type|
    if move.physicalMove? && [:Sun, :HarshSun].include?(user.battle.pbWeather)
      mults[:attack_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserAllyAbility.add(:POWERSPOT,
  proc { |ability,bearer,user,target,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] *= 1.3
  }
)

BattleHandlers::DamageCalcUserAllyAbility.copy(:POWERSPOT,:WIRED)

#===============================================================================
# DamageCalcTargetAbility handlers
#===============================================================================

BattleHandlers::DamageCalcTargetAbility.add(:ANALYTIC,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] *= 3.0/4.0 if !target.movedThisRound?
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:DRYSKIN,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.25 if type == :FIRE
  }
)

BattleHandlers::DamageCalcTargetAbility.copy(:DRYSKIN, :DRYSKINPLUS)

BattleHandlers::DamageCalcTargetAbility.add(:FILTER,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if Effectiveness.super_effective?(target.damageState.typeMod)
      mults[:final_damage_multiplier] *= 0.75
    end
  }
)

BattleHandlers::DamageCalcTargetAbility.copy(:FILTER, :SOLIDROCK, :TYRANNY)

BattleHandlers::DamageCalcTargetAbility.add(:FILTERPLUS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if Effectiveness.super_effective?(target.damageState.typeMod)
      mults[:final_damage_multiplier] *= 0.5
    end
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:ANTICIPATIONPLUS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    next if battler.pokemon.battlevariables[:anticipationplus]
    if Effectiveness.super_effective?(target.damageState.typeMod)
      mults[:final_damage_multiplier] *= 0
      battler.pokemon.battlevariables[:anticipationplus] = true
    end
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:FLOWERGIFT,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if move.specialMove? && [:Sun, :HarshSun].include?(user.battle.pbWeather)
      mults[:defense_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:FLUFFY,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] *= 2 if move.calcType == :FIRE
    mults[:final_damage_multiplier] /= 2 if move.contactMove?
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:AURAGUARD,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] /= 2 if move.contactMove?
  }
)

BattleHandlers::DamageCalcTargetAbility.copy(:AURAGUARD, :FLUFFYPLUS)

BattleHandlers::DamageCalcTargetAbility.add(:LEVIATIONGUARD,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.5
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:FURCOAT,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 2 if move.physicalMove? || move.function == "122"   # Psyshock
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:FURCOATPLUS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 2 if move.physicalMove? || move.function == "122"   # Psyshock
    mults[:base_damage_multiplier] /= 2 if type == :FIRE || type == :ICE
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:GRASSPELT,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if user.battle.field.terrain == :Grassy
      mults[:defense_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:BLOCKER,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if user.battle.field.terrain == :Shadow && move.physicalMove?
      mults[:defense_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:BOUNCER,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if user.battle.field.terrain == :Shadow && move.specialMove?
      mults[:defense_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:HEATPROOF,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] /= 2 if type == :FIRE
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:ICESCALES,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 2 if move.specialMove?
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:MARVELSCALE,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if target.pbHasAnyStatus? && move.physicalMove?
      mults[:defense_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:BECALMINGBEAUTY,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if target.pbHasAnyStatus?
      mults[:defense_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:MULTISCALE,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] /= 2 if target.hp == target.adjustedTotalhp
  }
)

BattleHandlers::DamageCalcTargetAbility.copy(:MULTISCALE, :SCALEBREAKER)

BattleHandlers::DamageCalcTargetAbility.add(:SHADOWSHIELDPLUS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] /= 2
  }
)

BattleHandlers::DamageCalcTargetAbility.copy(:SHADOWSHIELDPLUS, :THEROARING)

BattleHandlers::DamageCalcTargetAbility.add(:PROTOSYNTHESIS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if (user.effects[PBEffects::Protosynthesis] % 10 == 2 && move.physicalMove?) || (user.effects[PBEffects::Protosynthesis] % 10 == 4 && move.specialMove?)
      mults[:defense_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:PUNKROCK,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] /= 2 if move.soundMove?
  }
)

BattleHandlers::DamageCalcTargetAbility.copy(:PUNKROCK, :VOCALOID, :DISCORD)

BattleHandlers::DamageCalcTargetAbility.add(:MAGMAARMOR,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] /= 2 if move.bombMove?
  }
)

BattleHandlers::DamageCalcTargetAbility.copy(:MAGMAARMOR, :BATTLEARMOR, :ARMORTAILPLUS)

BattleHandlers::DamageCalcTargetAbility.add(:QUARKDRIVE,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if (user.effects[PBEffects::QuarkDrive] % 10 == 2 && move.physicalMove?) || (user.effects[PBEffects::QuarkDrive] % 10 == 4 && move.specialMove?)
      mults[:defense_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:BEASTBOOSTPLUS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    userStats = user.plainStats
    lowestStatValue = 9999
    loweststat = nil
    userStats.each_value { |value| lowestStatValue = value if lowestStatValue > value }
    GameData::Stat.each_main_battle do |s|
      next if userStats[s.id] > lowestStatValue
      loweststat = s.id
      break
    end
    mults[:defense_multiplier] *= 1.2 if (loweststat == :DEFENSE && move.physicalMove?) || (loweststat == :SPECIAL_DEFENSE && move.specialMove?)
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:THICKFAT,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] /= 2 if type == :FIRE || type == :ICE
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:THICKFATPLUS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.2 if move.physicalMove?
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:THEMOON,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] /= 2 if type == :FLYING
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:HAZING,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] /= 2 if type != :DARK && type != :FAIRY
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:PURIFYINGSALT,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] /= 2 if type == :GHOST
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:WATERBUBBLE,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] /= 2 if type == :FIRE
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:SHELLARMORPLUS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] *= 0.75 if !move.contactMove?
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:BATTLEARMORPLUS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.1
  }
)

BattleHandlers::DamageCalcTargetAbility.copy(:BATTLEARMORPLUS, :DEFIANTPLUS)

BattleHandlers::DamageCalcTargetAbility.add(:BULLETPROOFPLUS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.5 if move.specialMove?
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:CURSEDBODYPLUS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.5
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:FOREWARNPLUS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    next if battler.turnCount > 1
    mults[:defense_multiplier] *= 1.2
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:FRIENDGUARDPLUS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    alivecount = 0
    battle.pbParty(battler).each do |mon|
      alivecount += 1 if !mon.fainted?
    end
    mults[:final_damage_multiplier] *= 0.75 if alivecount >= 2
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:FULLMETALBODYPLUS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.2 if move.physicalMove?
    mults[:defense_multiplier] *= 0.8 if move.specialMove?
  }
)


BattleHandlers::DamageCalcTargetAbility.add(:ELECTRUMBELT,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] /= 1.2
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:SHADOWTRIAD,
  proc { |ability,target,user,move,mults,baseDmg,type|
    @battle.eachInTeamFromBattlerIndex(target.index) do |pkmn,i|
      next if !pkmn.able?
      next if !(pkmn.species.to_s.include?("HITMON") || pkmn.isFusionOf(:HITMONLEE, :HITMONCHAN, :HITMONTOP))
      mults[:defense_multiplier] *= 1.1
    end
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:VOIDSHADOWS,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.2
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:MYTHRIL,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.3
  }
)


#===============================================================================
# DamageCalcTargetAbilityNonIgnorable handlers
#===============================================================================

BattleHandlers::DamageCalcTargetAbilityNonIgnorable.add(:ASONE,
  proc { |ability,target,user,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] *= 100.0
  }
)

BattleHandlers::DamageCalcTargetAbilityNonIgnorable.add(:PRISMARMOR,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if Effectiveness.super_effective?(target.damageState.typeMod)
      mults[:final_damage_multiplier] *= 0.5
    end
    mults[:final_damage_multiplier] /= 2 if move.bombMove?
  }
)

BattleHandlers::DamageCalcTargetAbilityNonIgnorable.add(:SHADOWSHIELD,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if target.hp==target.adjustedTotalhp
      mults[:final_damage_multiplier] /= 2
    end
  }
)

#===============================================================================
# DamageCalcTargetAllyAbility handlers
#===============================================================================

BattleHandlers::DamageCalcTargetAllyAbility.add(:FLOWERGIFT,
  proc { |ability,bearer,user,target,move,mults,baseDmg,type|
    if move.specialMove? && [:Sun, :HarshSun].include?(user.battle.pbWeather)
      mults[:defense_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcTargetAllyAbility.add(:FRIENDGUARD,
  proc { |ability,bearer,user,target,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] *= 0.75
  }
)

BattleHandlers::DamageCalcTargetAllyAbility.copy(:FRIENDGUARD, :FRIENDGUARDPLUS, :VOCALOID)

#===============================================================================
# CriticalCalcUserAbility handlers
#===============================================================================

BattleHandlers::CriticalCalcUserAbility.add(:MERCILESS,
  proc { |ability,user,target,c|
    next 99 if target.poisoned?
  }
)

BattleHandlers::CriticalCalcUserAbility.add(:NOMERCY,
  proc { |ability,user,target,c|
    next 99 if target.pbHasAnyStatus?
  }
)

BattleHandlers::CriticalCalcUserAbility.add(:SUPERLUCK,
  proc { |ability,user,target,c|
    next c+1
  }
)

BattleHandlers::CriticalCalcUserAbility.copy(:SUPERLUCK, :SUPERSNIPER, :COMPOUNDEYESPLUS)

#===============================================================================
# CriticalCalcTargetAbility handlers
#===============================================================================

BattleHandlers::CriticalCalcTargetAbility.add(:BATTLEARMOR,
  proc { |ability,target,user,c|
    next -1
  }
)

BattleHandlers::CriticalCalcTargetAbility.copy(:BATTLEARMOR, :BATTLEARMORPLUS, :SHELLARMOR, :SHELLARMORPLUS, :ARMORTAILPLUS, :FULLMETALBODYPLUS, :MYTHRIL)

BattleHandlers::CriticalCalcTargetAbility.add(:NOMERCY,
  proc { |ability,target,user,c|
    next 99 if user.pbHasAnyStatus? if c > 0
  }
)

#===============================================================================
# TargetAbilityOnHit handlers
#===============================================================================

BattleHandlers::TargetAbilityOnHit.add(:AFTERMATH,
  proc { |ability,target,user,move,battle|
    next if !target.fainted?
    next if !move.pbContactMove?(user)
    battle.pbShowAbilitySplash(target)
    if !battle.moldBreaker
      dampBattler = battle.pbCheckGlobalAbility([:DAMP, :DAMPPLUS])
      if dampBattler
        battle.pbShowAbilitySplash(dampBattler)
        if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
          battle.pbDisplay(_INTL("{1} cannot use {2}!",target.pbThis,target.abilityName))
        else
          battle.pbDisplay(_INTL("{1} cannot use {2} because of {3}'s {4}!",
             target.pbThis,target.abilityName,dampBattler.pbThis(true),dampBattler.abilityName))
        end
        battle.pbHideAbilitySplash(dampBattler)
        battle.pbHideAbilitySplash(target)
        next
      end
    end
    if user.takesIndirectDamage?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH) &&
       user.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      battle.scene.pbDamageAnimation(user)
      user.pbReduceHP(user.totalhp/4,false)
      battle.pbDisplay(_INTL("{1} was caught in the aftermath!",user.pbThis))
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.copy(:AFTERMATH,:AFTERMATHPLUS)

BattleHandlers::TargetAbilityOnHit.add(:ANGERPOINT,
  proc { |ability,target,user,move,battle|
    next if !target.damageState.critical
    next if !target.pbCanRaiseStatStage?(:ATTACK,target)
    battle.pbShowAbilitySplash(target)
    target.stages[:ATTACK] = 6
    battle.pbCommonAnimation("StatUp",target)
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("{1} maxed its {2}!",target.pbThis,GameData::Stat.get(:ATTACK).name))
    else
      battle.pbDisplay(_INTL("{1}'s {2} maxed its {3}!",
         target.pbThis,target.abilityName,GameData::Stat.get(:ATTACK).name))
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:ANGERPOINTPLUS,
  proc { |ability,target,user,move,battle|
    next if !target.damageState.critical
    next if !target.pbCanRaiseStatStage?(:ATTACK,target)
    target.pbRaiseStatStageByAbility(:ATTACK,3,target,true,GameData::Ability.get(ability).name)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:FURY,
  proc { |ability,target,user,move,battle|
    next if !target.pbCanRaiseStatStage?(:ATTACK,target)
    target.pbRaiseStatStageByAbility(:ATTACK,1,target,true,GameData::Ability.get(ability).name)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:CURSEDBODY,
  proc { |ability,target,user,move,battle|
    next if user.fainted?
    next if user.effects[PBEffects::Disable]>0
    next if user.isDynamaxed?
    regularMove = nil
    user.eachMove do |m|
      next if m.id!=user.lastRegularMoveUsed
      regularMove = m
      break
    end
    next if !regularMove || (regularMove.pp==0 && regularMove.total_pp>0)
    next if battle.pbRandom(100, target, user)>=30
    battle.pbShowAbilitySplash(target)
    if !move.pbMoveFailedAromaVeil?(target,user,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      user.effects[PBEffects::Disable]     = 3
      user.effects[PBEffects::DisableMove] = regularMove.id
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s {2} was disabled!",user.pbThis,regularMove.name))
      else
        battle.pbDisplay(_INTL("{1}'s {2} was disabled by {3}'s {4}!",
           user.pbThis,regularMove.name,target.pbThis(true),target.abilityName))
      end
      battle.pbHideAbilitySplash(target)
      user.pbItemStatusCureCheck
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.copy(:CURSEDBODY, :CURSEDBODYPLUS)

BattleHandlers::TargetAbilityOnHit.add(:CUTECHARM,
  proc { |ability,target,user,move,battle|
    next if target.fainted?
    next if !move.pbContactMove?(user)
    next if battle.pbRandom(100, target, user)>=30
    battle.pbShowAbilitySplash(target)
    if user.pbCanAttract?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH) &&
       user.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} made {3} fall in love!",target.pbThis,
           target.abilityName,user.pbThis(true))
      end
      user.pbAttract(target,msg)
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:CUTECHARMPLUS,
  proc { |ability,target,user,move,battle|
    next if target.fainted?
    next if !move.physicalMove?
    battle.pbShowAbilitySplash(target)
    if user.pbCanAttract?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH) &&
       user.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} made {3} fall in love!",target.pbThis,
           target.abilityName,user.pbThis(true))
      end
      user.pbAttract(target,msg)
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:EFFECTSPORE,
  proc { |ability,target,user,move,battle|
    # NOTE: This ability has a 30% chance of triggering, not a 30% chance of
    #       inflicting a status condition. It can try (and fail) to inflict a
    #       status condition that the user is immune to.
    next if !move.pbContactMove?(user)
    next if battle.pbRandom(100, target, user)>=30
    r = battle.pbRandom(3)
    next if r==0 && user.asleep?
    next if r==1 && user.poisoned?
    next if r==2 && user.paralyzed?
    battle.pbShowAbilitySplash(target)
    if user.affectedByPowder?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH) &&
       user.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      case r
      when 0
        if user.pbCanSleep?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
          msg = nil
          if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
            msg = _INTL("{1}'s {2} made {3} fall asleep!",target.pbThis,
               target.abilityName,user.pbThis(true))
          end
          user.pbSleep(msg)
        end
      when 1
        if user.pbCanPoison?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
          msg = nil
          if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
            msg = _INTL("{1}'s {2} poisoned {3}!",target.pbThis,
               target.abilityName,user.pbThis(true))
          end
          user.pbPoison(target,msg)
        end
      when 2
        if user.pbCanParalyze?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
          msg = nil
          if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
            msg = _INTL("{1}'s {2} paralyzed {3}! It may be unable to move!",
               target.pbThis,target.abilityName,user.pbThis(true))
          end
          user.pbParalyze(target,msg)
        end
      end
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:EFFECTSPOREPLUS,
  proc { |ability,target,user,move,battle|
    # NOTE: This ability has a 30% chance of triggering, not a 30% chance of
    #       inflicting a status condition. It can try (and fail) to inflict a
    #       status condition that the user is immune to.
    next if !move.physicalMove?
    next if !user.affectedByPowder?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
    effectlist = [:POISON, :BURN, :PARALYSIS, :FROZEN, :SLEEP, :WITHER, PBEffects::Trapping, PBEffects::MeanLook, PBEffects::Confusion, PBEffects::Curse, PBEffects::Yawn, PBEffects::Encore, PBEffects::HealBlock, PBEffects::Foresight, PBEffects::Attract, PBEffects::SmackDown, PBEffects::LeechSeed, PBEffects::LockOn, PBEffects::Disable, PBEffects::GastroAcid, PBEffects::SaltCure, PBEffects::Taunt, PBEffects::Telekinesis, PBEffects::ThroatChop, PBEffects::Torment]
    battle.pbShowAbilitySplash(target)
    effect = effectlist.sample
    case effect
    when :POISON
      if user.pbCanPoison?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
        user.pbPoison(target)
      end
    when :BURN
      if user.pbCanBurn?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
        user.pbBurn(target)
      end
    when :PARALYSIS
      if user.pbCanParalyze?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
        user.pbParalyze(target)
      end
    when :FROZEN
      if user.pbCanFreeze?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
        user.pbFreeze(target)
      end
    when :SLEEP
      if user.pbCanSleep?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
        user.pbSleep()
      end
    when :WITHER
      if user.pbCanWither?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
        user.pbWither(target)
      end
    when PBEffects::Trapping
      if target.hasActiveItem?(:GRIPCLAW)
        user.effects[PBEffects::Trapping] = (Settings::MECHANICS_GENERATION >= 5) ? 8 : 6
      else
        user.effects[PBEffects::Trapping] = 5+battle.pbRandom(2, target, user, false)
      end
      user.effects[PBEffects::TrappingMove] = :BIND
      user.effects[PBEffects::TrappingUser] = target.index
      battle.pbDisplay(_INTL("{1} was squeezed by {2}!",user.pbThis,target.pbThis(true)))
    when PBEffects::MeanLook
      user.effects[PBEffects::MeanLook] = target.index
      battle.pbDisplay(_INTL("{1} can no longer escape!",user.pbThis))
    when PBEffects::Confusion
      user.pbConfuse if user.pbCanConfuse?(target,false,nil)
    when PBEffects::Curse
      battle.applyEffect(target, user, :Curse)
    when PBEffects::Yawn
      battle.applyEffect(target, user, :Yawn, 2)
    when PBEffects::Encore
      user.effects[PBEffects::Encore]     = 4
      user.effects[PBEffects::EncoreMove] = move
      battle.pbDisplay(_INTL("{1} received an encore!",user.pbThis))
      user.pbItemStatusCureCheck
    when PBEffects::HealBlock
      user.effects[PBEffects::HealBlock] = 5
      battle.pbDisplay(_INTL("{1} was prevented from healing!",user.pbThis))
      user.pbItemStatusCureCheck
    when PBEffects::Foresight
      user.effects[PBEffects::Foresight] = true
      battle.pbDisplay(_INTL("{1} was identified!",user.pbThis))
    when PBEffects::Attract
      user.pbAttract(user) if user.pbCanAttract?(target, false)
    when PBEffects::SmackDown
      user.effects[PBEffects::SmackDown] = true
      user.effects[PBEffects::MagnetRise] = 0
      user.effects[PBEffects::Telekinesis] = 0
      battle.pbDisplay(_INTL("{1} fell straight down!", user.pbThis))
    when PBEffects::LeechSeed
      user.effects[PBEffects::LeechSeed] = target.index
      battle.pbDisplay(_INTL("{1} was seeded!",user.pbThis))
    when PBEffects::LockOn
      target.effects[PBEffects::LockOn]    = 2
      target.effects[PBEffects::LockOnPos] = user.index
      battle.pbDisplay(_INTL("{1} took aim at {2}!",target.pbThis,user.pbThis(true)))
    when PBEffects::Disable
      user.effects[PBEffects::Disable]     = 5
      user.effects[PBEffects::DisableMove] = move
      battle.pbDisplay(_INTL("{1}'s {2} was disabled!",user.pbThis,
         GameData::Move.get(move).name))
      user.pbItemStatusCureCheck
    when PBEffects::GastroAcid
      user.effects[PBEffects::GastroAcid] = true
      user.effects[PBEffects::Truant] = false
      battle.pbDisplay(_INTL("{1}'s Ability was suppressed!", user.pbThis))
      user.pbOnAbilityChanged(user.ability)
    when PBEffects::SaltCure
      user.effects[PBEffects::SaltCure] = true
      battle.pbDisplay(_INTL("{1} was salt cured!",user.pbThis))
    when PBEffects::CloudMinion
      user.effects[PBEffects::CloudMinion] = true
      battle.pbDisplay(_INTL("{1} was Cloud Minioned!",user.pbThis))
    when PBEffects::Taunt
        b.effects[PBEffects::Taunt] = 4
        battle.pbDisplay(_INTL("{1} fell for the taunt!",b.pbThis))
        b.pbItemStatusCureCheck
    when PBEffects::Telekinesis
      user.effects[PBEffects::Telekinesis] = 3
      battle.pbDisplay(_INTL("{1} was hurled into the air!", user.pbThis))
    when PBEffects::ThroatChop
      battle.pbDisplay(_INTL("The effects of {1} prevent {2} from using certain moves!",
                              "Troat Chop", user.pbThis(true)))
      user.effects[PBEffects::ThroatChop] = 3
    when PBEffects::Torment
      user.effects[PBEffects::Torment] = true
      battle.pbDisplay(_INTL("{1} was subjected to torment!",user.pbThis))
      user.pbItemStatusCureCheck
    end
    battle.pbHideAbilitySplash(user)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:FLAMEBODY,
  proc { |ability,target,user,move,battle|
    next if !move.pbContactMove?(user)
    next if user.burned? || battle.pbRandom(100, target, user)>=30
    battle.pbShowAbilitySplash(target)
    if user.pbCanBurn?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH) &&
       user.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} burned {3}!",target.pbThis,target.abilityName,user.pbThis(true))
      end
      user.pbBurn(target,msg)
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:FLAMEBODYPLUS,
  proc { |ability,target,user,move,battle|
    next if !move.physicalMove?
    battle.pbShowAbilitySplash(target)
    if user.pbCanBurn?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH) &&
       user.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} burned {3}!",target.pbThis,target.abilityName,user.pbThis(true))
      end
      user.pbBurn(target,msg)
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:LIQUIDDEATH,
  proc { |ability,target,user,move,battle|
    next if !move.pbContactMove(user) && !move.physicalMove?
    battle.pbShowAbilitySplash(target)
    if move.physicalMove? && !user.hyperReversed? && user.pbCanHyperReverse?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      user.pbHyperReverse(target)
    end
    if move.pbContactMove?(user)
      if user.takesIndirectDamage?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH) &&
         user.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
        battle.scene.pbDamageAnimation(user)
        user.pbReduceHP(user.totalhp/8,false)
        if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
          battle.pbDisplay(_INTL("{1} is hurt!",user.pbThis))
        else
          battle.pbDisplay(_INTL("{1} is hurt by {2}'s {3}!",user.pbThis,
             target.pbThis(true),target.abilityName))
        end
      end
    end
    if move.physicalMove? && !target.pbOpposingSide.effects[PBEffects::ToxicSpikes] >= 2
      target.pbOpposingSide.effects[PBEffects::ToxicSpikes] += 1
      battle.pbDisplay(_INTL("Poison spikes were scattered all around {1}'s feet!",
                              target.pbOpposingTeam(true)))
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:GOOEY,
  proc { |ability,target,user,move,battle|
    next if !move.pbContactMove?(user)
    user.pbLowerStatStageByAbility(:SPEED,1,target,true,true,GameData::Ability.get(ability).name)
  }
)

BattleHandlers::TargetAbilityOnHit.copy(:GOOEY,:TANGLINGHAIR)

BattleHandlers::TargetAbilityOnHit.add(:ILLUSION,
  proc { |ability,target,user,move,battle|
    # NOTE: This intentionally doesn't show the ability splash.
    next if !target.effects[PBEffects::Illusion]
    target.effects[PBEffects::Illusion] = nil
    battle.scene.pbChangePokemon(target,target.pokemon)
    battle.pbDisplay(_INTL("{1}'s illusion wore off!",target.pbThis))
    battle.pbSetSeen(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:INNARDSOUT,
  proc { |ability,target,user,move,battle|
    next if !target.fainted? || user.dummy
    battle.pbShowAbilitySplash(target)
    if user.takesIndirectDamage?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      battle.scene.pbDamageAnimation(user)
      user.pbReduceHP(target.damageState.hpLost/target.hpbars,false)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} is hurt!",user.pbThis))
      else
        battle.pbDisplay(_INTL("{1} is hurt by {2}'s {3}!",user.pbThis,
           target.pbThis(true),target.abilityName))
      end
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:IRONBARBS,
  proc { |ability,target,user,move,battle|
    next if !move.pbContactMove?(user)
    battle.pbShowAbilitySplash(target)
    if user.takesIndirectDamage?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH) &&
       user.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      battle.scene.pbDamageAnimation(user)
      user.pbReduceHP(user.totalhp/8,false)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} is hurt!",user.pbThis))
      else
        battle.pbDisplay(_INTL("{1} is hurt by {2}'s {3}!",user.pbThis,
           target.pbThis(true),target.abilityName))
      end
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.copy(:IRONBARBS,:ROUGHSKIN)

BattleHandlers::TargetAbilityOnHit.add(:MYTHRIL,
  proc { |ability,target,user,move,battle|
    next if user.pbOwnSide.effects[PBEffects::SteelSpikes]
    battle.pbShowAbilitySplash(target)
    user.pbOwnSide.effects[PBEffects::SteelSpikes] = true
    @battle.pbDisplay(_INTL("Steel spikes were scattered all around {1}'s feet!",
                            user.pbTeam(true)))
    battle.pbHideAbilitySplash(target)
  }
)
BattleHandlers::TargetAbilityOnHit.add(:JUSTIFIED,
  proc { |ability,target,user,move,battle|
    next if move.calcType != :DARK
    target.pbRaiseStatStageByAbility(:ATTACK,1,target,true,GameData::Ability.get(ability).name)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:MUMMY,
  proc { |ability,target,user,move,battle|
    next if !move.pbContactMove?(user)
    next if user.fainted?
    next if user.unstoppableAbility? || user.ability == ability
    oldAbil = nil
    battle.pbShowAbilitySplash(target) if user.opposes?(target)
    if user.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      oldAbil = user.ability
      battle.pbShowAbilitySplash(user,true,false) if user.opposes?(target)
      user.ability = ability
      battle.pbReplaceAbilitySplash(user) if user.opposes?(target)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s Ability became {2}!",user.pbThis,user.abilityName))
      else
        battle.pbDisplay(_INTL("{1}'s Ability became {2} because of {3}!",
           user.pbThis,user.abilityName,target.pbThis(true)))
      end
      battle.pbHideAbilitySplash(user) if user.opposes?(target)
    end
    battle.pbHideAbilitySplash(target) if user.opposes?(target)
    user.pbOnAbilityChanged(oldAbil) if oldAbil != nil
  }
)

BattleHandlers::TargetAbilityOnHit.copy(:MUMMY, :ZOMBIE)

BattleHandlers::TargetAbilityOnHit.add(:POISONPOINT,
  proc { |ability,target,user,move,battle|
    next if !move.pbContactMove?(user)
    next if user.poisoned? || battle.pbRandom(100, target, user)>=30
    battle.pbShowAbilitySplash(target)
    if user.pbCanPoison?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH) &&
       user.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} poisoned {3}!",target.pbThis,target.abilityName,user.pbThis(true))
      end
      user.pbPoison(target,msg)
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:RATTLED,
  proc { |ability,target,user,move,battle|
    next if ![:BUG, :DARK, :GHOST].include?(move.calcType)
    target.pbRaiseStatStageByAbility(:SPEED,1,target,true,GameData::Ability.get(ability).name)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:SNOWCLOAK,
  proc { |ability,target,user,move,battle|
    next if !move.pbContactMove?(user)
    next if user.frozen? || battle.pbRandom(100, target, user)>=30
    battle.pbShowAbilitySplash(target)
    if user.pbCanFreeze?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH) &&
       user.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} frostbites {3}!",target.pbThis,target.abilityName,user.pbThis(true))
      end
      user.pbFreeze(target)
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:STAMINA,
  proc { |ability,target,user,move,battle|
    target.pbRaiseStatStageByAbility(:DEFENSE,1,target,true,GameData::Ability.get(ability).name)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:SHADOWSTEEL,
  proc { |ability,target,user,move,battle|
    if move.pbContactMove?(user)
      battle.pbShowAbilitySplash(target)
      if user.takesIndirectDamage?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH) &&
         user.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
        battle.scene.pbDamageAnimation(user)
        user.pbReduceHP(user.totalhp/8,false)
        if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
          battle.pbDisplay(_INTL("{1} is hurt!",user.pbThis))
        else
          battle.pbDisplay(_INTL("{1} is hurt by {2}'s {3}!",user.pbThis,
             target.pbThis(true),target.abilityName))
        end
      end
    end
    target.pbRaiseStatStageByAbility(:SPECIAL_DEFENSE,1,target,true,GameData::Ability.get(ability).name)
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:STATIC,
  proc { |ability,target,user,move,battle|
    next if !move.pbContactMove?(user)
    next if user.paralyzed? || battle.pbRandom(100, target, user)>=30
    battle.pbShowAbilitySplash(target)
    if user.pbCanParalyze?(target,PokeBattle_SceneConstants::USE_ABILITY_SPLASH) &&
       user.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} paralyzed {3}! It may be unable to move!",
           target.pbThis,target.abilityName,user.pbThis(true))
      end
      user.pbParalyze(target,msg)
    end
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.copy(:STATIC,:CHARGEDEXPLOSIVE)

BattleHandlers::TargetAbilityOnHit.add(:TOXICDEBRIS,
  proc { |ability,target,user,move,battle|
    next if !move.physicalMove?
    next if target.pbOpposingSide.effects[PBEffects::ToxicSpikes] >= 2
    battle.pbShowAbilitySplash(target)
    target.pbOpposingSide.effects[PBEffects::ToxicSpikes] += 1
    battle.pbDisplay(_INTL("Poison spikes were scattered all around {1}'s feet!",
                            target.pbOpposingTeam(true)))
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:FLAMEDEBRIS,
  proc { |ability,target,user,move,battle|
    next if !move.physicalMove?
    next if target.pbOpposingSide.effects[PBEffects::FlameSpikes] >= 1
    battle.pbShowAbilitySplash(target)
    target.pbOpposingSide.effects[PBEffects::FlameSpikes] += 1
    battle.pbDisplay(_INTL("Flame spikes were scattered all around {1}'s feet!",
                            target.pbOpposingTeam(true)))
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:FROSTDEBRIS,
  proc { |ability,target,user,move,battle|
    next if !move.physicalMove?
    next if target.pbOpposingSide.effects[PBEffects::FrostSpikes] >= 1
    battle.pbShowAbilitySplash(target)
    target.pbOpposingSide.effects[PBEffects::FrostSpikes] += 1
    battle.pbDisplay(_INTL("Frost spikes were scattered all around {1}'s feet!",
                            target.pbOpposingTeam(true)))
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:CHARGEDDEBRIS,
  proc { |ability,target,user,move,battle|
    next if !move.physicalMove?
    next if target.pbOpposingSide.effects[PBEffects::ChargeStones]
    battle.pbShowAbilitySplash(target)
    target.pbOpposingSide.effects[PBEffects::ChargeStones] = true
    battle.pbDisplay(_INTL("Charge stones were scattered all around {1}'s feet!",
                            target.pbOpposingTeam(true)))
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:WATERCOMPACTION,
  proc { |ability,target,user,move,battle|
    next if move.calcType != :WATER
    target.pbRaiseStatStageByAbility(:DEFENSE,2,target,true,GameData::Ability.get(ability).name)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:WEAKARMOR,
  proc { |ability,target,user,move,battle|
    next if !move.physicalMove?
    next if !target.pbCanLowerStatStage?(:DEFENSE, target) &&
            !target.pbCanRaiseStatStage?(:SPEED, target)
    battle.pbShowAbilitySplash(target)
    target.pbLowerStatStageByAbility(:DEFENSE, 1, target, false, false,GameData::Ability.get(ability).name)
    target.pbRaiseStatStageByAbility(:SPEED, 2, target, false,GameData::Ability.get(ability).name)
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:SANDSPIT,
  proc { |ability,target,user,move,battle|
    pbBattleWeatherAbility(:Sandstorm, user, battle)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:SEEDSOWER,
  proc { |ability,target,user,move,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbStartTerrain(battler, :Grassy)
  }
)

BattleHandlers::TargetAbilityOnHit.add(:SHADOWSTREAM,
  proc { |ability,target,user,move,battle|
    pbBattleWeatherAbility(:ShadowSky, user, battle)
  }
)

#===============================================================================
# UserAbilityOnHit handlers
#===============================================================================

BattleHandlers::UserAbilityOnHit.add(:MOXIEPLUS,
  proc { |ability,user,target,move,battle|
    next if battle.pbRandom(100, user, target)>=20
    next if !user.pbCanRaiseStatStage?(:ATTACK,user)
    user.pbRaiseStatStageByAbility(:ATTACK,1,user,true,GameData::Ability.get(ability).real_name)
  }
)

BattleHandlers::UserAbilityOnHit.add(:HYPERCUTTERPLUS,
  proc { |ability,user,target,move,battle|
    next if battle.pbRandom(100, user, target)>=20
    next if !target.pbCanLowerStatStage?(:DEFENSE,user)
    target.pbLowerStatStageByAbility(:DEFENSE,1,user,true,false,GameData::Ability.get(ability).real_name)
  }
)

BattleHandlers::UserAbilityOnHit.add(:POISONTOUCH,
  proc { |ability,user,target,move,battle|
    next if !move.contactMove?
    next if battle.pbRandom(100, user, target)>=30
    battle.pbShowAbilitySplash(user)
    if target.hasActiveAbility?([:SHIELDDUST, :TYRANNY, :DISCORD]) && !battle.moldBreaker
      battle.pbShowAbilitySplash(target)
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} is unaffected!",target.pbThis))
      end
      battle.pbHideAbilitySplash(target)
    elsif target.pbCanPoison?(user,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} poisoned {3}!",user.pbThis,user.abilityName,target.pbThis(true))
      end
      target.pbPoison(user,msg)
    end
    battle.pbHideAbilitySplash(user)
  }
)

BattleHandlers::UserAbilityOnHit.add(:TOXICCHAIN,
  proc { |ability,user,target,move,battle|
    next if battle.pbRandom(100, user, target)>=30
    battle.pbShowAbilitySplash(user)
    if target.hasActiveAbility?([:SHIELDDUST, :TYRANNY, :DISCORD]) && !battle.moldBreaker
      battle.pbShowAbilitySplash(target)
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} is unaffected!",target.pbThis))
      end
      battle.pbHideAbilitySplash(target)
    elsif target.pbCanPoison?(user,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} poisoned {3}!",user.pbThis,user.abilityName,target.pbThis(true))
      end
      target.pbPoison(user,msg,true)
    end
    battle.pbHideAbilitySplash(user)
  }
)

BattleHandlers::UserAbilityOnHit.add(:MANOWAR,
  proc { |ability,user,target,move,battle|
    next if !move.contactMove?
    next if battle.pbRandom(100, user, target)>=10
    next if move.type != :WATER
    battle.pbShowAbilitySplash(user)
    if target.hasActiveAbility?([:SHIELDDUST, :TYRANNY, :DISCORD]) && !battle.moldBreaker
      battle.pbShowAbilitySplash(target)
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} is unaffected!",target.pbThis))
      end
      battle.pbHideAbilitySplash(target)
    elsif target.pbCanPoison?(user,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} poisoned {3}!",user.pbThis,user.abilityName,target.pbThis(true))
      end
      target.pbPoison(user,msg)
    end
    battle.pbHideAbilitySplash(user)
  }
)

BattleHandlers::UserAbilityOnHit.add(:FIRETOUCH,
  proc { |ability,user,target,move,battle|
    next if !move.contactMove?
    next if battle.pbRandom(100, user, target)>=30
    battle.pbShowAbilitySplash(user)
    if target.hasActiveAbility?([:SHIELDDUST, :TYRANNY, :DISCORD]) && !battle.moldBreaker
      battle.pbShowAbilitySplash(target)
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} is unaffected!",target.pbThis))
      end
      battle.pbHideAbilitySplash(target)
    elsif target.pbCanBurn?(user,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} burned {3}!",user.pbThis,user.abilityName,target.pbThis(true))
      end
      target.pbBurn(user,msg)
    end
    battle.pbHideAbilitySplash(user)
  }
)

BattleHandlers::UserAbilityOnHit.add(:FLASHFIREPLUS,
  proc { |ability,user,target,move,battle|
    next if battle.pbRandom(100, user, target)>=10
    battle.pbShowAbilitySplash(user)
    if target.hasActiveAbility?([:SHIELDDUST, :TYRANNY, :DISCORD]) && !battle.moldBreaker
      battle.pbShowAbilitySplash(target)
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} is unaffected!",target.pbThis))
      end
      battle.pbHideAbilitySplash(target)
    elsif target.pbCanBurn?(user,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} burned {3}!",user.pbThis,user.abilityName,target.pbThis(true))
      end
      target.pbBurn(user,msg)
    end
    battle.pbHideAbilitySplash(user)
  }
)

BattleHandlers::UserAbilityOnHit.add(:FROSTTOUCH,
  proc { |ability,user,target,move,battle|
    next if !move.contactMove?
    next if battle.pbRandom(100, user, target)>=30
    battle.pbShowAbilitySplash(user)
    if target.hasActiveAbility?([:SHIELDDUST, :TYRANNY, :DISCORD]) && !battle.moldBreaker
      battle.pbShowAbilitySplash(target)
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} is unaffected!",target.pbThis))
      end
      battle.pbHideAbilitySplash(target)
    elsif target.pbCanFreeze?(user,PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} frostbites {3}!",user.pbThis,user.abilityName,target.pbThis(true))
      end
      target.pbFreeze(user, msg)
    end
    battle.pbHideAbilitySplash(user)
  }
)

BattleHandlers::UserAbilityOnHit.add(:FRISKPLUS,
  proc { |ability,user,target,move,battle|
    next if battle.pbRandom(100, user, target)>=30
    next if target.damageState.unaffected || target.damageState.substitute
    next if !target.item || target.unlosableItem?(target.item)
    next if target.hasActiveAbility?([:STICKYHOLD, :EONBOOST]) && !battle.moldBreaker
    battle.pbShowAbilitySplash(user)
    itemName = target.itemName
    target.pbRemoveItem(false)
    battle.pbDisplay(_INTL("{1} dropped its {2}!",target.pbThis,itemName))
    battle.pbHideAbilitySplash(user)
  }
)

BattleHandlers::UserAbilityOnHit.add(:STUN,
  proc { |ability,user,target,move,battle|
    next if target.movedThisRound?
    next if target.fainted?
    next if target.status == :PARALYSIS
    next if user.pokemon.battlevariables[:stun]
    battle.pbShowAbilitySplash(user)
    if target.hasActiveAbility?([:SHIELDDUST, :TYRANNY, :DISCORD]) && !battle.moldBreaker
      battle.pbShowAbilitySplash(target)
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} is unaffected!",target.pbThis))
      end
      battle.pbHideAbilitySplash(target)
    else
      msg = nil
      if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} paralyzed {3}!",user.pbThis,user.abilityName,target.pbThis(true))
      end
      target.pbParalyze(user,msg)
    end
    battle.pbHideAbilitySplash(user)
    user.pokemon.battlevariables[:stun] = true
  }
)

BattleHandlers::UserAbilityOnHit.add(:ZOMBIE,
  proc { |ability,user,target,move,battle|
    next if !move.pbContactMove?(user)
    next if target.unstoppableAbility? || target.ability == ability
    oldAbil = nil
    battle.pbShowAbilitySplash(user) if target.opposes?(user)
    if target.affectedByContactEffect?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      oldAbil = target.ability
      battle.pbShowAbilitySplash(target,true,false) if target.opposes?(user)
      target.ability = ability
      battle.pbReplaceAbilitySplash(target) if target.opposes?(user)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s Ability became {2}!",target.pbThis,target.abilityName))
      else
        battle.pbDisplay(_INTL("{1}'s Ability became {2} because of {3}!",
           target.pbThis,target.abilityName,user.pbThis(true)))
      end
      battle.pbHideAbilitySplash(target) if target.opposes?(user)
    end
    battle.pbHideAbilitySplash(user) if target.opposes?(user)
    target.pbOnAbilityChanged(oldAbil) if oldAbil != nil
  }
)

#===============================================================================
# UserAbilityEndOfMove handlers
#===============================================================================

BattleHandlers::UserAbilityEndOfMove.add(:BEASTBOOST,
  proc { |ability,user,targets,move,battle|
    next if battle.pbAllFainted?(user.idxOpposingSide)
    numFainted = 0
    targets.each { |b| numFainted += 1 if b.damageState.fainted }
    next if numFainted == 0
    userStats = user.plainStats
    highestStatValue = 0
    userStats.each_value { |value| highestStatValue = value if highestStatValue < value }
    GameData::Stat.each_main_battle do |s|
      next if userStats[s.id] < highestStatValue
      if user.pbCanRaiseStatStage?(s.id, user)
        user.pbRaiseStatStageByAbility(s.id, numFainted, user, true, GameData::Ability.get(ability).name)
      end
      break
    end
  }
)

BattleHandlers::UserAbilityEndOfMove.copy(:BEASTBOOST, :BEASTBOOSTPLUS, :EELEVATE)

BattleHandlers::UserAbilityEndOfMove.add(:MAGICIAN,
  proc { |ability,user,targets,move,battle|
    next if battle.futureSight
    next if !move.pbDamagingMove?
    next if user.item
    next if battle.wildBattle? && user.opposes?
    targets.each do |b|
      next if b.damageState.unaffected || b.damageState.substitute
      next if !b.item
      next if b.unlosableItem?(b.item) || user.unlosableItem?(b.item)
      battle.pbShowAbilitySplash(user)
      if b.hasActiveAbility?([:STICKYHOLD, :EONBOOST])
        battle.pbShowAbilitySplash(b) if user.opposes?(b)
        if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
          battle.pbDisplay(_INTL("{1}'s item cannot be stolen!",b.pbThis))
        end
        battle.pbHideAbilitySplash(b) if user.opposes?(b)
        next
      end
      user.item = b.item
      b.item = nil
      b.effects[PBEffects::Unburden] = true
      if battle.wildBattle? && !user.initialItem && user.item == b.initialItem
        user.setInitialItem(user.item)
        b.setInitialItem(nil)
      end
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} stole {2}'s {3}!",user.pbThis,
           b.pbThis(true),user.itemName))
      else
        battle.pbDisplay(_INTL("{1} stole {2}'s {3} with {4}!",user.pbThis,
           b.pbThis(true),user.itemName,user.abilityName))
      end
      battle.pbHideAbilitySplash(user)
      user.pbHeldItemTriggerCheck
      break
    end
  }
)

BattleHandlers::UserAbilityEndOfMove.add(:MOXIE,
  proc { |ability,user,targets,move,battle|
    next if battle.pbAllFainted?(user.idxOpposingSide)
    numFainted = 0
    targets.each { |b| numFainted += 1 if b.damageState.fainted }
    next if numFainted==0 || !user.pbCanRaiseStatStage?(:ATTACK,user)
    user.pbRaiseStatStageByAbility(:ATTACK,numFainted,user,true,GameData::Ability.get(ability).name)
  }
)

BattleHandlers::UserAbilityEndOfMove.copy(:MOXIE, :MOXIEPLUS)

BattleHandlers::UserAbilityEndOfMove.add(:BATTLEBOND,
  proc { |ability,user,targets,move,battle|
    next if user.fainted?
    next if user.pokemon.battlevariables[:battlebond]
    next if battle.pbAllFainted?(user.idxOpposingSide)
    numFainted = 0
    targets.each { |b| numFainted += 1 if b.damageState.fainted }
    next if numFainted==0
    battle.pbShowAbilitySplash(user)
    user.pbRaiseStatStageByAbility(:ATTACK,1,user,false,GameData::Ability.get(ability).real_name)
    user.pbRaiseStatStageByAbility(:SPECIAL_ATTACK,1,user,false,GameData::Ability.get(ability).real_name)
    user.pbRaiseStatStageByAbility(:SPEED,1,user,false,GameData::Ability.get(ability).real_name)
    user.pokemon.battlevariables[:battlebond] = true
    battle.pbHideAbilitySplash(user)
  }
)

BattleHandlers::UserAbilityEndOfMove.add(:BATTLEBONDPLUS,
  proc { |ability,user,targets,move,battle|
    next if user.fainted?
    next if user.pokemon.battlevariables[:battlebond]
    next if battle.pbAllFainted?(user.idxOpposingSide)
    numFainted = 0
    targets.each { |b| numFainted += 1 if b.damageState.fainted }
    next if numFainted==0
    battle.pbShowAbilitySplash(user)
    if user.isSpecies?(:GRENINJA)
      @battle.pbDisplay(_INTL("{1} became fully charged due to its bond with its Trainer!",user.pbThis))
      battleTransForm(user, :BATTLEBONDGRENINJA, true)
      @battle.pbDisplay(_INTL("{1} became Ash-Greninja!",user.pbThis))
    else
      user.pbRaiseStatStageByAbility(:ATTACK,1,user,false,GameData::Ability.get(ability).real_name)
      user.pbRaiseStatStageByAbility(:SPECIAL_ATTACK,1,user,false,GameData::Ability.get(ability).real_name)
      user.pbRaiseStatStageByAbility(:SPEED,1,user,false,GameData::Ability.get(ability).real_name)
    end
    user.pokemon.battlevariables[:battlebond] = true
    battle.pbHideAbilitySplash(user)
  }
)

BattleHandlers::UserAbilityEndOfMove.add(:GENERATIONAL,
  proc { |ability,user,targets,move,battle|
    numFainted = 0
    targets.each { |b| numFainted += 1 if b.damageState.fainted }
    next if numFainted==0
    user.effects[PBEffects::HyperBeam] = 0
  }
)

BattleHandlers::UserAbilityEndOfMove.copy(:GENERATIONAL, :GENERATIONALPLUS)

BattleHandlers::UserAbilityEndOfMove.add(:EARTHEATERPLUS,
  proc { |ability,user,targets,move,battle|
    next if battle.pbAllFainted?(user.idxOpposingSide)
    next if !move.calcType == :GROUND
    totalDamage = 0
    targets.each { |b| totalDamage += b.damageState.totalHPLost }
    if totalDamage > 0
      battle.pbShowAbilitySplash(user)
      user.pbRecoverHP(totalDamage/4)
      battle.pbDisplay(_INTL("{1}'s HP was restored.",user.pbThis))
      battle.pbHideAbilitySplash(user)
    end
  }
)

BattleHandlers::UserAbilityEndOfMove.add(:TIMEFLOWSOVERHISUI,
  proc { |ability,user,targets,move,battle|
    next if !move.zMove?
    pbBattleWeatherAbility(:Sun, user, battle)
  }
)

BattleHandlers::UserAbilityEndOfMove.add(:PINHITTER,
  proc { |ability,user,targets,move,battle|
    next if user.fainted? || numHits==0
    next if !battle.pbCanChooseNonActive?(user.index)
    battle.pbPursuit(user.index)
    next if user.fainted?
    newPkmn = battle.pbGetReplacementPokemonIndex(user.index)   # Owner chooses
    next if newPkmn<0
    battle.pbRecallAndReplace(user.index, newPkmn, false, :PINHITTER)
    battle.pbClearChoice(user.index)   # Replacement Pokémon does nothing this round
    battle.moldBreaker = false
    user.pbEffectsOnSwitchIn(true)
  }
)



#===============================================================================
# TargetAbilityAfterMoveUse handlers
#===============================================================================

BattleHandlers::TargetAbilityAfterMoveUse.add(:BERSERK,
  proc { |ability,target,user,move,switched,battle|
    next if !move.damagingMove?
    next if target.damageState.initialHP<target.adjustedTotalhp/2 || target.hp>=target.adjustedTotalhp/2
    next if !target.pbCanRaiseStatStage?(:SPECIAL_ATTACK,target)
    target.pbRaiseStatStageByAbility(:SPECIAL_ATTACK,1,target,true,GameData::Ability.get(ability).name)
  }
)

BattleHandlers::TargetAbilityAfterMoveUse.add(:BERSERKPLUS,
  proc { |ability,target,user,move,switched,battle|
    next if !move.damagingMove?
    next if target.damageState.initialHP<target.adjustedTotalhp/2 || target.hp>=target.adjustedTotalhp/2
    next if !target.pbCanRaiseStatStage?(:SPECIAL_ATTACK,target) && !target.pbCanRaiseStatStage?(:ATTACK,target) && !target.pbCanRaiseStatStage?(:SPEED,target)
    battle.pbShowAbilitySplash(target)
    target.pbRaiseStatStageByAbility(:ATTACK,1,target,false,GameData::Ability.get(ability).real_name)
    target.pbRaiseStatStageByAbility(:SPECIAL_ATTACK,1,target,false,GameData::Ability.get(ability).real_name)
    target.pbRaiseStatStageByAbility(:SPEED,1,target,false,GameData::Ability.get(ability).real_name)
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityAfterMoveUse.add(:VOIDSHADOWS,
  proc { |ability,target,user,move,switched,battle|
    next if !move.damagingMove?
    next if target.fainted?
    next if target.damageState.initialHP < target.hp + (target.totalhp / 3.0)
    next if battle.hasSubstitute(target)
    subLife = user.totalhp / 4
    subLife = 1 if subLife < 1
    user.effects[PBEffects::Trapping] = 0
    user.effects[PBEffects::TrappingMove] = nil
    user.effects[PBEffects::VoidShadow] = subLife
    battle.pbDisplay(_INTL("{1} put in a void shadow!", user.pbThis))
    battle.scene.pbChangePokemon(user,Pokemon.new(:PLACEHOLDER3, 1))

  }
)

BattleHandlers::TargetAbilityAfterMoveUse.add(:COLORCHANGE,
  proc { |ability,target,user,move,switched,battle|
    next if target.damageState.calcDamage==0 || target.damageState.substitute
    next if !move.calcType || GameData::Type.get(move.calcType).pseudo_type
    next if target.pbHasType?(move.calcType) && !target.pbHasOtherType?(move.calcType)
    typeName = GameData::Type.get(move.calcType).name
    battle.pbShowAbilitySplash(target)
    target.pbChangeTypes(move.calcType)
    battle.pbDisplay(_INTL("{1}'s {2} made it the {3} type!",target.pbThis,
       target.abilityName,typeName))
    battle.pbHideAbilitySplash(target)
  }
)

BattleHandlers::TargetAbilityAfterMoveUse.add(:PICKPOCKET,
  proc { |ability,target,user,move,switched,battle|
    # NOTE: According to Bulbapedia, this can still trigger to steal the user's
    #       item even if it was switched out by a Red Card. This doesn't make
    #       sense, so this code doesn't do it.
    next if battle.wildBattle? && target.opposes?
    next if !move.contactMove?
    next if switched.include?(user.index)
    next if battle.hasSubstitute(user) || target.damageState.substitute
    next if target.item || !user.item
    next if user.unlosableItem?(user.item) || target.unlosableItem?(user.item)
    battle.pbShowAbilitySplash(target)
    if user.hasActiveAbility?([:STICKYHOLD, :EONBOOST])
      battle.pbShowAbilitySplash(user) if target.opposes?(user)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s item cannot be stolen!",user.pbThis))
      end
      battle.pbHideAbilitySplash(user) if target.opposes?(user)
      battle.pbHideAbilitySplash(target)
      next
    end
    target.item = user.item
    user.item = nil
    user.effects[PBEffects::Unburden] = true
    if battle.wildBattle? && !target.initialItem && user.initialItem==target.item
      target.setInitialItem(target.item)
      user.setInitialItem(nil)
    end
    battle.pbDisplay(_INTL("{1} pickpocketed {2}'s {3}!",target.pbThis,
       user.pbThis(true),target.itemName))
    battle.pbHideAbilitySplash(target)
    target.pbHeldItemTriggerCheck
  }
)

#===============================================================================
# EORWeatherAbility handlers
#===============================================================================

BattleHandlers::EORWeatherAbility.add(:DRYSKIN,
  proc { |ability,battler,weather,battle|
    case weather
    when :Sun, :HarshSun
      battle.pbShowAbilitySplash(battler)
      battle.scene.pbDamageAnimation(battler)
      battler.pbReduceHP(battler.totalhp/8,false)
      battle.pbDisplay(_INTL("{1} was hurt by the sunlight!",battler.pbThis))
      battle.pbHideAbilitySplash(battler)
      battler.pbItemHPHealCheck
    when :Rain, :HeavyRain
      next if !battler.canHeal?
      battle.pbShowAbilitySplash(battler)
      battler.pbRecoverHP(battler.totalhp/8)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
      else
        battle.pbDisplay(_INTL("{1}'s {2} restored its HP.",battler.pbThis,battler.abilityName))
      end
      battle.pbHideAbilitySplash(battler)
    end
  }
)

BattleHandlers::EORWeatherAbility.add(:DRYSKINPLUS,
  proc { |ability,battler,weather,battle|
    if [:Rain, :HeavyRain].include?(weather)
      next if !battler.canHeal?
      battle.pbShowAbilitySplash(battler)
      battler.pbRecoverHP(battler.totalhp/8)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
      else
        battle.pbDisplay(_INTL("{1}'s {2} restored its HP.",battler.pbThis,battler.abilityName))
      end
      battle.pbHideAbilitySplash(battler)
    end
  }
)

BattleHandlers::EORWeatherAbility.add(:ICEBODY,
  proc { |ability,battler,weather,battle|
    next unless (weather == :Hail || weather == :Snow)
    next if !battler.canHeal?
    battle.pbShowAbilitySplash(battler)
    battler.pbRecoverHP(battler.totalhp/16)
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1}'s {2} restored its HP.",battler.pbThis,battler.abilityName))
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::EORWeatherAbility.add(:RAINDISH,
  proc { |ability,battler,weather,battle|
    next unless [:Rain, :HeavyRain].include?(weather)
    next if !battler.canHeal?
    battle.pbShowAbilitySplash(battler)
    battler.pbRecoverHP(battler.totalhp/16)
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1}'s {2} restored its HP.",battler.pbThis,battler.abilityName))
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::EORWeatherAbility.copy(:RAINDISH,:STORMWINDS)

BattleHandlers::EORWeatherAbility.add(:SOLARPOWER,
  proc { |ability,battler,weather,battle|
    next unless [:Sun, :HarshSun].include?(weather)
    battle.pbShowAbilitySplash(battler)
    battle.scene.pbDamageAnimation(battler)
    battler.pbReduceHP(battler.totalhp/8,false)
    battle.pbDisplay(_INTL("{1} was hurt by the sunlight!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
    battler.pbItemHPHealCheck
  }
)

BattleHandlers::EORWeatherAbility.add(:DARKMATTER,
  proc { |ability,battler,weather,battle|
    next unless [:ShadowSky].include?(weather)
    next if !battler.canHeal?
    battle.pbShowAbilitySplash(battler)
    battler.pbRecoverHP(battler.totalhp/16)
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1}'s {2} restored its HP.",battler.pbThis,battler.abilityName))
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::EORWeatherAbility.add(:SHADOWDISH,
  proc { |ability,battler,weather,battle|
    next unless [:ShadowSky].include?(weather)
    next if !battler.canHeal?
    battle.pbShowAbilitySplash(battler)
    battle.eachOtherSideBattler(battler.index) do |b|
      next if !b.takesIndirectDamage?
      oldHP = b.hp
      battle.pbCommonAnimation("LeechSeed",battler,b)
      battler.pbRecoverHP(b.pbReduceHP(b.totalhp/16))
      b.pbItemHPHealCheck
      b.pbAbilitiesOnDamageTaken(oldHP)
      b.pbFaint if b.fainted?
    end
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1}'s {2} restored its HP.",battler.pbThis,battler.abilityName))
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::EORWeatherAbility.add(:ANTHOCYANIDIN,
  proc { |ability,battler,weather,battle|
    next unless [:ShadowSky].include?(weather) || battle.field.terrain == :Shadow
    next if !battler.canHeal?
    battle.pbShowAbilitySplash(battler)
    battler.pbRecoverHP(battler.totalhp/16)
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1}'s {2} restored its HP.",battler.pbThis,battler.abilityName))
    end
    battle.pbHideAbilitySplash(battler)
  }
)

#===============================================================================
# EORHealingAbility handlers
#===============================================================================

BattleHandlers::EORHealingAbility.add(:HEALER,
  proc { |ability,battler,battle|
    next unless battle.pbRandom(100, battler)<30
    battler.eachAlly do |b|
      next if b.status == :NONE
      battle.pbShowAbilitySplash(battler)
      oldStatus = b.status
      b.pbCureStatus(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      battle.pbHideAbilitySplash(battler)
    end
  }
)

BattleHandlers::EORHealingAbility.add(:HYDRATION,
  proc { |ability,battler,battle|
    next if battler.status == :NONE
    next if ![:Rain, :HeavyRain].include?(battle.pbWeather)
    battle.pbShowAbilitySplash(battler)
    oldStatus = battler.status
    battler.pbCureStatus(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::EORHealingAbility.copy(:HYDRATION,:STORMWINDS)

BattleHandlers::EORHealingAbility.add(:SHEDSKIN,
  proc { |ability,battler,battle|
    next if battler.status == :NONE
    next unless battle.pbRandom(100, battler)<30
    battle.pbShowAbilitySplash(battler)
    oldStatus = battler.status
    battler.pbCureStatus(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::EORHealingAbility.copy(:SHEDSKIN, :VOIDSHADOWS)

BattleHandlers::EORHealingAbility.add(:SHADOWSIPHON,
  proc { |ability,battler,weather,battle|
    next unless battler.lastAttackTurn == battle.turnCount
    next if !battler.canHeal?
    battle.pbShowAbilitySplash(battler)
    battler.pbRecoverHP(battler.totalhp/10)
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1}'s {2} restored its HP.",battler.pbThis,battler.abilityName))
    end
    battle.pbHideAbilitySplash(battler)
  }
)


#===============================================================================
# EOREffectAbility handlers
#===============================================================================

BattleHandlers::EOREffectAbility.add(:BADDREAMS,
  proc { |ability,battler,battle|
    battle.eachOtherSideBattler(battler.index) do |b|
      next if !b.near?(battler) || !b.asleep?
      battle.pbShowAbilitySplash(battler)
      next if !b.takesIndirectDamage?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      oldHP = b.hp
      b.pbReduceHP(b.totalhp/8)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} is tormented!",b.pbThis))
      else
        battle.pbDisplay(_INTL("{1} is tormented by {2}'s {3}!",b.pbThis,
           battler.pbThis(true),battler.abilityName))
      end
      battle.pbHideAbilitySplash(battler)
      b.pbItemHPHealCheck
      b.pbAbilitiesOnDamageTaken(oldHP)
      b.pbFaint if b.fainted?
    end
  }
)

BattleHandlers::EOREffectAbility.add(:BADDREAMSPLUS,
  proc { |ability,battler,battle|
    battle.eachOtherSideBattler(battler.index) do |b|
      next if !b.near?(battler) || !b.asleep?
      battle.pbShowAbilitySplash(battler)
      if !b.effects[PBEffects::LeechSeed]
        b.effects[PBEffects::LeechSeed] = battler.index
        battle.pbDisplay(_INTL("{1} was seeded!",b.pbThis))
      end
      next if !b.takesIndirectDamage?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
      oldHP = b.hp
      b.pbReduceHP(b.totalhp/8)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} is tormented!",b.pbThis))
      else
        battle.pbDisplay(_INTL("{1} is tormented by {2}'s {3}!",b.pbThis,
           battler.pbThis(true),battler.abilityName))
      end
      battle.pbHideAbilitySplash(battler)
      b.pbItemHPHealCheck
      b.pbAbilitiesOnDamageTaken(oldHP)
      b.pbFaint if b.fainted?
    end
  }
)

BattleHandlers::EOREffectAbility.add(:MOODY,
  proc { |ability,battler,battle|
    randomUp = []
    randomDown = []
    GameData::Stat.each_battle do |s|
      randomUp.push(s.id) if battler.pbCanRaiseStatStage?(s.id, battler)
      randomDown.push(s.id) if battler.pbCanLowerStatStage?(s.id, battler)
    end
    next if randomUp.length==0 && randomDown.length==0
    battle.pbShowAbilitySplash(battler)
    if randomUp.length>0
      r = battle.pbRandom(randomUp.length)
      battler.pbRaiseStatStageByAbility(randomUp[r],2,battler,false,GameData::Ability.get(ability).name)
      randomDown.delete(randomUp[r])
    end
    if randomDown.length>0
      r = battle.pbRandom(randomDown.length)
      battler.pbLowerStatStageByAbility(randomDown[r],1,battler,false,false,GameData::Ability.get(ability).name)
    end
    battle.pbHideAbilitySplash(battler)
    battler.pbItemStatRestoreCheck if randomDown.length>0
  }
)

BattleHandlers::EOREffectAbility.add(:SPEEDBOOST,
  proc { |ability,battler,battle|
    # A Pokémon's turnCount is 0 if it became active after the beginning of a
    # round
    if battler.turnCount>0 && battler.pbCanRaiseStatStage?(:SPEED,battler)
      ability_name = GameData::Ability.get(ability).name
      battler.pbRaiseStatStageByAbility(:SPEED,1,battler,true,ability_name)
    end
  }
)

BattleHandlers::EOREffectAbility.copy(:SPEEDBOOST, :EONBOOST)

BattleHandlers::EOREffectAbility.add(:MARTINETE,
  proc { |ability,battler,battle|
    if battler.pbCanRaiseStatStage?(:SPECIAL_DEFENSE,battler)
      battle.pbShowAbilitySplash(battler)
      ability_name = GameData::Ability.get(ability).name
      battler.pbLowerStatStage(:DEFENSE,1,battler)
      battler.pbRaiseStatStage(:SPECIAL_DEFENSE,1,battler)
      battle.pbHideAbilitySplash(battler)
    end
  }
)

BattleHandlers::EOREffectAbility.add(:WIRED,
  proc { |ability,battler,battle|
    # A Pokémon's turnCount is 0 if it became active after the beginning of a
    # round
    if battler.turnCount>0 && battler.turnCount % 2 == 0
      battler.eachAlly do |b|
        next if battle.hasSubstitute(b)
        subLife = b.totalhp / 8
        subLife = 1 if subLife < 1
        b.effects[PBEffects::Trapping] = 0
        b.effects[PBEffects::TrappingMove] = nil
        b.effects[PBEffects::RedstoneCube] = subLife
        battle.pbDisplay(_INTL("{1} put in a redstone cube for {2}!", battler.pbThis, b.pbThis))
        battle.scene.pbChangePokemon(b,Pokemon.new(:PLACEHOLDER2, 1))
      end
      next if battle.hasSubstitute(battler)
      subLife = battler.totalhp / 4
      subLife = 1 if subLife < 1
      battler.effects[PBEffects::Trapping] = 0
      battler.effects[PBEffects::TrappingMove] = nil
      battler.effects[PBEffects::RedstoneCube] = subLife
      battle.pbDisplay(_INTL("{1} put in a redstone cube!", battler.pbThis))
      battle.scene.pbChangePokemon(battler,Pokemon.new(:PLACEHOLDER2, 1))
    end
  }
)

BattleHandlers::EOREffectAbility.add(:BREAKTHESEAL,
  proc { |ability,battler,battle|
    next if battler.turnCount == 0
    next unless battler.species == :THEFORBIDDENONE
    battle.pbShowAbilitySplash(battler)
    battler.pokemon.battlevariables[:breaktheseal] -= 1
    if battler.pokemon.battlevariables[:breaktheseal] > 0
      if battler.pokemon.battlevariables[:breaktheseal] == 1
        battle.pbDisplay("#{battler.pokemon.battlevariables[:breaktheseal]} turn left.")
      else
        battle.pbDisplay("#{battler.pokemon.battlevariables[:breaktheseal]} turns left.")
      end
      battle.pbHideAbilitySplash(battler)
      next
    end
    battle.pbCommonAnimation("PrimalExodia",battler)
    battleTransForm(battler, :EXODIAINCARNATE)
    battle.pbCommonAnimation("PrimalExodia2",battler)
    battle.pbDisplay("The seal has been broken!")
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::EOREffectAbility.add(:OBLITERATE,
  proc { |ability,battler,battle|
    next if battler.turnCount == 0
    battle.pbShowAbilitySplash(battler)
    battle.battlers.each do |b|
      next if battler == b
      next if !(b.pbCanLowerStatStage?(:DEFENSE, battler) || b.pbCanLowerStatStage?(:SPECIAL_DEFENSE, battler))
      b.pbLowerStatStageByAbility(:DEFENSE, 1, battler,false,false,GameData::Ability.get(ability).name)
      b.pbLowerStatStageByAbility(:SPECIAL_DEFENSE, 1, battler,false,false,GameData::Ability.get(ability).name)
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::EOREffectAbility.add(:HAZING,
  proc { |ability,battler,battle|
    next if battler.turnCount == 0
    battle.pbShowAbilitySplash(battler)
    oldLastRoundMoved = battler.lastRoundMoved
    battler.pbUseMoveSimple(:KNIFE)
    battler.lastRoundMoved = oldLastRoundMoved
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::EOREffectAbility.add(:SHADOWTRIAD,
  proc { |ability,battler,battle|
    next if battler.turnCount == 0
    opponentattackdelta = 0
    battler.eachOpposing do |opponent|
      opponentattackdelta += opponent.attack
      opponentattackdelta -= opponent.spatk
    end
    prioritylist = [:SHADOWHITMONCHAN, :SHADOWHITMONTOP, :SHADOWHITMONLEE]
    prioritylist = [:SHADOWHITMONTOP, :SHADOWHITMONCHAN, :SHADOWHITMONLEE] if opponentattackdelta > 0
    prioritylist = [:SHADOWHITMONLEE, :SHADOWHITMONCHAN, :SHADOWHITMONTOP] if opponentattackdelta < 0
    newPkmn = nil
    prioritylist.each do |priority|
      @battle.eachInTeamFromBattlerIndex(battler.index) do |pkmn,i|
        next if !pkmn.species == priority
        newPkmn = i
        break
      end
      break if !newPkmn.nil?
    end
    next if newPkmn<0
    battle.pbRecallAndReplace(battler.index, newPkmn, true)
    battler.pbEffectsOnSwitchIn(true)
  }
)


#===============================================================================
# EORGainItemAbility handlers
#===============================================================================

BattleHandlers::EORGainItemAbility.add(:HARVEST,
  proc { |ability,battler,battle|
    next if battler.item
    next if !battler.recycleItem || !GameData::Item.get(battler.recycleItem).is_berry?
    if ![:Sun, :HarshSun].include?(battle.pbWeather)
      next unless battle.pbRandom(100, battler)<50
    end
    battle.pbShowAbilitySplash(battler)
    battler.item = battler.recycleItem
    battler.setRecycleItem(nil)
    battler.setInitialItem(battler.item) if !battler.initialItem
    battle.pbDisplay(_INTL("{1} harvested one {2}!",battler.pbThis,battler.itemName))
    battle.pbHideAbilitySplash(battler)
    battler.pbHeldItemTriggerCheck
  }
)

BattleHandlers::EORGainItemAbility.add(:PICKUP,
  proc { |ability,battler,battle|
    next if battler.item
    foundItem = nil; fromBattler = nil; use = 0
    battle.eachBattler do |b|
      next if b.index==battler.index
      next if b.effects[PBEffects::PickupUse]<=use
      foundItem   = b.effects[PBEffects::PickupItem]
      fromBattler = b
      use         = b.effects[PBEffects::PickupUse]
    end
    next if !foundItem
    battle.pbShowAbilitySplash(battler)
    battler.item = foundItem
    fromBattler.effects[PBEffects::PickupItem] = nil
    fromBattler.effects[PBEffects::PickupUse]  = 0
    fromBattler.setRecycleItem(nil) if fromBattler.recycleItem==foundItem
    if battle.wildBattle? && !battler.initialItem && fromBattler.initialItem==foundItem
      battler.setInitialItem(foundItem)
      fromBattler.setInitialItem(nil)
    end
    battle.pbDisplay(_INTL("{1} found one {2}!",battler.pbThis,battler.itemName))
    battle.pbHideAbilitySplash(battler)
    battler.pbHeldItemTriggerCheck
  }
)

#===============================================================================
# CertainSwitchingUserAbility handlers
#===============================================================================

BattleHandlers::CertainSwitchingUserAbility.add(:EONBOOST,
  proc { |ability,battler,battle|
    next true
  }
)

BattleHandlers::CertainSwitchingUserAbility.add(:RUNAWAY,
  proc { |ability,battler,battle|
    next true
  }
)

#===============================================================================
# TrappingTargetAbility handlers
#===============================================================================

BattleHandlers::TrappingTargetAbility.add(:ARENATRAP,
  proc { |ability,bearer,switcher,battle|
    next true if !switcher.airborne?
  }
)

BattleHandlers::TrappingTargetAbility.add(:MAGNETPULL,
  proc { |ability,bearer,switcher,battle|
    next true if switcher.pbHasType?(:STEEL)
  }
)

BattleHandlers::TrappingTargetAbility.add(:BECKON,
  proc { |ability,bearer,switcher,battle|
    next true if switcher.pbHasType?(:DARK)
  }
)

BattleHandlers::TrappingTargetAbility.add(:SHADOWTAG,
  proc { |ability,bearer,switcher,battle|
    next true if !switcher.hasActiveAbility?(:SHADOWTAG)
  }
)

BattleHandlers::TrappingTargetAbility.copy(:SHADOWTAG, :SCULK, :PIXELTAG)

#===============================================================================
# AbilityOnSwitchIn handlers
#===============================================================================


BattleHandlers::AbilityOnSwitchIn.add(:ANGERPOINTPLUS,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.eachOtherSideBattler(battler.index) do |b|
      next if !b.near?(battler)
      b.effects[PBEffects::FocusEnergy] += 1
      battle.pbDisplay(_INTL("{1}'s critical rate increased!",b.pbThis))
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:DEATH,
  proc { |ability,battler,battle|
    battler.hp = 0
    battler.pbFaint(false)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:WONDERGUARD,
  proc { |ability,battler,battle|
    if battler.hasActiveAbility?([:STURDY, :SHELLARMORPLUS, :FEAR, :STOPRIGHTTHERE]) && $PokemonSystem.aicontrolplayer == 1
      battler.hp = 0
      battle.pbDisplayBrief(_INTL("{1} fainted by Intentional Game Design!",battler.pbThis))
      battler.pbFaint(false)
    end
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:WONDERTRADE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    gainedability = :WONDERGUARD
    if battler.pbOwnedByPlayer? || battler.getAllAbilities.include?(gainedability)
      ability_keys = GameData::Ability::DATA.keys
      10000.times do
        ability_id = ability_keys.sample
        next if battler.ungainableAbility?(ability_id)
        next if battler.getAllAbilities.include?(ability_id)
        gainedability = ability_id
        break
      end
    end
    battle.pbDisplay(_INTL("{1} traded its ability for {2}!",battler.pbThis, GameData::Ability.get(gainedability).name))
    battler.extraabilities.push(gainedability)
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:LEGENDARYPRESSURE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is emanating a Legendary pressure!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:MYTHICALPRESSURE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is emanating a Mythical pressure!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:MYTHICALPRESSURE, :FORCEDDEVOLUTIONPLUS)

BattleHandlers::AbilityOnSwitchIn.add(:AIRLOCK,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    if !PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("{1} has {2}!",battler.pbThis,battler.abilityName))
    end
    battle.pbDisplay(_INTL("The effects of the weather disappeared."))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:AIRLOCK,:CLOUDNINE,:THEMOON)

BattleHandlers::AbilityOnSwitchIn.add(:ANTICIPATION,
  proc { |ability,battler,battle|
    next if !battler.pbOwnedByPlayer?
    battlerTypes = battler.pbTypes(true)
    type1 = battlerTypes[0]
    type2 = battlerTypes[1] || type1
    type3 = battlerTypes[2] || type2
    found = false
    battle.eachOtherSideBattler(battler.index) do |b|
      b.eachMove do |m|
        next if m.statusMove?
        if type1
          moveType = m.type
          if m.function == "090"   # Hidden Power
            moveType = pbHiddenPower(b.pokemon)[0]
          end
          eff = Effectiveness.calculate(moveType,type1,type2,type3)
          next if Effectiveness.ineffective?(eff)
          next if !Effectiveness.super_effective?(eff) && m.function != "070"   # OHKO
        else
          next if m.function != "070"   # OHKO
        end
        found = true
        break
      end
      break if found
    end
    if found
      battle.pbShowAbilitySplash(battler)
      battle.pbDisplay(_INTL("{1} shuddered with anticipation!",battler.pbThis))
      battle.pbHideAbilitySplash(battler)
    end
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:ANTICIPATION,:ANTICIPATIONPLUS)

BattleHandlers::AbilityOnSwitchIn.add(:AURABREAK,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} reversed all other Pokémon's auras!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:COMATOSE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is drowsing!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:DARKAURA,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is radiating a dark aura!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:DAUNTLESSSHIELD,
  proc { |ability,battler,battle|
    next if battler.pokemon.battlevariables[:dauntlessshield]
    battler.pbRaiseStatStageByAbility(:DEFENSE,1,battler,true,GameData::Ability.get(ability).real_name)
    battler.pokemon.battlevariables[:dauntlessshield] = true
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:DAUNTLESSSHIELDPLUS,
  proc { |ability,battler,battle|
    battler.pbRaiseStatStageByAbility(:DEFENSE,1,battler,true,GameData::Ability.get(ability).real_name)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:INTREPIDSWORD,
  proc { |ability,battler,battle|
    next if battler.pokemon.battlevariables[:intrepidsword]
    battler.pbRaiseStatStageByAbility(:ATTACK,1,battler,true,GameData::Ability.get(ability).real_name)
    battler.pokemon.battlevariables[:intrepidsword] = true
  }
)


BattleHandlers::AbilityOnSwitchIn.add(:LEAFSFULLONEFFORT,
  proc { |ability,battler,battle|
    next if battler.pokemon.battlevariables[:leafsfulloneffort]
    battle.pbShowAbilitySplash(battler)
    battle.eachSameSideBattler(battler) do |b|
      b.pbRaiseStatStage(:ATTACK,1,battler)
      b.pbRaiseStatStage(:DEFENSE,1,battler)
      b.pbRaiseStatStage(:SPECIAL_ATTACK,1,battler)
      b.pbRaiseStatStage(:SPECIAL_DEFENSE,1,battler)
      b.pbRaiseStatStage(:SPEED,1,battler)
      b.pbRaiseStatStage(:ACCURACY,1,battler)
      b.pbRaiseStatStage(:EVASION,1,battler)
    end
    battle.pbHideAbilitySplash(battler)
    battler.pokemon.battlevariables[:leafsfulloneffort] = true
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:DELTASTREAM,
  proc { |ability,battler,battle|
    pbBattleWeatherAbility(:StrongWinds, battler, battle, true, false)
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:DELTASTREAM, :EONBOOST)

BattleHandlers::AbilityOnSwitchIn.add(:DESOLATELAND,
  proc { |ability,battler,battle|
    pbBattleWeatherAbility(:HarshSun, battler, battle, true, false)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:DESOLATELANDPLUS,
  proc { |ability,battler,battle|
    pbBattleWeatherAbility(:HarshSun, battler, battle, true)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:LIVIDOUTRAGESMASHER,
  proc { |ability,battler,battle|
    pbBattleWeatherAbility(:IntenseSand, battler, battle, true, false)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:DOWNLOAD,
  proc { |ability,battler,battle|
    oDef = oSpDef = 0
    battle.eachOtherSideBattler(battler.index) do |b|
      oDef   += b.defense
      oSpDef += b.spdef
    end
    stat = (oDef<oSpDef) ? :ATTACK : :SPECIAL_ATTACK
    battler.pbRaiseStatStageByAbility(stat,1,battler,true,GameData::Ability.get(ability).name)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:DOWNLOADPLUS,
  proc { |ability,battler,battle|
    oDef = oSpDef = 0
    oAtk = oSpAtk = 0
    battle.eachOtherSideBattler(battler.index) do |b|
      oDef   += b.defense
      oSpDef += b.spdef
      oAtk   += b.attack
      oSpAtk += b.spatk
    end
    battle.pbShowAbilitySplash(battler)
    stat = (oDef<oSpDef) ? :ATTACK : :SPECIAL_ATTACK
    battler.pbRaiseStatStageByAbility(stat,1,battler,false,GameData::Ability.get(ability).real_name)
    stat = (oAtk<oSpAtk) ? :DEFENSE : :SPECIAL_DEFENSE
    battler.pbRaiseStatStageByAbility(stat,1,battler,false,GameData::Ability.get(ability).real_name)
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:DRIZZLE,
  proc { |ability,battler,battle|
    pbBattleWeatherAbility(:Rain, battler, battle)
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:DRIZZLE, :DAMPPLUS)

BattleHandlers::AbilityOnSwitchIn.add(:DRIZZLEPLUS,
  proc { |ability,battler,battle|
    pbBattleWeatherAbility(:Rain, battler, battle, false, false)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:DROUGHT,
  proc { |ability,battler,battle|
    pbBattleWeatherAbility(:Sun, battler, battle)
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:DROUGHT,:ORICHALCUMPULSE)

BattleHandlers::AbilityOnSwitchIn.add(:DROUGHTPLUS,
  proc { |ability,battler,battle|
    pbBattleWeatherAbility(:Sun, battler, battle, false, false)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:CITADARKSTORM,
  proc { |ability,battler,battle|
    pbBattleWeatherAbility(:ShadowSky, battler, battle)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:SHADOWSCREEN,
  proc { |ability,battler,battle|
    battle.applyEffect(user, user.pbOwnSide, :Shadowveil, 5)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:DARKCOLOSSEUM,
  proc { |ability,battler,battle|
    next if battle.field.terrain == :Shadow
    battle.pbShowAbilitySplash(battler)
    battle.pbStartTerrain(battler, :Shadow)
    # NOTE: The ability splash is hidden again in def pbStartTerrain.
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:TIMEFLOWSOVERHISUI,
  proc { |ability,battler,battle|
    next if [:Sun, :HarshSun].include?(battle.pbWeather)
    next if battler.pokemon.battlevariables[:timeflowsoverhisui]
    pbBattleWeatherAbility(:Sun, battler, battle)
    battler.pokemon.battlevariables[:timeflowsoverhisui] = true
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:ELECTRICSURGE,
  proc { |ability,battler,battle|
    next if battle.field.terrain == :Electric
    battle.pbShowAbilitySplash(battler)
    battle.pbStartTerrain(battler, :Electric)
    # NOTE: The ability splash is hidden again in def pbStartTerrain.
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:ELECTRICSURGE, :HADRONENGINE)

BattleHandlers::AbilityOnSwitchIn.add(:EON,
  proc { |ability,battler,battle|
    if [:LATIAS, :LATIOS, :B378H379, :B379H378].include?(battler.pokemon.species)
      battle.pbShowAbilitySplash(battler)
      battler.pokemon.setOriginalForm
      battle.pbMegaEvolve(battler.index, true)
      battle.pbHideAbilitySplash(battler)
    end
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:TERASHIFT,
  proc { |ability,battler,battle|
    return if ![:OGERPON, :OGERPONWELLSPRING, :OGERPONHEARTHFLAME, :OGERPONCORNERSTONE].include?(battler.pokemon.species)
    battle.pbShowAbilitySplash(battler)
    battler.pokemon.setOriginalForm
    case battler.pokemon.species
    when :OGERPON
      battler.pokemon.tera = :GRASS
    when :OGERPONWELLSPRING
      battler.pokemon.tera = :WATER
    when :OGERPONHEARTHFLAME
      battler.pokemon.tera = :FIRE
    when :OGERPONCORNERSTONE
      battler.pokemon.tera = :ROCK
    end
    haslegendarypressure = (battler.ability == :LEGENDARYPRESSURE)
    battle.pbTerastallize(battler.index)
    battler.ability = :LEGENDARYPRESSURE if haslegendarypressure
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:RKSSYSTEM,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    teratype = pbHiddenPower(battler,battler.pokemon.hiddenPowerType)[0]
    platetype = Kernel.getPlateType(battler.item)
    teratype = platetype if platetype != -1
    battler.pokemon.unteraTypes = battler.pbTypes
    battler.effects[PBEffects::RKSSystem] = teratype
    battle.pbDisplay("#{battler.pbThis}'s RKS System engaged a stellar #{GameData::Type.get(teratype).name} energy!")
    battle.pbCommonAnimation("MegaEvolution2",battler)
    battle.pbDisplay(_INTL("{1} has Terastallized into the {2}-Type!",battler.pbThis, GameData::Type.get(teratype).name))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:EMBODYASPECT,
  proc { |ability,battler,battle|
    next unless battler.hasActiveItem?([:WELLSPRINGMASK, :HEARTHFLAMEMASK, :CORNERSTONEMASK]) || [:OGERPONGRASS, :OGERPONWELLSPRINGWATER, :OGERPONHEARTHFLAMEFIRE, :OGERPONCORNERSTONEROCK].include?(battler.pokemon.species)
    if battler.pokemon.species == :OGERPONGRASS
      battler.pbRaiseStatStageByAbility(:SPEED,1,battler,true,GameData::Ability.get(ability).real_name)
    end
    if battler.hasActiveItem?(:WELLSPRINGMASK) || battler.pokemon.species == :OGERPONWELLSPRINGWATER
      battler.pbRaiseStatStageByAbility(:SPECIAL_DEFENSE,1,battler,true,GameData::Ability.get(ability).real_name)
    end
    if battler.hasActiveItem?(:HEARTHFLAMEMASK) || battler.pokemon.species == :OGERPONHEARTHFLAMEFIRE
      battler.pbRaiseStatStageByAbility(:ATTACK,1,battler,true,GameData::Ability.get(ability).real_name)
    end
    if battler.hasActiveItem?(:CORNERSTONEMASK) || battler.pokemon.species == :OGERPONCORNERSTONEROCK
      battler.pbRaiseStatStageByAbility(:DEFENSE,1,battler,true,GameData::Ability.get(ability).real_name)
    end
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:FAIRYAURA,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is radiating a fairy aura!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:FAIRYAURA, :FAIRYAURAPLUS, :LEVITATIONAURA)

BattleHandlers::AbilityOnSwitchIn.add(:FOREWARN,
  proc { |ability,battler,battle|
    next if !battler.pbOwnedByPlayer?
    highestPower = 0
    forewarnMoves = []
    battle.eachOtherSideBattler(battler.index) do |b|
      b.eachMove do |m|
        power = m.baseDamage
        power = 160 if ["070"].include?(m.function)    # OHKO
        power = 150 if ["08B"].include?(m.function)    # Eruption
        # Counter, Mirror Coat, Metal Burst
        power = 120 if ["071","072","073"].include?(m.function)
        # Sonic Boom, Dragon Rage, Night Shade, Endeavor, Psywave,
        # Return, Frustration, Crush Grip, Gyro Ball, Hidden Power,
        # Natural Gift, Trump Card, Flail, Grass Knot
        power = 80 if ["06A","06B","06D","06E","06F",
                       "089","08A","08C","08D","090",
                       "096","097","098","09A"].include?(m.function)
        next if power<highestPower
        forewarnMoves = [] if power>highestPower
        forewarnMoves.push(m.name)
        highestPower = power
      end
    end
    if forewarnMoves.length>0
      battle.pbShowAbilitySplash(battler)
      forewarnMoveName = forewarnMoves[battle.pbRandom(forewarnMoves.length)]
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} was alerted to {2}!",
          battler.pbThis, forewarnMoveName))
      else
        battle.pbDisplay(_INTL("{1}'s Forewarn alerted it to {2}!",
          battler.pbThis, forewarnMoveName))
      end
      battle.pbHideAbilitySplash(battler)
    end
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:FOREWARNPLUS,
  proc { |ability,battler,battle|
    next if !battler.pbOwnedByPlayer?
    highestPower = 0
    forewarnMoves = []
    battle.eachOtherSideBattler(battler.index) do |b|
      b.eachMove do |m|
        power = m.baseDamage
        power = 160 if ["070"].include?(m.function)    # OHKO
        power = 150 if ["08B"].include?(m.function)    # Eruption
        # Counter, Mirror Coat, Metal Burst
        power = 120 if ["071","072","073"].include?(m.function)
        # Sonic Boom, Dragon Rage, Night Shade, Endeavor, Psywave,
        # Return, Frustration, Crush Grip, Gyro Ball, Hidden Power,
        # Natural Gift, Trump Card, Flail, Grass Knot
        power = 80 if ["06A","06B","06D","06E","06F",
                       "089","08A","08C","08D","090",
                       "096","097","098","09A"].include?(m.function)
        next if power<highestPower
        forewarnMoves = [] if power>highestPower
        forewarnMoves.push(m.name)
        highestPower = power
      end
    end
    battle.pbShowAbilitySplash(battler)
    if forewarnMoves.length>0
      forewarnMoveName = forewarnMoves[battle.pbRandom(forewarnMoves.length)]
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} was alerted to {2}!",
          battler.pbThis, forewarnMoveName))
      else
        battle.pbDisplay(_INTL("{1}'s Forewarn alerted it to {2}!",
          battler.pbThis, forewarnMoveName))
      end
    end
    battle.eachOtherSideBattler(battler.index) do |b|
        battle.pbDisplay(_INTL("{1} was alerted to {2}'s {3}!",
          battler.pbThis, b.pbThis, b.abilityName))
        next if !b.item
        battle.pbDisplay(_INTL("{1} was alerted to {2}'s {3}!",
          battler.pbThis, b.pbThis, b.itemName))
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:FRISK,
  proc { |ability,battler,battle|
    next if !battler.pbOwnedByPlayer?
    foes = []
    battle.eachOtherSideBattler(battler.index) do |b|
      foes.push(b) if b.item
    end
    if foes.length>0
      battle.pbShowAbilitySplash(battler)
      foes.each do |b|
        battle.pbDisplay(_INTL("{1} frisked {2} and found its {3}!",
           battler.pbThis,b.pbThis(true),b.itemName))
      end
      battle.pbHideAbilitySplash(battler)
    end
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:FRISK, :FRISKPLUS)

BattleHandlers::AbilityOnSwitchIn.add(:GRASSYSURGE,
  proc { |ability,battler,battle|
    next if battle.field.terrain == :Grassy
    battle.pbShowAbilitySplash(battler)
    battle.pbStartTerrain(battler, :Grassy)
    # NOTE: The ability splash is hidden again in def pbStartTerrain.
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:GRAVITATIONALPULL,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.applyEffect(battler, battle.field, :Gravity, 5)
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:CHAOSCONTROL,
  proc { |ability,battler,battle|
    next if !battler.shadowPokemon?
    next if battler.pokemon.battlevariables[:chaoscontrol]
    battle.pbShowAbilitySplash(battler)
    battle.applyEffect(battler, battle.field, :TrickRoom, 5)
    battle.pbHideAbilitySplash(battler)
    battler.pokemon.battlevariables[:chaoscontrol] = true
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:DYNAMORPH,
  proc { |ability,battler,battle|
    next if battler.pokemon.battlevariables[:dynamorph]
    battle.pbShowAbilitySplash(battler)
    battler.pokemon.dynamax = true
    battle.pbDynamax(battler.index, true)
    battle.pbHideAbilitySplash(battler)
    battler.pokemon.battlevariables[:dynamorph] = true
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:GIGANTIMORPH,
  proc { |ability,battler,battle|
    if battler.pokemon.species == :SHADOWBLASTOISE && battler.hasActiveAbility?([:FORCEDEVOLUTION, :FORCEDEVOLUTIONPLUS])
      battle.pbShowAbilitySplash(battler, false,true,"*** ****** *****")
    else
      battle.pbShowAbilitySplash(battler)
    end
    battler.pokemon.dynamax = true
    battler.pokemon.gigantamax = true
    battle.pbDynamax(battler.index, true)
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:ASONEROTOM,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay("#{battler.pbThis} has multiple abilities!")
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:GOAD,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.eachOtherSideBattler(battler.index) do |b|
      if b.hasActiveAbility?(:OBLIVIOUS)
        battle.pbShowAbilitySplash(b)
        battle.pbHideAbilitySplash(b)
      else
        b.effects[PBEffects::Taunt] = 4
        battle.pbDisplay(_INTL("{1} fell for the taunt!",b.pbThis))
        b.pbItemStatusCureCheck
      end
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:IMPOSTER,
  proc { |ability,battler,battle|
    next if battler.effects[PBEffects::Transform]
    choice = battler.pbDirectOpposing
    next if choice.fainted?
    next if choice.effects[PBEffects::Transform] ||
            choice.effects[PBEffects::Illusion] ||
            battle.hasSubstitute(choice) ||
            choice.effects[PBEffects::SkyDrop]>=0 ||
            choice.semiInvulnerable?
    next if choice.isShadowPokemon?
    battle.pbShowAbilitySplash(battler,true)
    battle.pbHideAbilitySplash(battler)
    battle.pbAnimation(:TRANSFORM,battler,choice)
    battle.scene.pbChangePokemon(battler,choice.pokemon)
    battler.pbTransform(choice)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:INTIMIDATE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.eachOtherSideBattler(battler.index) do |b|
      next if !b.near?(battler)
      b.pbLowerAttackStatStageIntimidate(battler)
      b.pbItemOnIntimidatedCheck
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:INTIMIDATE, :SCULK, :BIGPECKSPLUS, :BLOCKER)

BattleHandlers::AbilityOnSwitchIn.add(:FEAR,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.eachOtherSideBattler(battler.index) do |b|
      next if !b.near?(battler)
      b.pbLowerAttackStatStageIntimidate(battler)
      b.pbLowerAttackStatStageIntimidate(battler, :SPECIAL_ATTACK)
      b.pbItemOnIntimidatedCheck
    end
    battle.pbParty(battler).each do |mon|
      battler.effects[PBEffects::SupremeOverlord] += 1 if mon.fainted?
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:BREAKER,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.eachOtherSideBattler(battler.index) do |b|
      next if !b.near?(battler)
      b.pbLowerAttackStatStageIntimidate(battler, :DEFENSE)
      b.pbLowerAttackStatStageIntimidate(battler, :SPECIAL_DEFENSE)
      b.pbItemOnIntimidatedCheck
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:SMOKESCREEN,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    b.pbRaiseStatStage(:EVASION, 1, b)
    battle.eachOtherSideBattler(battler.index) do |b|
      next if !b.near?(battler)
      b.pbLowerAttackStatStageIntimidate(battler, :SPEED)
      b.pbItemOnIntimidatedCheck
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:ASONE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} has two abilities!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
    battler.tempability = "Intimidate"
    battle.pbShowAbilitySplash(battler)
    battle.eachOtherSideBattler(battler.index) do |b|
      next if !b.near?(battler)
      b.pbLowerAttackStatStageIntimidate(battler)
      b.pbItemOnIntimidatedCheck
    end
    battle.pbHideAbilitySplash(battler)
    battler.tempability = "Menace"
    battle.pbShowAbilitySplash(battler)
    battle.eachOtherSideBattler(battler.index) do |b|
      next if !b.near?(battler)
      b.pbLowerAttackStatStageIntimidate(battler, :SPECIAL_ATTACK)
      b.pbItemOnIntimidatedCheck
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:NEUTRALIZINGGAS,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:MENACE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.eachOtherSideBattler(battler.index) do |b|
      next if !b.near?(battler)
      b.pbLowerAttackStatStageIntimidate(battler, :SPECIAL_ATTACK)
      b.pbItemOnIntimidatedCheck
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:MENACE, :BOUNCER)

BattleHandlers::AbilityOnSwitchIn.add(:MISTYSURGE,
  proc { |ability,battler,battle|
    next if battle.field.terrain == :Misty
    battle.pbShowAbilitySplash(battler)
    battle.pbStartTerrain(battler, :Misty)
    # NOTE: The ability splash is hidden again in def pbStartTerrain.
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:FORCEDEVOLUTION,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is exuding unnatural power.",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:MOLDBREAKER,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} breaks the mold!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:MOLDBREAKER, :SCALEBREAKER, :SHEERFORCEPLUS, :NOMERCY, :HUGESHADOW)

BattleHandlers::AbilityOnSwitchIn.add(:OBLITERATE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.eachOtherSideBattler(battler.index) do |b|
      next if !b.near?(battler)
      b.pbLowerAttackStatStageIntimidate(battler, :SPECIAL_ATTACK)
      b.pbItemOnIntimidatedCheck
    end
    battle.eachOtherSideBattler(battler.index) do |b|
      next if !b.near?(battler)
      b.pbLowerAttackStatStageIntimidate(battler)
      b.pbItemOnIntimidatedCheck
    end
    battle.pbDisplay(_INTL("{1} breaks the mold!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:TETRAFORCE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is radiating a powerful aura!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:CHARGEDEXPLOSIVE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} sparks with electricity!",battler.pbThis))
    battler.pbRaiseStatStageByAbility(:ATTACK,1,battler,false,GameData::Ability.get(ability).real_name)
    battle.pbHideAbilitySplash(battler)
    $PokemonGlobal.flashUsed = "creeper"
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:PRESSURE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is exerting its pressure!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:PSYCHOBREAK,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is exerting its pressure!",battler.pbThis))
    battle.pbDisplay(_INTL("{1} is too nervous to eat Berries!",battler.pbOpposingTeam))
    battle.eachOtherSideBattler(battler.index) do |b|
      if b.pbCanSleep?(battler,true,self,true)
        b.pbInflictStatus(:SLEEP, 999)
      end
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:PSYCHOTICBREAKER,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is exerting its pressure!",battler.pbThis))
    battle.pbDisplay(_INTL("{1} is too nervous to eat Berries!",battler.pbOpposingTeam))
    battle.eachBattler do |b|
      next if b == battler
      if b.pbCanHyperReverse?(battler,true,self)
        b.pbHyperReverse(battler)
      end
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:PRIMORDIALSEA,
  proc { |ability,battler,battle|
    pbBattleWeatherAbility(:HeavyRain, battler, battle, true, false)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:PSYCHICSURGE,
  proc { |ability,battler,battle|
    next if battle.field.terrain == :Psychic
    battle.pbShowAbilitySplash(battler)
    battle.pbStartTerrain(battler, :Psychic)
    # NOTE: The ability splash is hidden again in def pbStartTerrain.
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:SANDSTREAM,
  proc { |ability,battler,battle|
    pbBattleWeatherAbility(:Sandstorm, battler, battle)
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:SANDSTREAM, :ADAPTINGSANDS, :PIXELATEDSANDS, :POWEREDSANDS, :POWERFULSANDS)

BattleHandlers::AbilityOnSwitchIn.add(:SLOWSTART,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battler.effects[PBEffects::SlowStart] = 5
    if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
      battle.pbDisplay(_INTL("{1} can't get it going!",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1} can't get it going because of its {2}!",
         battler.pbThis,battler.abilityName))
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:BREAKTHESEAL,
  proc { |ability,battler,battle|
    next if !battler.species == :THEFORBIDDENONE
    battle.pbShowAbilitySplash(battler)
    battler.pokemon.battlevariables[:breaktheseal] = 5 if battler.pokemon.battlevariables[:breaktheseal].nil?
    battle.pbDisplay("#{battler.pokemon.battlevariables[:breaktheseal]} turns left.")
    battle.pbHideAbilitySplash(battler)
  }
)


BattleHandlers::AbilityOnSwitchIn.add(:SNOWWARNING,
  proc { |ability,battler,battle|
    pbBattleWeatherAbility(:Hail, battler, battle)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:SNOWWWARNING,
  proc { |ability,battler,battle|
    pbBattleWeatherAbility(:Snow, battler, battle)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:STOPRIGHTTHERE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battler.pbRaiseStatStageByAbility(:SPECIAL_ATTACK,1,battler,false,GameData::Ability.get(ability).real_name)
    if ![:Snow, :Hail].include?(battle.pbWeather) && !battler.pokemon.battlevariables[:stoprightthere]
      pbBattleWeatherAbility(:Snow, battler, battle)
      battler.pokemon.battlevariables[:stoprightthere] = true
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:SUPREMEOVERLORD,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbParty(battler).each do |mon|
      battler.effects[PBEffects::SupremeOverlord] += 1 if mon.fainted?
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:TOOFASTTOOSOON,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbParty(battler).each do |mon|
      battler.effects[PBEffects::TooFastTooSoon] += 1 if mon.fainted?
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:TERAVOLT,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is radiating a bursting aura!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:TRACE,
  proc { |ability,battler,battle|
    targets = []
    battle.eachOtherSideBattler(battler.index) do |b|
      next if b.ungainableAbility? ||
              [:POWEROFALCHEMY, :RECEIVER, :TRACE, :DEATH].include?(b.ability_id)
      next if battler.getAllAbilities.include?(b.ability_id)
      targets.push(b)
    end
    next if targets.length == 0
    battle.pbShowAbilitySplash(battler)
    targets.each do |target|
      battler.extraabilities.push(target.ability_id)
      battle.pbDisplay(_INTL("{1} traced {2}'s {3}!",battler.pbThis,target.pbThis(true),target.abilityName))
      BattleHandlers.triggerAbilityOnSwitchIn([target.ability],battler,battle)
    end
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:TRUEEYE,
  proc { |ability,battler,battle|
    next if battler.status != :NONE
    battle.pbShowAbilitySplash(battler)
    battler.pbSleep
    oldLastRoundMoved = battler.lastRoundMoved
    battler.pbUseMoveSimple(:WISH)
    battler.lastRoundMoved = oldLastRoundMoved
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:VOICEOFTHEFOREST,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    oldLastRoundMoved = battler.lastRoundMoved
    battler.pbUseMoveSimple(:FUTURESIGHT)
    battler.lastRoundMoved = oldLastRoundMoved
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:GOLDENRATIO,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    oldLastRoundMoved = battler.lastRoundMoved
    battler.pbUseMoveSimple(:SHADOWSPIN)
    battler.lastRoundMoved = oldLastRoundMoved
    battle.pbHideAbilitySplash(battler)
  }
)


BattleHandlers::AbilityOnSwitchIn.add(:TOTALFREEZE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is radiating a freezing aura!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:TURBOBLAZE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is radiating a blazing aura!",battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:UNNERVE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} is too nervous to eat Berries!",battler.pbOpposingTeam))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:PROTOSYNTHESIS,
  proc { |ability,battler,battle|
    if [:Sun, :HarshSun].include?(battle.pbWeather) && battler.effects[PBEffects::Protosynthesis] == 0
      stageMul = [2, 2, 2, 2, 2, 2, 2, 3, 4, 5, 6, 7, 8]
      stageDiv = [8, 7, 6, 5, 4, 3, 2, 2, 2, 2, 2, 2, 2]
      stats = [:ATTACK, :DEFENSE, :SPECIAL_ATTACK, :SPECIAL_DEFENSE, :SPEED]
      stats2 = [battler.attack, battler.defense, battler.spatk, battler.spdef, battler.speed]
      stats.each_with_index do |stat,i|
        stage = battler.stages[stat]
        stat = stats2[i] * stageMul[stage] / stageDiv[stage]
      end
      stats.each_with_index do |stat,i|
        if stat >= stats.max
          battler.effects[PBEffects::Protosynthesis] = i + 1
          break
        end
      end
      battle.pbShowAbilitySplash(battler)
      battle.pbDisplay(_INTL("The harsh sunlight activated {1}'s Protosynthesis!", battler.pbThis))
      battle.pbHideAbilitySplash(battler)
    end
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:QUARKDRIVE,
  proc { |ability,battler,battle|
    if battle.field.terrain == :Electric && battler.effects[PBEffects::QuarkDrive] == 0
      stageMul = [2, 2, 2, 2, 2, 2, 2, 3, 4, 5, 6, 7, 8]
      stageDiv = [8, 7, 6, 5, 4, 3, 2, 2, 2, 2, 2, 2, 2]
      stats = [:ATTACK, :DEFENSE, :SPECIAL_ATTACK, :SPECIAL_DEFENSE, :SPEED]
      stats2 = [battler.attack, battler.defense, battler.spatk, battler.spdef, battler.speed]
      stats.each_with_index do |stat,i|
        stage = battler.stages[stat]
        stat = stats2[i] * stageMul[stage] / stageDiv[stage]
      end
      stats.each_with_index do |stat,i|
        if stat >= stats.max
          battler.effects[PBEffects::QuarkDrive] = i + 1
          break
        end
      end
      battle.pbShowAbilitySplash(battler)
      battle.pbDisplay(_INTL("The electric terrain activated {1}'s Quark Drive!", battler.pbThis))
      battle.pbHideAbilitySplash(battler)
    end
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:THEWORLD,
  proc { |ability,battler,battle|
    next if battler.pbOwnSide.effects[PBEffects::TheWorld] == true
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("A Pocketwatch clicks and time stops!"))
    battler.pbOwnSide.effects[PBEffects::TheWorld] = true
    battle.pbDisplay(_INTL("Time resumes and a knife launches out!"))
    oldLastRoundMoved = battler.lastRoundMoved
    battler.pbUseMoveSimple(:KNIFE)
    battler.lastRoundMoved = oldLastRoundMoved
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:RAINBOWPLEDGE,
  proc { |ability,battler,battle|
    next if battler.pbOwnSide.effects[PBEffects::Rainbow] > 0
    battle.applyEffect(battler, battler.pbOwnSide, :Rainbow, 4)
    battle.pbDisplay(_INTL("A rainbow appeared in the sky on {1}'s side!",battler.pbTeam(true)))
    battle.pbCommonAnimation((battler.opposes?) ? "RainbowOpp" : "Rainbow")
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:STANCECHANGE,
  proc { |ability,battler,battle|
    battle.pbDisplay(_INTL("{1} changed to Shield Mode!",battler.pbThis))
    battler.pbLowerStatStage(:ATTACK, 1, battler, true, true)
    battler.pbLowerStatStage(:SPECIAL_ATTACK, 1, battler, false, true)
    battler.pbRaiseStatStage(:DEFENSE, 1, battler, true, true)
    battler.pbRaiseStatStage(:SPECIAL_DEFENSE, 1, battler, false, true)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:COMMANDERPLUS,
  proc { |ability, battler, battle|
    battle.eachSameSideBattler(battler.index) do |b|
      next if !b || !b.near?(battler) || b.fainted?
      next if battle.choices[b.index][0] == :SwitchOut
      next if !b.isSpecies?(:RATTATA)
      next if b.effects[PBEffects::Commander]
      battle.pbShowAbilitySplash(battler)
      battle.pbClearChoice(battler.index)
      battle.pbDisplay(_INTL("{1} commands {2}!", battler.pbThis, b.pbThis(true)))
      battle.scene.sprites["pokemon_#{battler.index}"].visible = false
      battle.scene.sprites["shadow_#{battler.index}"].visible = false
      b.effects[PBEffects::Commander] = [battler.index, battler.species]
      battler.effects[PBEffects::Commander] = [b.index]
      [:ATTACK, :DEFENSE, :SPECIAL_ATTACK, :SPECIAL_DEFENSE, :SPEED].each do |stat|
        next if !b.pbCanRaiseStatStage?(stat, b)
        b.pbRaiseStatStage(stat, 3, b)
      end
      battle.pbHideAbilitySplash(battler)
      break
    end
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:GENERATIONAL,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay("#{battler.pbThis} hasn't updated their game version!")
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.copy(:GENERATIONAL, :GENERATIONALPLUS)

BattleHandlers::AbilityOnSwitchIn.add(:STUN,
  proc { |ability,battler,battle|
    battler.pokemon.battlevariables[:stun] = false
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:UBBLACK,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay("Dark, Darker, Yet Darker")
    battle.pbDisplay("All non-Lightners have succumbed to Darkness.")
    battle.field.effects[PBEffects::DarkWorld] = 1000
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:NIHILCORE,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay("#{battler.pbThis} Ultra Burst! It's absorbing surrounding energies!")
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:NIHILCOREPLUS,
  proc { |ability,battler,battle|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay("#{battler.pbThis} Ultra Burst! It's absorbing surrounding energies!")
    battler.pbRaiseStatStage(:ATTACK,1,battler)
    battler.pbRaiseStatStage(:DEFENSE,1,battler)
    battler.pbRaiseStatStage(:SPECIAL_ATTACK,1,battler)
    battler.pbRaiseStatStage(:SPECIAL_DEFENSE,1,battler)
    battler.pbRaiseStatStage(:SPEED,1,battler)
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:EARLYBIRDGLITCH,
  proc { |ability,battler,battle|
    if [:MISSINGNO, :KANGKASKHAN].include?(battler.pokemon.species)
      battle.pbShowAbilitySplash(battler)
      battler.pokemon.setOriginalForm
      battle.pbMegaEvolve(battler.index, true)
      battle.pbHideAbilitySplash(battler)
      if battler.pokemon.species == :MISSINGNO
        battler.hpbars = 1 if battler.hpbars.nil?
        battler.hpbars += 1
        battler.pbRecoverHP(battler.totalhp)
      end
    end
  }
)

#===============================================================================
# AbilityOnSwitchOut handlers
#===============================================================================

BattleHandlers::AbilityOnSwitchOut.add(:NATURALCURE,
  proc { |ability,battler,endOfBattle|
    PBDebug.log("[Ability triggered] #{battler.pbThis}'s #{battler.abilityName}")
    battler.status = :NONE
  }
)

BattleHandlers::AbilityOnSwitchOut.add(:REGENERATOR,
  proc { |ability,battler,endOfBattle|
    next if endOfBattle
    PBDebug.log("[Ability triggered] #{battler.pbThis}'s #{battler.abilityName}")
    battler.pbRecoverHP(battler.totalhp/3,false,false)
  }
)

BattleHandlers::AbilityOnSwitchOut.copy(:REGENERATOR, :EMERGENCYEXITPLUS)

#===============================================================================
# AbilityChangeOnBattlerFainting handlers
#===============================================================================

BattleHandlers::AbilityChangeOnBattlerFainting.add(:POWEROFALCHEMY,
  proc { |ability,battler,fainted,battle|
    next if battler.opposes?(fainted)
    next if fainted.ungainableAbility?
    battle.pbShowAbilitySplash(battler,true)
    battler.ability = fainted.ability
    battle.pbReplaceAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1}'s {2} was taken over!",fainted.pbThis,fainted.abilityName))
    battle.pbHideAbilitySplash(battler)
  }
)

BattleHandlers::AbilityChangeOnBattlerFainting.copy(:POWEROFALCHEMY,:RECEIVER)

#===============================================================================
# AbilityOnBattlerFainting handlers
#===============================================================================

BattleHandlers::AbilityOnBattlerFainting.add(:SOULHEART,
  proc { |ability,battler,fainted,battle|
    next if battler == fainted
    battler.pbRaiseStatStageByAbility(:SPECIAL_ATTACK,1,battler,true,GameData::Ability.get(ability).name)
  }
)

#===============================================================================
# RunFromBattleAbility handlers
#===============================================================================

BattleHandlers::RunFromBattleAbility.add(:RUNAWAY,
  proc { |ability,battler|
    next true
  }
)

BattleHandlers::RunFromBattleAbility.add(:EONBOOST,
  proc { |ability,battler|
    next true
  }
)
