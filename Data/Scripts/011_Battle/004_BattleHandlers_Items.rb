#===============================================================================
# SpeedCalcItem handlers
#===============================================================================

BattleHandlers::SpeedCalcItem.add(:CHOICESCARF,
  proc { |item,battler,mult|
    next mult*1.5
  }
)

BattleHandlers::SpeedCalcItem.add(:MODIFIEDBOOSTERENERGY,
  proc { |item,battler,mult|
    paradoxes = [PARADOXLIST.keys(), PARADOXLIST.values()].flatten.uniq
    next unless paradoxes.include?(battler.species) || (getDexNumberForSpecies(battler.species) < 1000000 && (paradoxes.include?(GameData::Species.get(getBodyIDNormalized(battler.species)).species) || paradoxes.include?(GameData::Species.get(getHeadIDNormalized(battler.species)).species))) || (battler.pokemon.species_data.id_number >= 1000099 && !battler.pbOwnedByPlayer?)
    stats = [battler.attack, battler.defense, battler.spatk, battler.spdef, battler.speed]
    stats.each_with_index do |stat,i|
      if stat >= stats.max
        next mult*1.3 if i == 4
        break
      end
    end
    next mult
  }
)

BattleHandlers::SpeedCalcItem.add(:MACHOBRACE,
  proc { |item,battler,mult|
    next mult/2
  }
)

BattleHandlers::SpeedCalcItem.copy(:MACHOBRACE,:POWERANKLET,:POWERBAND,
                                               :POWERBELT,:POWERBRACER,
                                               :POWERLENS,:POWERWEIGHT)

BattleHandlers::SpeedCalcItem.add(:QUICKPOWDER,
  proc { |item,battler,mult|
    next mult*1.1 if battler.isFusionOf(:DITTO)
  }
)

BattleHandlers::SpeedCalcItem.add(:IRONBALL,
  proc { |item,battler,mult|
    next mult/2
  }
)

BattleHandlers::SpeedCalcItem.copy(:IRONBALL,:HEAVYDUTYPANTS)

BattleHandlers::SpeedCalcItem.add(:HEAVYSUIT,
  proc { |item,battler,mult|
    next mult/1.3
  }
)

BattleHandlers::SpeedCalcItem.add(:EVIOLYTE,
  proc { |item,battler,mult|
    if battler.pokemon.species_data.get_evolutions(true).length > 0 || (battler.pokemon.species_data.id_number >= 1000099 && !battler.pbOwnedByPlayer?) || battler.isFusionOf(:RAICHU)
      next mult * 1.5
    end
  }
)

BattleHandlers::SpeedCalcItem.add(:EVERSTONEPLUS,
  proc { |item,battler,mult|
    if battler.pokemon.species_data.get_evolutions(true).length > 0 || (battler.pokemon.species_data.id_number >= 1000099 && !battler.pbOwnedByPlayer?) || battler.isFusionOf(:RAICHU)
      next mult * 1.2
    end
  }
)

BattleHandlers::SpeedCalcItem.add(:SHUDDERORB,
  proc { |item,battler,mult|
    next mult*1.3 if [:POISON, :PARALYSIS].include?(battler.status)
  }
)

#===============================================================================
# WeightCalcItem handlers
#===============================================================================

BattleHandlers::WeightCalcItem.add(:FLOATSTONE,
  proc { |item,battler,w|
    next [w/2,1].max
  }
)

#===============================================================================
# HPHealItem handlers
#===============================================================================

BattleHandlers::HPHealItem.add(:AGUAVBERRY,
  proc { |item,battler,battle,forced|
    next pbBattleConfusionBerry(battler,battle,item,forced,4,
       _INTL("For {1}, the {2} was too bitter!",battler.pbThis(true),GameData::Item.get(item).name))
  }
)

BattleHandlers::HPHealItem.add(:APICOTBERRY,
  proc { |item,battler,battle,forced|
    next pbBattleStatIncreasingBerry(battler,battle,item,forced,:SPECIAL_DEFENSE)
  }
)

BattleHandlers::HPHealItem.add(:BERRYJUICE,
  proc { |item,battler,battle,forced|
    next false if !battler.canHeal?
    next false if !forced && battler.hp>battler.adjustedTotalhp/2
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] Forced consuming of #{itemName}") if forced
    battle.pbCommonAnimation("UseItem",battler) if !forced
    battler.pbRecoverHP(20)
    if forced
      battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1} restored its health using its {2}!",battler.pbThis,itemName))
    end
    next true
  }
)

BattleHandlers::HPHealItem.add(:FIGYBERRY,
  proc { |item,battler,battle,forced|
    next pbBattleConfusionBerry(battler,battle,item,forced,0,
       _INTL("For {1}, the {2} was too spicy!",battler.pbThis(true),GameData::Item.get(item).name))
  }
)

BattleHandlers::HPHealItem.add(:GANLONBERRY,
  proc { |item,battler,battle,forced|
    next pbBattleStatIncreasingBerry(battler,battle,item,forced,:DEFENSE)
  }
)

BattleHandlers::HPHealItem.add(:IAPAPABERRY,
  proc { |item,battler,battle,forced|
    next pbBattleConfusionBerry(battler,battle,item,forced,1,
       _INTL("For {1}, the {2} was too sour!",battler.pbThis(true),GameData::Item.get(item).name))
  }
)

BattleHandlers::HPHealItem.add(:LANSATBERRY,
  proc { |item,battler,battle,forced|
    next false if !forced && !battler.canConsumePinchBerry?
    next false if battler.effects[PBEffects::FocusEnergy]>=2
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.effects[PBEffects::FocusEnergy] = 2
    itemName = GameData::Item.get(item).name
    if forced
      battle.pbDisplay(_INTL("{1} got pumped from the {2}!",battler.pbThis,itemName))
    else
      battle.pbDisplay(_INTL("{1} used its {2} to get pumped!",battler.pbThis,itemName))
    end
    next true
  }
)

BattleHandlers::HPHealItem.add(:LIECHIBERRY,
  proc { |item,battler,battle,forced|
    next pbBattleStatIncreasingBerry(battler,battle,item,forced,:ATTACK)
  }
)

BattleHandlers::HPHealItem.add(:MAGOBERRY,
  proc { |item,battler,battle,forced|
    next pbBattleConfusionBerry(battler,battle,item,forced,2,
       _INTL("For {1}, the {2} was too sweet!",battler.pbThis(true),GameData::Item.get(item).name))
  }
)

BattleHandlers::HPHealItem.add(:MICLEBERRY,
  proc { |item,battler,battle,forced|
    next false if !forced && !battler.canConsumePinchBerry?
    next false if !battler.effects[PBEffects::MicleBerry]
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.effects[PBEffects::MicleBerry] = true
    itemName = GameData::Item.get(item).name
    if forced
      PBDebug.log("[Item triggered] Forced consuming of #{itemName}")
      battle.pbDisplay(_INTL("{1} boosted the accuracy of its next move!",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1} boosted the accuracy of its next move using its {2}!",
         battler.pbThis,itemName))
    end
    next true
  }
)

BattleHandlers::HPHealItem.add(:ORANBERRY,
  proc { |item,battler,battle,forced|
    next false if !battler.canHeal?
    next false if !forced && !battler.canConsumePinchBerry?(false)
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.pbRecoverHP(10)
    itemName = GameData::Item.get(item).name
    if forced
      PBDebug.log("[Item triggered] Forced consuming of #{itemName}")
      battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1} restored a little HP using its {2}!",battler.pbThis,itemName))
    end
    next true
  }
)

BattleHandlers::HPHealItem.add(:PETAYABERRY,
  proc { |item,battler,battle,forced|
    next pbBattleStatIncreasingBerry(battler,battle,item,forced,:SPECIAL_ATTACK)
  }
)

BattleHandlers::HPHealItem.add(:SALACBERRY,
  proc { |item,battler,battle,forced|
    next pbBattleStatIncreasingBerry(battler,battle,item,forced,:SPEED)
  }
)

BattleHandlers::HPHealItem.add(:SITRUSBERRY,
  proc { |item,battler,battle,forced|
    next false if !battler.canHeal?
    next false if !forced && !battler.canConsumePinchBerry?(false)
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.pbRecoverHP(battler.totalhp/4)
    itemName = GameData::Item.get(item).name
    if forced
      PBDebug.log("[Item triggered] Forced consuming of #{itemName}")
      battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1} restored its health using its {2}!",battler.pbThis,itemName))
    end
    next true
  }
)

BattleHandlers::HPHealItem.add(:CHICKENNUGGET,
  proc { |item,battler,battle,forced|
    next false if !battler.canHeal?
    next false if !forced && !(battler.canConsumePinchBerry?(false) || battler.status == :BURN)
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.pbRecoverHP(battler.totalhp/4)
    itemName = GameData::Item.get(item).name
    if forced
      PBDebug.log("[Item triggered] Forced consuming of #{itemName}")
      battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1} restored its health using its {2}!",battler.pbThis,itemName))
    end
    if battler.status == :BURN
      battler.pbCureStatus(forced)
      battle.pbDisplay(_INTL("{1}'s {2} healed its burn!",battler.pbThis,itemName)) if !forced
    end
    next true
  }
)


BattleHandlers::HPHealItem.add(:GOLDENCHICKENNUGGET,
  proc { |item,battler,battle,forced|
    next false if !battler.canHeal?
    next false if !forced && !(battler.canConsumePinchBerry?(false) || battler.status == :NONE ||
                  battler.effects[PBEffects::Confusion]==0)
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.pbRecoverHP(battler.totalhp/4)
    itemName = GameData::Item.get(item).name
    if forced
      PBDebug.log("[Item triggered] Forced consuming of #{itemName}")
      battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1} restored its health using its {2}!",battler.pbThis,itemName))
    end
    oldStatus = battler.status
    oldConfusion = (battler.effects[PBEffects::Confusion]>0)
    battler.pbCureStatus(forced)
    battler.pbCureConfusion
    if forced
      battle.pbDisplay(_INTL("{1} snapped out of its confusion.",battler.pbThis)) if oldConfusion
    else
      case oldStatus
      when :SLEEP
        battle.pbDisplay(_INTL("{1}'s {2} woke it up!",battler.pbThis,itemName))
      when :POISON
        battle.pbDisplay(_INTL("{1}'s {2} cured its poisoning!",battler.pbThis,itemName))
      when :BURN
        battle.pbDisplay(_INTL("{1}'s {2} healed its burn!",battler.pbThis,itemName))
      when :PARALYSIS
        battle.pbDisplay(_INTL("{1}'s {2} cured its paralysis!",battler.pbThis,itemName))
      when :FROZEN
        battle.pbDisplay(_INTL("{1}'s {2} defrosted it!",battler.pbThis,itemName))
      when :HYPERREVERSE
        battle.pbDisplay(_INTL("{1}'s {2} made it come to its senses!",battler.pbThis,itemName))
      when :WITHER
        battle.pbDisplay(_INTL("{1}'s {2} cured its wither!",battler.pbThis,itemName))
      end
      if oldConfusion
        battle.pbDisplay(_INTL("{1}'s {2} snapped it out of its confusion!",battler.pbThis,itemName))
      end
    end
    next true
  }
)

BattleHandlers::HPHealItem.add(:GOLDENAPPLE,
  proc { |item,battler,battle,forced|
    next false if !battler.canHeal?
    next false if !forced && !battler.canConsumePinchBerry?(false)
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.pbRecoverHP(battler.totalhp)
    itemName = GameData::Item.get(item).name
    if forced
      PBDebug.log("[Item triggered] Forced consuming of #{itemName}")
      battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1} restored its health using its {2}!",battler.pbThis,itemName))
    end
    next true
  }
)

BattleHandlers::HPHealItem.add(:STARFBERRY,
  proc { |item,battler,battle,forced|
    stats = []
    GameData::Stat.each_main_battle { |s| stats.push(s.id) if battler.pbCanRaiseStatStage?(s.id, battler) }
    next false if stats.length==0
    stat = stats[battle.pbRandom(stats.length)]
    next pbBattleStatIncreasingBerry(battler,battle,item,forced,stat,2)
  }
)

BattleHandlers::HPHealItem.add(:WIKIBERRY,
  proc { |item,battler,battle,forced|
    next pbBattleConfusionBerry(battler,battle,item,forced,3,
       _INTL("For {1}, the {2} was too dry!",battler.pbThis(true),GameData::Item.get(item).name))
  }
)

#===============================================================================
# StatusCureItem handlers
#===============================================================================

BattleHandlers::StatusCureItem.add(:ASPEARBERRY,
  proc { |item,battler,battle,forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if battler.status != :FROZEN
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.pbCureStatus(forced)
    battle.pbDisplay(_INTL("{1}'s {2} defrosted it!",battler.pbThis,itemName)) if !forced
    next true
  }
)

BattleHandlers::StatusCureItem.add(:CHERIBERRY,
  proc { |item,battler,battle,forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if battler.status != :PARALYSIS
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.pbCureStatus(forced)
    battle.pbDisplay(_INTL("{1}'s {2} cured its paralysis!",battler.pbThis,itemName)) if !forced
    next true
  }
)

BattleHandlers::StatusCureItem.add(:CHESTOBERRY,
  proc { |item,battler,battle,forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if battler.status != :SLEEP
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.pbCureStatus(forced)
    battle.pbDisplay(_INTL("{1}'s {2} woke it up!",battler.pbThis,itemName)) if !forced
    next true
  }
)

BattleHandlers::StatusCureItem.add(:LUMBERRY,
  proc { |item,battler,battle,forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if battler.status == :NONE &&
                  battler.effects[PBEffects::Confusion]==0
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    oldStatus = battler.status
    oldConfusion = (battler.effects[PBEffects::Confusion]>0)
    battler.pbCureStatus(forced)
    battler.pbCureConfusion
    if forced
      battle.pbDisplay(_INTL("{1} snapped out of its confusion.",battler.pbThis)) if oldConfusion
    else
      case oldStatus
      when :SLEEP
        battle.pbDisplay(_INTL("{1}'s {2} woke it up!",battler.pbThis,itemName))
      when :POISON
        battle.pbDisplay(_INTL("{1}'s {2} cured its poisoning!",battler.pbThis,itemName))
      when :BURN
        battle.pbDisplay(_INTL("{1}'s {2} healed its burn!",battler.pbThis,itemName))
      when :PARALYSIS
        battle.pbDisplay(_INTL("{1}'s {2} cured its paralysis!",battler.pbThis,itemName))
      when :FROZEN
        battle.pbDisplay(_INTL("{1}'s {2} defrosted it!",battler.pbThis,itemName))
      when :HYPERREVERSE
        battle.pbDisplay(_INTL("{1}'s {2} made it come to its senses!",battler.pbThis,itemName))
      when :WITHER
        battle.pbDisplay(_INTL("{1}'s {2} cured its wither!",battler.pbThis,itemName))
      end
      if oldConfusion
        battle.pbDisplay(_INTL("{1}'s {2} snapped it out of its confusion!",battler.pbThis,itemName))
      end
    end
    next true
  }
)

BattleHandlers::StatusCureItem.add(:MENTALHERB,
  proc { |item,battler,battle,forced|
    next false if battler.effects[PBEffects::Attract]==-1 &&
                  battler.effects[PBEffects::Taunt]==0 &&
                  battler.effects[PBEffects::Encore]==0 &&
                  !battler.effects[PBEffects::Torment] &&
                  battler.effects[PBEffects::Disable]==0 &&
                  battler.effects[PBEffects::HealBlock]==0
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}")
    battle.pbCommonAnimation("UseItem",battler) if !forced
    if battler.effects[PBEffects::Attract]>=0
      if forced
        battle.pbDisplay(_INTL("{1} got over its infatuation.",battler.pbThis))
      else
        battle.pbDisplay(_INTL("{1} cured its infatuation status using its {2}!",
           battler.pbThis,itemName))
      end
      battler.pbCureAttract
    end
    battle.pbDisplay(_INTL("{1}'s taunt wore off!",battler.pbThis)) if battler.effects[PBEffects::Taunt]>0
    battler.effects[PBEffects::Taunt]      = 0
    battle.pbDisplay(_INTL("{1}'s encore ended!",battler.pbThis)) if battler.effects[PBEffects::Encore]>0
    battler.effects[PBEffects::Encore]     = 0
    battler.effects[PBEffects::EncoreMove] = nil
    battle.pbDisplay(_INTL("{1}'s torment wore off!",battler.pbThis)) if battler.effects[PBEffects::Torment]
    battler.effects[PBEffects::Torment]    = false
    battle.pbDisplay(_INTL("{1} is no longer disabled!",battler.pbThis)) if battler.effects[PBEffects::Disable]>0
    battler.effects[PBEffects::Disable]    = 0
    battle.pbDisplay(_INTL("{1}'s Heal Block wore off!",battler.pbThis)) if battler.effects[PBEffects::HealBlock]>0
    battler.effects[PBEffects::HealBlock]  = 0
    next true
  }
)

BattleHandlers::StatusCureItem.copy(:MENTALHERB,:SAGE)

BattleHandlers::StatusCureItem.add(:PECHABERRY,
  proc { |item,battler,battle,forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if battler.status != :POISON
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.pbCureStatus(forced)
    battle.pbDisplay(_INTL("{1}'s {2} cured its poisoning!",battler.pbThis,itemName)) if !forced
    next true
  }
)

BattleHandlers::StatusCureItem.add(:PERSIMBERRY,
  proc { |item,battler,battle,forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if battler.effects[PBEffects::Confusion]==0
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.pbCureConfusion
    if forced
      battle.pbDisplay(_INTL("{1} snapped out of its confusion.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1}'s {2} snapped it out of its confusion!",battler.pbThis,
         itemName))
    end
    next true
  }
)

BattleHandlers::StatusCureItem.add(:RAWSTBERRY,
  proc { |item,battler,battle,forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if battler.status != :BURN
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.pbCureStatus(forced)
    battle.pbDisplay(_INTL("{1}'s {2} healed its burn!",battler.pbThis,itemName)) if !forced
    next true
  }
)

#===============================================================================
# PriorityBracketChangeItem handlers
#===============================================================================

BattleHandlers::PriorityBracketChangeItem.add(:CUSTAPBERRY,
  proc { |item,battler,subPri,battle|
    next if !battler.canConsumePinchBerry?
    next 1 if subPri<1
  }
)

BattleHandlers::PriorityBracketChangeItem.add(:LAGGINGTAIL,
  proc { |item,battler,subPri,battle|
    next -1 if subPri==0
  }
)

BattleHandlers::PriorityBracketChangeItem.copy(:LAGGINGTAIL,:FULLINCENSE)

BattleHandlers::PriorityBracketChangeItem.add(:QUICKCLAW,
  proc { |item,battler,subPri,battle|
    next 1 if subPri<1 && battle.pbRandom(100, battler)<20
  }
)

#===============================================================================
# PriorityBracketUseItem handlers
#===============================================================================

BattleHandlers::PriorityBracketUseItem.add(:CUSTAPBERRY,
  proc { |item,battler,battle|
    battle.pbCommonAnimation("EatBerry",battler)
    battle.pbDisplay(_INTL("{1}'s {2} let it move first!",battler.pbThis,battler.itemName))
    battler.pbConsumeItem
  }
)

BattleHandlers::PriorityBracketUseItem.add(:QUICKCLAW,
  proc { |item,battler,battle|
    battle.pbCommonAnimation("UseItem",battler)
    battle.pbDisplay(_INTL("{1}'s {2} let it move first!",battler.pbThis,battler.itemName))
  }
)

#===============================================================================
# AccuracyCalcUserItem handlers
#===============================================================================

BattleHandlers::AccuracyCalcUserItem.add(:WIDELENS,
  proc { |item,user,mods,target,move,type|
    mods[:accuracy_multiplier] *= 1.1
  }
)

BattleHandlers::AccuracyCalcUserItem.copy(:WIDELENS,:UPGRADE)

BattleHandlers::AccuracyCalcUserItem.add(:ZOOMLENS,
  proc { |item,user,mods,target,move,type|
    if (target.battle.choices[target.index][0]!=:UseMove &&
       target.battle.choices[target.index][0]!=:Shift) ||
       target.movedThisRound?
      mods[:accuracy_multiplier] *= 1.2
    end
  }
)

BattleHandlers::AccuracyCalcUserItem.add(:THELENS,
  proc { |item,user,mods,target,move,type|
    mods[:accuracy_multiplier] *= 1.3
  }
)

BattleHandlers::AccuracyCalcUserItem.copy(:THELENS, :SHADES)

#===============================================================================
# AccuracyCalcTargetItem handlers
#===============================================================================

BattleHandlers::AccuracyCalcTargetItem.add(:BUNDLEOFBALLOONS,
  proc { |item,target,mods,user,move,type|
    mods[:accuracy_multiplier] *= 1.2
  }
)

BattleHandlers::AccuracyCalcTargetItem.add(:BRIGHTPOWDER,
  proc { |item,target,mods,user,move,type|
    mods[:accuracy_multiplier] *= 0.9
  }
)

BattleHandlers::AccuracyCalcTargetItem.copy(:BRIGHTPOWDER,:LAXINCENSE)

#===============================================================================
# DamageCalcUserItem handlers
#===============================================================================

BattleHandlers::DamageCalcUserItem.add(:ENCHANTINGTABLE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2
  }
)

BattleHandlers::DamageCalcUserItem.add(:REAPERCLOTH,
  proc { |item,user,target,move,mults,baseDmg,type|
    if move.punchingMove?
      mults[:base_damage_multiplier] *= 1.5 if user.isFusionOf(:DUSKULL)
      mults[:base_damage_multiplier] *= 1.5 if user.isFusionOf(:DUSCLOPS)
      mults[:base_damage_multiplier] *= 1.5 if user.isFusionOf(:DUSKNOIR)
    end
  }
)

BattleHandlers::DamageCalcUserItem.add(:ADAMANTORB,
  proc { |item,user,target,move,mults,baseDmg,type|
    if user.isFusionOf(:DIALGA) && (type == :DRAGON || type == :STEEL)
      mults[:base_damage_multiplier] *= 1.2
    end
  }
)

BattleHandlers::DamageCalcUserItem.add(:BLACKBELT,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :FIGHTING
  }
)

BattleHandlers::DamageCalcUserItem.add(:FISTPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :FIGHTING
  }
)

BattleHandlers::DamageCalcUserItem.add(:BLACKGLASSES,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :DARK
    mults[:base_damage_multiplier] *= 1.3 if [:BODYPRESS, :BODYPRESSPLUS].include?(move.id)
  }
)

BattleHandlers::DamageCalcUserItem.add(:DREADPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :DARK
  }
)

BattleHandlers::DamageCalcUserItem.add(:BUGGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:BUG,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:CHARCOAL,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :FIRE
  }
)

BattleHandlers::DamageCalcUserItem.add(:FLAMEPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :FIRE
  }
)

BattleHandlers::DamageCalcUserItem.add(:CHOICEBAND,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.5 if move.physicalMove?
  }
)

BattleHandlers::DamageCalcUserItem.add(:CHOICESPECS,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.5 if move.specialMove?
  }
)

BattleHandlers::DamageCalcUserItem.add(:EVIOMITE,
  proc { |item,user,target,move,mults,baseDmg,type|
    if user.pokemon.species_data.get_evolutions(true).length > 0 || (user.pokemon.species_data.id_number >= 1000099 && !user.pbOwnedByPlayer?) || user.isFusionOf(:RAICHU)
      mults[:base_damage_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcUserItem.add(:DUBIOUSDISC,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.5
  }
)

BattleHandlers::DamageCalcUserItem.add(:EVERSTONEPLUS,
  proc { |item,user,target,move,mults,baseDmg,type|
    if user.pokemon.species_data.get_evolutions(true).length > 0 || (user.pokemon.species_data.id_number >= 1000099 && !user.pbOwnedByPlayer?) || user.isFusionOf(:RAICHU)
      mults[:base_damage_multiplier] *= 1.2
    end
  }
)

BattleHandlers::DamageCalcUserItem.add(:WINCINGORB,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if [:BURN, :FROZEN].include?(user.status)
  }
)

BattleHandlers::DamageCalcUserItem.add(:BEEGSUCK,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if move.healingMove?
  }
)

BattleHandlers::DamageCalcUserItem.add(:LIVEORB,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 2 if ["0E0", "170", "356", "360"]
  }
)

BattleHandlers::DamageCalcUserItem.add(:ASSAULTHELMET,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.1
  }
)


BattleHandlers::DamageCalcUserItem.add(:WHIPPEDDREAM,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.5 if user.isFusionOf(:SLURPUFF)
    mults[:base_damage_multiplier] *= 1.5 if user.isFusionOf(:SWIRLIX)
  }
)


BattleHandlers::DamageCalcUserItem.add(:DARKGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:DARK,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:DEEPSEATOOTH,
  proc { |item,user,target,move,mults,baseDmg,type|
    if move.specialMove?
      mults[:attack_multiplier] *= 2 if user.isFusionOf(:CLAMPERL)
      mults[:attack_multiplier] *= 2 if user.isFusionOf(:HUNTAIL)
    end
  }
)

BattleHandlers::DamageCalcUserItem.add(:DRAGONFANG,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :DRAGON
  }
)

BattleHandlers::DamageCalcUserItem.add(:DRACOPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :DRAGON
  }
)


BattleHandlers::DamageCalcUserItem.add(:DARKSTONE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :DRAGON
    mults[:base_damage_multiplier] *= 1.3 if type == :ELECTRIC
  }
)

BattleHandlers::DamageCalcUserItem.add(:LIGHTSTONE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :DRAGON
    mults[:base_damage_multiplier] *= 1.3 if type == :FIRE
  }
)

BattleHandlers::DamageCalcUserItem.add(:DRAGONGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:DRAGON,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:ELECTRICGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:ELECTRIC,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:EXPERTBELT,
  proc { |item,user,target,move,mults,baseDmg,type|
    if Effectiveness.super_effective?(target.damageState.typeMod)
      mults[:final_damage_multiplier] *= 1.3
    end
    if Effectiveness.extremely_effective?(target.damageState.typeMod)
      mults[:final_damage_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserItem.add(:MAGMARIZER,
  proc { |item,user,target,move,mults,baseDmg,type|
    if Effectiveness.super_effective?(target.damageState.typeMod)
      mults[:final_damage_multiplier] *= 1.2 if user.isFusionOf(:MAGBY)
      mults[:final_damage_multiplier] *= 1.2 if user.isFusionOf(:MAGMAR)
      mults[:final_damage_multiplier] *= 1.2 if user.isFusionOf(:MAGMORTAR)
    end
  }
)


BattleHandlers::DamageCalcUserItem.add(:FAIRYGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:FAIRY,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:FIGHTINGGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:FIGHTING,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:FIREGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:FIRE,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:FLYINGGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:FLYING,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:GHOSTGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:GHOST,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:GRASSGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:GRASS,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:GRISEOUSORB,
  proc { |item,user,target,move,mults,baseDmg,type|
    if user.isFusionOf(:GIRATINA) && (type == :DRAGON || type == :GHOST)
      mults[:base_damage_multiplier] *= 1.2
    end
  }
)

BattleHandlers::DamageCalcUserItem.add(:GROUNDGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:GROUND,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:HARDSTONE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :ROCK
  }
)

BattleHandlers::DamageCalcUserItem.copy(:HARDSTONE,:ROCKINCENSE)

BattleHandlers::DamageCalcUserItem.add(:STONEPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :ROCK
  }
)


BattleHandlers::DamageCalcUserItem.add(:ICEGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:ICE,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:LIFEORB,
  proc { |item,user,target,move,mults,baseDmg,type|
    if !move.is_a?(PokeBattle_Confusion)
      mults[:final_damage_multiplier] *= 1.3
    end
  }
)

BattleHandlers::DamageCalcUserItem.copy(:LIFEORB, :BLACKSHARD)

BattleHandlers::DamageCalcUserItem.add(:BLACKKNIFE,
  proc { |item,user,target,move,mults,baseDmg,type|
    if !move.is_a?(PokeBattle_Confusion)
      mults[:final_damage_multiplier] *= 1.6
    end
  }
)

BattleHandlers::DamageCalcUserItem.add(:LIFEBELL,
  proc { |item,user,target,move,mults,baseDmg,type|
    if !move.is_a?(PokeBattle_Confusion)
      mults[:final_damage_multiplier] *= 1.2
    end
  }
)

BattleHandlers::DamageCalcUserItem.add(:STICK,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:final_damage_multiplier] *= 1.2 if user.isFusionOf(:FARFETCHD)
    mults[:final_damage_multiplier] *= 1.2 if user.isFusionOf(:KANTOSIRFETCHD)
    mults[:final_damage_multiplier] *= 1.2 if user.isFusionOf(:GALARFARFETCHD)
    mults[:final_damage_multiplier] *= 1.2 if user.isFusionOf(:SIRFETCHD)
    mults[:final_damage_multiplier] *= 1.2 if user.isFusionOf(:VOCALLEEK)
    mults[:final_damage_multiplier] *= 1.2 if user.isFusionOf(:VOCALCELL)
    mults[:final_damage_multiplier] *= 1.2 if user.pokemon.species_data.id_number >= 1000099 && !user.pbOwnedByPlayer?
  }
)

BattleHandlers::DamageCalcUserItem.add(:LIGHTBALL,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 2 if user.isFusionOf(:PIKACHU)
    mults[:attack_multiplier] *= 2 if user.isFusionOf(:PICHU)
    mults[:attack_multiplier] *= 2 if user.isFusionOf(:PLUSLE)
    mults[:attack_multiplier] *= 2 if user.isFusionOf(:MINUN)
    mults[:attack_multiplier] *= 1.3 if user.isFusionOf(:MIMIKYU)
  }
)

BattleHandlers::DamageCalcUserItem.add(:THUNDERBALL,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:attack_multiplier] *= 2 if user.isFusionOf(:RAICHU)
    mults[:attack_multiplier] *= 2 if user.isFusionOf(:ALOLARAICHU)
    mults[:attack_multiplier] *= 2 if user.isFusionOf(:GOROCHU)
    mults[:attack_multiplier] *= 1.3 if user.isFusionOf(:MIMIKYU)
  }
)

BattleHandlers::DamageCalcUserItem.add(:LUSTROUSORB,
  proc { |item,user,target,move,mults,baseDmg,type|
    if user.isFusionOf(:PALKIA) && (type == :DRAGON || type == :WATER)
      mults[:base_damage_multiplier] *= 1.2
    end
  }
)

BattleHandlers::DamageCalcUserItem.add(:MAGNET,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :ELECTRIC
  }
)

BattleHandlers::DamageCalcUserItem.add(:ZAPPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :ELECTRIC
  }
)

BattleHandlers::DamageCalcUserItem.add(:METALCOAT,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :STEEL
  }
)

BattleHandlers::DamageCalcUserItem.add(:IRONPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :STEEL
  }
)

BattleHandlers::DamageCalcUserItem.add(:METRONOME,
  proc { |item,user,target,move,mults,baseDmg,type|
    met = 1 + 0.2 * user.effects[PBEffects::Metronome]
    mults[:final_damage_multiplier] *= met
  }
)

BattleHandlers::DamageCalcUserItem.copy(:METRONOME,:METRONAGA)

BattleHandlers::DamageCalcUserItem.add(:MIRACLESEED,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :GRASS
  }
)

BattleHandlers::DamageCalcUserItem.copy(:MIRACLESEED,:ROSEINCENSE)

BattleHandlers::DamageCalcUserItem.add(:MEADOWPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :GRASS
  }
)

BattleHandlers::DamageCalcUserItem.add(:MODIFIEDBOOSTERENERGY,
  proc { |item,user,target,move,mults,baseDmg,type|
    paradoxes = [PARADOXLIST.keys(), PARADOXLIST.values()].flatten.uniq
    next unless paradoxes.include?(user.species) || (getDexNumberForSpecies(user.species) < 1000000 && (paradoxes.include?(GameData::Species.get(getBodyIDNormalized(user.species)).species) || paradoxes.include?(GameData::Species.get(getHeadIDNormalized(user.species)).species))) || (user.pokemon.species_data.id_number >= 1000099 && !user.pbOwnedByPlayer?)
    stats = [user.attack, user.defense, user.spatk, user.spdef, user.speed]
    stats.each_with_index do |stat,i|
      if stat >= stats.max
        mults[:base_damage_multiplier] *= 1.3 if (i == 0 && move.physicalMove?) || (i == 2 && move.specialMove?)
        break
      end
    end
  }
)

BattleHandlers::DamageCalcUserItem.add(:MUSCLEBAND,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if move.physicalMove?
  }
)

BattleHandlers::DamageCalcUserItem.add(:MYSTICWATER,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :WATER
  }
)

BattleHandlers::DamageCalcUserItem.copy(:MYSTICWATER,:SEAINCENSE,:WAVEINCENSE)

BattleHandlers::DamageCalcUserItem.add(:SPLASHPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :WATER
  }
)

BattleHandlers::DamageCalcUserItem.copy(:SPLASHPLATE,:DEEPSEATOOTH)

BattleHandlers::DamageCalcUserItem.add(:NEVERMELTICE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :ICE
  }
)

BattleHandlers::DamageCalcUserItem.add(:ICICLEPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :ICE
  }
)

BattleHandlers::DamageCalcUserItem.add(:NORMALGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:NORMAL,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:PIXIEPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :FAIRY
  }
)

BattleHandlers::DamageCalcUserItem.add(:POISONBARB,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :POISON
  }
)

BattleHandlers::DamageCalcUserItem.add(:TOXICPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :POISON
  }
)

BattleHandlers::DamageCalcUserItem.add(:POISONGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:POISON,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:PSYCHICGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:PSYCHIC,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:ROCKGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:ROCK,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:SHARPBEAK,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :FLYING
  }
)

BattleHandlers::DamageCalcUserItem.add(:SKYPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :FLYING
  }
)

BattleHandlers::DamageCalcUserItem.add(:SILKSCARF,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :NORMAL
  }
)

BattleHandlers::DamageCalcUserItem.add(:BLANKPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :NORMAL
  }
)

BattleHandlers::DamageCalcUserItem.add(:SILVERPOWDER,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :BUG
  }
)

BattleHandlers::DamageCalcUserItem.add(:INSECTPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :BUG
  }
)

BattleHandlers::DamageCalcUserItem.add(:SOFTSAND,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :GROUND
  }
)

BattleHandlers::DamageCalcUserItem.add(:EARTHPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :GROUND
  }
)

BattleHandlers::DamageCalcUserItem.add(:SOULDEW,
  proc { |item,user,target,move,mults,baseDmg,type|
    next if !user.isFusionOf(:LATIAS) && !user.isFusionOf(:LATIOS) && ![:MEGALATIAS, :MEGALATIOS, :MEGAB378H379, :MEGAB379H378].include?(user.species)
    if Settings::SOUL_DEW_POWERS_UP_TYPES
      mults[:final_damage_multiplier] *= 1.2 if type == :PSYCHIC || type == :DRAGON
    else
      if move.specialMove? && !user.battle.rules["souldewclause"]
        mults[:attack_multiplier] *= 1.5
      end
    end
  }
)

BattleHandlers::DamageCalcUserItem.add(:SPELLTAG,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :GHOST
  }
)

BattleHandlers::DamageCalcUserItem.add(:SPOOKYPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :GHOST
  }
)

BattleHandlers::DamageCalcUserItem.add(:STEELGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:STEEL,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:THICKCLUB,
    proc { |item,user,target,move,mults,baseDmg,type|
      if move.physicalMove?
        mults[:attack_multiplier] *= 2 if user.isFusionOf(:CUBONE)
        mults[:attack_multiplier] *= 2 if user.isFusionOf(:MAROWAK)
        mults[:attack_multiplier] *= 2 if user.pokemon.species_data.id_number >= 1000099 && !user.pbOwnedByPlayer?
      end
    }
)

BattleHandlers::DamageCalcUserItem.copy(:THICKCLUB, :RAREBONE)

BattleHandlers::DamageCalcUserItem.add(:RARESTBONE,
    proc { |item,user,target,move,mults,baseDmg,type|
      if move.specialMove?
        mults[:attack_multiplier] *= 2 if user.isFusionOf(:CUBONE)
        mults[:attack_multiplier] *= 2 if user.isFusionOf(:MAROWAK)
        mults[:attack_multiplier] *= 2 if user.pokemon.species_data.id_number >= 1000099 && !user.pbOwnedByPlayer?
      end
    }
)

BattleHandlers::DamageCalcUserItem.add(:TWISTEDSPOON,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.3 if type == :PSYCHIC
  }
)

BattleHandlers::DamageCalcUserItem.copy(:TWISTEDSPOON,:ODDINCENSE)

BattleHandlers::DamageCalcUserItem.add(:MINDPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :PSYCHIC
  }
)

BattleHandlers::DamageCalcUserItem.add(:WATERGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:WATER,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:WISEGLASSES,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if move.specialMove?
  }
)

BattleHandlers::DamageCalcUserItem.add(:WELLSPRINGMASK,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if user.pbHasType?(:WATER)
  }
)

BattleHandlers::DamageCalcUserItem.add(:HEARTHFLAMEMASK,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if user.pbHasType?(:FIRE)
  }
)
BattleHandlers::DamageCalcUserItem.add(:CORNERSTONEMASK,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if user.pbHasType?(:ROCK)
  }
)

BattleHandlers::DamageCalcUserItem.add(:DOUSEDRIVE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if user.isFusionOf(:GENESECT)
    mults[:base_damage_multiplier] *= 1.2 if user.isFusionOf([:ROTOM, :WASHROTOM, :HEATROTOM, :FROSTROTOM, :FANROTOM, :MOWROTOM, :STEREOROTOM, :DRONEROTOM, :BIKEROTOMMIRAIDON, :BIKEROTOMKORAIDON, :BIKEROTOMCYCLIZAR, :PHONEROTOM])
  }
)

BattleHandlers::DamageCalcUserItem.copy(:DOUSEDRIVE,:BURNDRIVE,:SHOCKDRIVE,:CHILLDRIVE)

BattleHandlers::DamageCalcUserItem.add(:MMICROPHONE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if move.soundMove?
  }
)

BattleHandlers::DamageCalcUserItem.add(:SHADOWGEM,
  proc { |item,user,target,move,mults,baseDmg,type|
    pbBattleGem(user,:QMARKS,move,mults,type)
  }
)

BattleHandlers::DamageCalcUserItem.add(:AMMOPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :GUN
  }
)

BattleHandlers::DamageCalcUserItem.add(:REVERBPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :SOUND
  }
)

BattleHandlers::DamageCalcUserItem.add(:MYSTERYPLATE,
  proc { |item,user,target,move,mults,baseDmg,type|
    mults[:base_damage_multiplier] *= 1.2 if type == :MYSTERYPLATE
  }
)

#===============================================================================
# DamageCalcTargetItem handlers
#===============================================================================
# NOTE: Species-specific held items consider the original species, not the
#       transformed species, and still work while transformed. The exceptions
#       are Metal/Quick Powder, which don't work if the holder is transformed.

BattleHandlers::DamageCalcTargetItem.add(:ASSAULTVEST,
  proc { |item,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.5 if move.specialMove?
  }
)

BattleHandlers::DamageCalcTargetItem.add(:DIAMONDCHESTPLATE,
  proc { |item,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.5 if move.physicalMove?
  }
)

BattleHandlers::DamageCalcTargetItem.add(:ENCHANTEDELYTRA,
  proc { |item,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 0.8
  }
)

BattleHandlers::DamageCalcTargetItem.add(:FLIGHTLESSWINGSUIT,
  proc { |item,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.2
  }
)

BattleHandlers::DamageCalcTargetItem.add(:NETHERITECHESTPLATE,
  proc { |item,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.3
  }
)

BattleHandlers::DamageCalcTargetItem.add(:HEAVYSUIT,
  proc { |item,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.4
  }
)


BattleHandlers::DamageCalcTargetAbility.add(:PRISMSCALE,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if target.pbHasAnyStatus? && move.specialMove?
      mults[:defense_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcTargetItem.add(:BABIRIBERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:STEEL,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:CHARTIBERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:ROCK,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:CHILANBERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:NORMAL,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:CHOPLEBERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:FIGHTING,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:COBABERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:FLYING,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:COLBURBERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:DARK,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:ROSELIBERRY,
   proc { |item,user,target,move,mults,baseDmg,type|
     pbBattleTypeWeakingBerry(:FAIRY,type,target,mults)
   }
)


BattleHandlers::DamageCalcTargetItem.add(:DEEPSEASCALE,
  proc { |item,target,user,move,mults,baseDmg,type|
    if move.specialMove?
      mults[:defense_multiplier] *= 2 if target.isFusionOf(:CLAMPERL)
      mults[:defense_multiplier] *= 2 if target.isFusionOf(:GOREBYSS)
    end
  }
)

BattleHandlers::DamageCalcTargetItem.add(:EXPERTBELT,
  proc { |item,target,user,move,mults,baseDmg,type|
    if Effectiveness.resistant?(target.damageState.typeMod)
      mults[:final_damage_multiplier] *= 0.7
    end
    if Effectiveness.mostly_ineffective?(target.damageState.typeMod)
      mults[:final_damage_multiplier] *= 0.7
    end
  }
)

BattleHandlers::DamageCalcTargetItem.add(:EVERSTONE,
  proc { |item,target,user,move,mults,baseDmg,type|
    # NOTE: Eviolite cares about whether the Pokémon itself can evolve, which
    #       means it also cares about the Pokémon's form. Some forms cannot
    #       evolve even if the species generally can, and such forms are not
    #       affected by Eviolite.
    if target.pokemon.species_data.get_evolutions(true).length > 0 || (target.pokemon.species_data.id_number >= 1000099 && !target.pbOwnedByPlayer?) || target.isFusionOf(:RAICHU)
      mults[:defense_multiplier] *= 1.1
    end
  }
)

BattleHandlers::DamageCalcTargetItem.add(:EVIOLITE,
  proc { |item,target,user,move,mults,baseDmg,type|
    # NOTE: Eviolite cares about whether the Pokémon itself can evolve, which
    #       means it also cares about the Pokémon's form. Some forms cannot
    #       evolve even if the species generally can, and such forms are not
    #       affected by Eviolite.
    if target.pokemon.species_data.get_evolutions(true).length > 0 || (target.pokemon.species_data.id_number >= 1000099 && !target.pbOwnedByPlayer?) || target.isFusionOf(:RAICHU)
      mults[:defense_multiplier] *= 1.5
    end
    mults[:defense_multiplier] *= 1.2 if target.isFusionOf(:DUSKNOIR)
  }
)

BattleHandlers::DamageCalcTargetItem.copy(:EVIOLITE,:REAPERCLOTH)

BattleHandlers::DamageCalcTargetItem.add(:SHADES,
  proc { |item,target,user,move,mults,baseDmg,type|
    # NOTE: Eviolite cares about whether the Pokémon itself can evolve, which
    #       means it also cares about the Pokémon's form. Some forms cannot
    #       evolve even if the species generally can, and such forms are not
    #       affected by Eviolite.
    if target.pokemon.species_data.get_evolutions(true).length > 0 || (target.pokemon.species_data.id_number >= 1000099 && !target.pbOwnedByPlayer?) || target.isFusionOf(:RAICHU) || target.isFusionOf(:TYRANTRUM)
      mults[:defense_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcTargetItem.add(:SOFTSAND,
  proc { |item,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.5 if target.isFusionOf(:CACTURNE)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:EVERSTONEPLUS,
  proc { |item,target,user,move,mults,baseDmg,type|
    # NOTE: Eviolite cares about whether the Pokémon itself can evolve, which
    #       means it also cares about the Pokémon's form. Some forms cannot
    #       evolve even if the species generally can, and such forms are not
    #       affected by Eviolite.
    if target.pokemon.species_data.get_evolutions(true).length > 0 || (target.pokemon.species_data.id_number >= 1000099 && !target.pbOwnedByPlayer?) || target.isFusionOf(:RAICHU)
      mults[:defense_multiplier] *= 1.2
    end
  }
)

BattleHandlers::DamageCalcTargetItem.add(:WEIRDORB,
  proc { |item,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.2
  }
)

BattleHandlers::DamageCalcTargetItem.add(:OVALSTONE,
  proc { |item,target,user,move,mults,baseDmg,type|
    if move.physicalMove? && target.pokemon.species_data.get_evolutions(true).length > 0 || (target.pokemon.species_data.id_number >= 1000099 && !target.pbOwnedByPlayer?) || target.isFusionOf(:RAICHU)
      mults[:defense_multiplier] *= 1.75
    end
  }
)

BattleHandlers::DamageCalcTargetItem.add(:UPGRADE,
  proc { |item,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.5 if target.isFusionOf(:PORYGON, false)
    mults[:defense_multiplier] *= 1.5 if target.isFusionOf(:PORYGON2)
    mults[:defense_multiplier] *= 1.5 if target.isFusionOf(:PORYGONZ, false)
    mults[:defense_multiplier] *= 1.5 if target.pokemon.species_data.id_number >= 1000099 && !target.pbOwnedByPlayer?
  }
)

BattleHandlers::DamageCalcTargetItem.add(:LUCKYPUNCH,
  proc { |item,target,user,move,mults,baseDmg,type|
    if move.specialMove?
      mults[:defense_multiplier] *= 1.5 if target.isFusionOf(:HAPPINY)
      mults[:defense_multiplier] *= 1.5 if target.isFusionOf(:CHANSEY)
    end
  }
)

BattleHandlers::DamageCalcTargetItem.add(:PROTECTOR,
  proc { |item,target,user,move,mults,baseDmg,type|
    if move.physicalMove?
      mults[:defense_multiplier] *= 1.5 if target.isFusionOf(:RHYHORN)
      mults[:defense_multiplier] *= 1.5 if target.isFusionOf(:RHYDON)
      mults[:defense_multiplier] *= 1.5 if target.isFusionOf(:RHYPERIOR)
    end
  }
)

BattleHandlers::DamageCalcTargetItem.add(:DRAGONSCALE,
  proc { |item,target,user,move,mults,baseDmg,type|
    mults[:defense_multiplier] *= 1.2 if target.isFusionOf(:HORSEA)
    mults[:defense_multiplier] *= 1.2 if target.isFusionOf(:SEADRA)
    mults[:defense_multiplier] *= 1.2 if target.isFusionOf(:KINGDRA)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:BLACKGLASSES,
  proc { |item,target,user,move,mults,baseDmg,type|
    if target.isFusionOf(:TYRANTRUM) || target.isFusionOf(:HOTDINO)
      mults[:defense_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcTargetItem.add(:HABANBERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:DRAGON,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:KASIBBERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:GHOST,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:KEBIABERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:POISON,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:METALPOWDER,
  proc { |item,target,user,move,mults,baseDmg,type|
    if target.isFusionOf(:DITTO)
      mults[:defense_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcTargetItem.add(:MODIFIEDBOOSTERENERGY,
  proc { |item,target,user,move,mults,baseDmg,type|
    paradoxes = [PARADOXLIST.keys(), PARADOXLIST.values()].flatten.uniq
    next unless paradoxes.include?(target.species) || (getDexNumberForSpecies(target.species) < 1000000 && (paradoxes.include?(GameData::Species.get(getBodyIDNormalized(target.species)).species) || paradoxes.include?(GameData::Species.get(getHeadIDNormalized(target.species)).species))) || (target.pokemon.species_data.id_number >= 1000099 && !target.pbOwnedByPlayer?)
    stats = [target.attack, target.defense, target.spatk, target.spdef, target.speed]
    stats.each_with_index do |stat,i|
      if stat >= stats.max
        mults[:defense_multiplier] *= 1.3 if (i == 1 && move.physicalMove?) || (i == 3 && move.specialMove?)
        break
      end
    end
  }
)

BattleHandlers::DamageCalcTargetItem.add(:OCCABERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:FIRE,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:PASSHOBERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:WATER,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:PAYAPABERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:PSYCHIC,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:RINDOBERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:GRASS,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:ROSELIBERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:FAIRY,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:SHUCABERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:GROUND,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:SOULDEW,
  proc { |item,target,user,move,mults,baseDmg,type|
    next if Settings::SOUL_DEW_POWERS_UP_TYPES
    next if !target.isFusionOf(:LATIAS) && !target.isFusionOf(:LATIOS) && ![:MEGALATIAS, :MEGALATIOS, :MEGAB378H379, :MEGAB379H378].include?(user.species)
    if move.specialMove? && !user.battle.rules["souldewclause"]
      mults[:defense_multiplier] *= 1.5
    end
  }
)

BattleHandlers::DamageCalcTargetItem.add(:TANGABERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:BUG,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:WACANBERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:ELECTRIC,type,target,mults)
  }
)

BattleHandlers::DamageCalcTargetItem.add(:YACHEBERRY,
  proc { |item,target,user,move,mults,baseDmg,type|
    pbBattleTypeWeakingBerry(:ICE,type,target,mults)
  }
)

#===============================================================================
# CriticalCalcUserItem handlers
#===============================================================================

BattleHandlers::CriticalCalcUserItem.add(:LUCKYPUNCH,
  proc { |item,user,target,c|
    c += 1 if user.isFusionOf(:HAPPINY)
    c += 1 if user.isFusionOf(:CHANSEY)
    c += 1 if user.isFusionOf(:BLISSEY)
    c += 1
    next c
  }
)

BattleHandlers::CriticalCalcUserItem.add(:RAZORCLAW,
  proc { |item,user,target,c|
    next c+1
  }
)

BattleHandlers::CriticalCalcUserItem.copy(:RAZORCLAW,:SCOPELENS, :AQUAKNIFE)

BattleHandlers::CriticalCalcUserItem.add(:STICK,
  proc { |item,user,target,c|
    next c + 2 if user.isFusionOf(:FARFETCHD) || user.isFusionOf(:KANTOSIRFETCHD) || user.isFusionOf(:GALARFARFETCHD) || user.isFusionOf(:SIRFETCHD) || user.isFusionOf(:VOCALLEEK) || user.isFusionOf(:VOCALCELL) || (user.pokemon.species_data.id_number >= 1000099 && !user.pbOwnedByPlayer?)
  }
)

BattleHandlers::CriticalCalcUserItem.add(:DRAGONSCALE,
  proc { |item,user,target,c|
    c += 1 if user.isFusionOf(:HORSEA)
    c += 1 if user.isFusionOf(:SEADRA)
    c += 1 if user.isFusionOf(:KINGDRA)
    next c
  }
)

BattleHandlers::CriticalCalcUserItem.add(:THELENS,
  proc { |item,user,target,c|
    if (target.battle.choices[target.index][0]!=:UseMove &&
       target.battle.choices[target.index][0]!=:Shift) ||
       target.movedThisRound?
      c += 50
    end
    next c
  }
)


#===============================================================================
# CriticalCalcTargetItem handlers
#===============================================================================

# There aren't any!

#===============================================================================
# TargetItemOnHit handlers
#===============================================================================

BattleHandlers::TargetItemOnHit.add(:ABSORBBULB,
  proc { |item,target,user,move,battle|
    next if move.calcType != :WATER
    next if !target.pbCanRaiseStatStage?(:SPECIAL_ATTACK,target)
    battle.pbCommonAnimation("UseItem",target)
    target.pbRaiseStatStageByCause(:SPECIAL_ATTACK,1,target,target.itemName)
    target.pbHeldItemTriggered(item)
  }
)

BattleHandlers::TargetItemOnHit.add(:AIRBALLOON,
  proc { |item,target,user,move,battle|
    battle.pbDisplay(_INTL("{1}'s {2} popped!",target.pbThis,target.itemName))
    target.pbConsumeItem(false,true)
    target.pbSymbiosis
  }
)

BattleHandlers::TargetItemOnHit.add(:BUNDLEOFBALLOONS,
  proc { |item,target,user,move,battle|
    if move.type == :FIRE && (!battle.pbCheckGlobalAbility([:DAMP, :DAMPPLUS]) || battle.moldBreaker)
      battle.pbDisplay(_INTL("{1}'s balloons exploded!",target.pbThis))
      if target.takesIndirectDamage?(PokeBattle_SceneConstants::USE_ABILITY_SPLASH)
        battle.scene.pbDamageAnimation(target)
        target.pbReduceHP(user.totalhp/4,false)
      end
      if target.pbCanBurn?(nil,false)
        target.pbBurn(nil,_INTL("{1} was burned by the explosion!",target.pbThis,target.itemName))
      end
      target.pbConsumeItem(false,true)
      target.pbSymbiosis
    else
      battle.pbDisplay(_INTL("One of {1}'s balloons popped!",target.pbThis,target.itemName))
    end
  }
)

BattleHandlers::TargetItemOnHit.add(:CELLBATTERY,
  proc { |item,target,user,move,battle|
    next if move.calcType != :ELECTRIC
    next if !target.pbCanRaiseStatStage?(:ATTACK,target)
    battle.pbCommonAnimation("UseItem",target)
    target.pbRaiseStatStageByCause(:ATTACK,1,target,target.itemName)
    target.pbHeldItemTriggered(item)
  }
)

BattleHandlers::TargetItemOnHit.add(:ENIGMABERRY,
  proc { |item,target,user,move,battle|
    next if target.damageState.substitute || target.damageState.disguise
    next if !Effectiveness.super_effective?(target.damageState.typeMod)
    if BattleHandlers.triggerTargetItemOnHitPositiveBerry(item,target,battle,false)
      target.pbHeldItemTriggered(item)
    end
  }
)

BattleHandlers::TargetItemOnHit.add(:JABOCABERRY,
  proc { |item,target,user,move,battle|
    next if !target.canConsumeBerry?
    next if !move.physicalMove?
    next if !user.takesIndirectDamage?
    battle.pbCommonAnimation("EatBerry",target)
    battle.scene.pbDamageAnimation(user)
    user.pbReduceHP(user.totalhp/8,false)
    battle.pbDisplay(_INTL("{1} consumed its {2} and hurt {3}!",target.pbThis,
       target.itemName,user.pbThis(true)))
    target.pbHeldItemTriggered(item)
  }
)

# NOTE: Kee Berry supposedly shouldn't trigger if the user has Sheer Force, but
#       I'm ignoring this. Weakness Policy has the same kind of effect and
#       nowhere says it should be stopped by Sheer Force. I suspect this
#       stoppage is either a false report that no one ever corrected, or an
#       effect that later changed and wasn't noticed.
BattleHandlers::TargetItemOnHit.add(:KEEBERRY,
  proc { |item,target,user,move,battle|
    next if !move.physicalMove?
    if BattleHandlers.triggerTargetItemOnHitPositiveBerry(item,target,battle,false)
      target.pbHeldItemTriggered(item)
    end
  }
)

BattleHandlers::TargetItemOnHit.add(:LUMINOUSMOSS,
  proc { |item,target,user,move,battle|
    next if move.calcType != :WATER
    next if !target.pbCanRaiseStatStage?(:SPECIAL_DEFENSE,target)
    battle.pbCommonAnimation("UseItem",target)
    target.pbRaiseStatStageByCause(:SPECIAL_DEFENSE,1,target,target.itemName)
    target.pbHeldItemTriggered(item)
  }
)

# NOTE: Maranga Berry supposedly shouldn't trigger if the user has Sheer Force,
#       but I'm ignoring this. Weakness Policy has the same kind of effect and
#       nowhere says it should be stopped by Sheer Force. I suspect this
#       stoppage is either a false report that no one ever corrected, or an
#       effect that later changed and wasn't noticed.
BattleHandlers::TargetItemOnHit.add(:MARANGABERRY,
  proc { |item,target,user,move,battle|
    next if !move.specialMove?
    if BattleHandlers.triggerTargetItemOnHitPositiveBerry(item,target,battle,false)
      target.pbHeldItemTriggered(item)
    end
  }
)

BattleHandlers::TargetItemOnHit.add(:ROCKYHELMET,
  proc { |item,target,user,move,battle|
    next if !move.pbContactMove?(user) || !user.affectedByContactEffect?
    next if !user.takesIndirectDamage?
    battle.scene.pbDamageAnimation(user)
    user.pbReduceHP(user.totalhp/6,false)
    battle.pbDisplay(_INTL("{1} was hurt by the {2}!",user.pbThis,target.itemName))
  }
)

BattleHandlers::TargetItemOnHit.add(:BARB,
  proc { |item,target,user,move,battle|
    next if !user.takesIndirectDamage?
    battle.scene.pbDamageAnimation(user)
    user.pbReduceHP(user.totalhp/6,false)
    battle.pbDisplay(_INTL("{1} was hurt by the {2}!",user.pbThis,target.itemName))
  }
)

BattleHandlers::TargetItemOnHit.add(:ROWAPBERRY,
  proc { |item,target,user,move,battle|
    next if !target.canConsumeBerry?
    next if !move.specialMove?
    next if !user.takesIndirectDamage?
    battle.pbCommonAnimation("EatBerry",target)
    battle.scene.pbDamageAnimation(user)
    user.pbReduceHP(user.totalhp/8,false)
    battle.pbDisplay(_INTL("{1} consumed its {2} and hurt {3}!",target.pbThis,
       target.itemName,user.pbThis(true)))
    target.pbHeldItemTriggered(item)
  }
)

BattleHandlers::TargetItemOnHit.add(:SNOWBALL,
  proc { |item,target,user,move,battle|
    next if move.calcType != :ICE
    next if !target.pbCanRaiseStatStage?(:ATTACK,target)
    battle.pbCommonAnimation("UseItem",target)
    target.pbRaiseStatStageByCause(:ATTACK,1,target,target.itemName)
    target.pbHeldItemTriggered(item)
  }
)

BattleHandlers::TargetItemOnHit.add(:STICKYBARB,
  proc { |item,target,user,move,battle|
    next if !move.pbContactMove?(user) || !user.affectedByContactEffect?
    next if user.fainted? || user.item
    user.item = target.item
    target.item = nil
    target.effects[PBEffects::Unburden] = true
    if battle.wildBattle? && !user.opposes?
      if !user.initialItem && target.initialItem==user.item
        user.setInitialItem(user.item)
        target.setInitialItem(nil)
      end
    end
    battle.pbDisplay(_INTL("{1}'s {2} was transferred to {3}!",
       target.pbThis,user.itemName,user.pbThis(true)))
  }
)

BattleHandlers::TargetItemOnHit.add(:WEAKNESSPOLICY,
  proc { |item,target,user,move,battle|
    next if target.damageState.disguise
    next if !Effectiveness.super_effective?(target.damageState.typeMod)
    next if !target.pbCanRaiseStatStage?(:ATTACK,target) &&
            !target.pbCanRaiseStatStage?(:SPECIAL_ATTACK,target)
    battle.pbCommonAnimation("UseItem",target)
    showAnim = true
    if target.pbCanRaiseStatStage?(:ATTACK,target)
      target.pbRaiseStatStageByCause(:ATTACK,2,target,target.itemName,showAnim)
      showAnim = false
    end
    if target.pbCanRaiseStatStage?(:SPECIAL_ATTACK,target)
      target.pbRaiseStatStageByCause(:SPECIAL_ATTACK,2,target,target.itemName,showAnim)
    end
    target.pbHeldItemTriggered(item)
  }
)

#===============================================================================
# TargetItemOnHitPositiveBerry handlers
# NOTE: This is for berries that have an effect when Pluck/Bug Bite/Fling
#       forces their use.
#===============================================================================

BattleHandlers::TargetItemOnHitPositiveBerry.add(:ENIGMABERRY,
  proc { |item,battler,battle,forced|
    next false if !battler.canHeal?
    next false if !forced && !battler.canConsumeBerry?
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    battler.pbRecoverHP(battler.totalhp/4)
    if forced
      battle.pbDisplay(_INTL("{1}'s HP was restored.",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1} restored its health using its {2}!",battler.pbThis,
         itemName))
    end
    next true
  }
)

BattleHandlers::TargetItemOnHitPositiveBerry.add(:KEEBERRY,
  proc { |item,battler,battle,forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if !battler.pbCanRaiseStatStage?(:DEFENSE,battler)
    itemName = GameData::Item.get(item).name
    if !forced
      battle.pbCommonAnimation("EatBerry",battler)
      next battler.pbRaiseStatStageByCause(:DEFENSE,1,battler,itemName)
    end
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}")
    next battler.pbRaiseStatStage(:DEFENSE,1,battler)
  }
)

BattleHandlers::TargetItemOnHitPositiveBerry.add(:MARANGABERRY,
  proc { |item,battler,battle,forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if !battler.pbCanRaiseStatStage?(:SPECIAL_DEFENSE,battler)
    itemName = GameData::Item.get(item).name
    if !forced
      battle.pbCommonAnimation("EatBerry",battler)
      next battler.pbRaiseStatStageByCause(:SPECIAL_DEFENSE,1,battler,itemName)
    end
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}")
    next battler.pbRaiseStatStage(:SPECIAL_DEFENSE,1,battler)
  }
)

#===============================================================================
# TargetItemAfterMoveUse handlers
#===============================================================================

BattleHandlers::TargetItemAfterMoveUse.add(:EJECTBUTTON,
  proc { |item,battler,user,move,switched,battle|
    next if battle.pbAllFainted?(battler.idxOpposingSide)
    next if !battle.pbCanChooseNonActive?(battler.index)
    battle.pbCommonAnimation("UseItem",battler)
    battle.pbDisplay(_INTL("{1} is switched out with the {2}!",battler.pbThis,battler.itemName))
    battler.pbConsumeItem(true,false)
    newPkmn = battle.pbGetReplacementPokemonIndex(battler.index)   # Owner chooses
    next if newPkmn<0
    battle.pbRecallAndReplace(battler.index,newPkmn)
    battle.pbClearChoice(battler.index)   # Replacement Pokémon does nothing this round
    switched.push(battler.index)
    unlockClass(:JUGGLER) if battler.pbOwnedByPlayer? && !$PokemonGlobal.towervalues.nil?
  }
)

BattleHandlers::TargetItemAfterMoveUse.add(:REDCARD,
  proc { |item,battler,user,move,switched,battle|
    next if user.fainted? || switched.include?(user.index)
    newPkmn = battle.pbGetReplacementPokemonIndex(user.index,true)   # Random
    next if newPkmn<0
    battle.pbCommonAnimation("UseItem",battler)
    battle.pbDisplay(_INTL("{1} held up its {2} against {3}!",
       battler.pbThis,battler.itemName,user.pbThis(true)))
    battler.pbConsumeItem
    next if user.effects[PBEffects::Commander]
    next if user.isDynamaxed?
    battle.pbRecallAndReplace(user.index, newPkmn, true)
    battle.pbDisplay(_INTL("{1} was dragged out!",user.pbThis))
    battle.pbClearChoice(user.index)   # Replacement Pokémon does nothing this round
    switched.push(user.index)
  }
)

BattleHandlers::TargetItemAfterMoveUse.add(:DEKUNUT,
  proc { |item,battler,user,move,switched,battle|
    next if user.fainted? || switched.include?(user.index)
    next if !user.pbCanLowerStatStage?(:ACCURACY, target)
    battle.pbCommonAnimation("UseItem",target)
    user.pbLowerStatStage(:ACCURACY,1,target)
    target.pbConsumeItem
  }
)

#===============================================================================
# UserItemAfterMoveUse handlers
#===============================================================================

BattleHandlers::UserItemAfterMoveUse.add(:ENDERPEARL,
  proc { |item,user,targets,move,numHits,battle|
    next if battle.pbAllFainted?(user.idxOpposingSide)
    next if !battle.pbCanChooseNonActive?(user.index)
    battle.pbCommonAnimation("UseItem",user)
    battle.pbDisplay(_INTL("{1} is switched out with the {2}!",user.pbThis,user.itemName))
    user.pbConsumeItem(true,false)
    newPkmn = battle.pbGetReplacementPokemonIndex(user.index)   # Owner chooses
    next if newPkmn<0
    battle.pbRecallAndReplace(user.index,newPkmn)
    battle.pbClearChoice(user.index)   # Replacement Pokémon does nothing this round
    unlockClass(:JUGGLER) if user.pbOwnedByPlayer? && !$PokemonGlobal.towervalues.nil?
  }
)

BattleHandlers::UserItemAfterMoveUse.add(:LIFEORB,
  proc { |item,user,targets,move,numHits,battle|
    next if !user.takesIndirectDamage?
    next if !move.pbDamagingMove? || numHits==0
    hitBattler = false
    targets.each do |b|
      hitBattler = true if !b.damageState.unaffected && !b.damageState.substitute
      break if hitBattler
    end
    next if !hitBattler
    PBDebug.log("[Item triggered] #{user.pbThis}'s #{user.itemName} (recoil)")
    user.pbReduceHP(user.totalhp/10)
    battle.pbDisplay(_INTL("{1} lost some of its HP!",user.pbThis))
    user.pbItemHPHealCheck
    user.pbFaint if user.fainted?
  }
)

BattleHandlers::UserItemAfterMoveUse.copy(:LIFEORB,:GOLDENCHICKEN)

BattleHandlers::UserItemAfterMoveUse.add(:THROATSPRAY,
  proc { |item,user,targets,move,numHits,battle|
    next false if !move.soundMove?
    next false if !user.pbCanRaiseStatStage?(:SPECIAL_ATTACK,user)
    itemName = GameData::Item.get(item).name
    battle.pbCommonAnimation("UseItem",user)
    user.pbRemoveItem()
    next user.pbRaiseStatStageByCause(:SPECIAL_ATTACK,1,user,itemName)
  }
)

BattleHandlers::UserItemAfterMoveUse.add(:SHELLBELL,
  proc { |item,user,targets,move,numHits,battle|
    next if !user.canHeal?
    totalDamage = 0
    targets.each { |b| totalDamage += b.damageState.totalHPLost }
    next if totalDamage<=0
    user.pbRecoverHP(totalDamage/8)
    battle.pbDisplay(_INTL("{1} restored a little HP using its {2}!",
       user.pbThis,user.itemName))
  }
)

BattleHandlers::UserItemAfterMoveUse.copy(:SHELLBELL,:LIFEBELL)

BattleHandlers::UserItemAfterMoveUse.add(:BEEGSUCK,
  proc { |item,user,targets,move,numHits,battle|
    next if !user.canHeal?
    totalDamage = 0
    targets.each { |b| totalDamage += b.damageState.totalHPLost }
    next if totalDamage<=0
    user.pbRecoverHP([totalDamage*0.4, 1].max)
    battle.pbDisplay(_INTL("{1} restored a beeg amount of HP using its {2}!",
       user.pbThis,user.itemName))
  }
)

BattleHandlers::UserItemAfterMoveUse.add(:MAGMARIZER,
  proc { |item,user,targets,move,numHits,battle|
    next if !user.canHeal?
    next unless user.isFusionOf([:MAGBY, :MAGMAR, :MAGMORTAR])
    totalDamage = 0
    targets.each { |b| totalDamage += b.damageState.totalHPLost }
    next if totalDamage<=0
    user.pbRecoverHP(totalDamage/8)
    battle.pbDisplay(_INTL("{1} restored a little HP using its {2}!",
       user.pbThis,user.itemName))
  }
)

BattleHandlers::UserItemAfterMoveUse.add(:ELECTIRIZER,
  proc { |item,user,targets,move,numHits,battle|
    next if !user.canHeal?
    next unless user.isFusionOf([:ELEKID, :ELECTABUZZ, :ELECTIVIRE])
    next unless move.punchingMove?
    totalDamage = 0
    targets.each { |b| totalDamage += b.damageState.totalHPLost }
    next if totalDamage<=0
    user.pbRecoverHP(totalDamage/2)
    battle.pbDisplay(_INTL("{1} restored HP using its {2}!",
       user.pbThis,user.itemName))
  }
)

#===============================================================================
# EndOfMoveItem handlers
#===============================================================================

BattleHandlers::EndOfMoveItem.add(:LEPPABERRY,
  proc { |item,battler,battle,forced|
    next false if !forced && !battler.canConsumeBerry?
    found = []
    battler.pokemon.moves.each_with_index do |m,i|
      next if m.total_pp<=0 || m.pp==m.total_pp
      next if !forced && m.pp>0
      found.push(i)
    end
    next false if found.length==0
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry",battler) if !forced
    choice = found[battle.pbRandom(found.length)]
    pkmnMove = battler.pokemon.moves[choice]
    if pkmnMove.total_pp == 1 && battler.pbOwnedByPlayer?
      battle.pbDisplay("Nuh uh.")
      next true
    end
    pkmnMove.pp += 10
    pkmnMove.pp = pkmnMove.total_pp if pkmnMove.pp>pkmnMove.total_pp
    battler.moves[choice].pp = pkmnMove.pp
    moveName = pkmnMove.name
    if forced
      battle.pbDisplay(_INTL("{1} restored its {2}'s PP.",battler.pbThis,moveName))
    else
      battle.pbDisplay(_INTL("{1}'s {2} restored its {3}'s PP!",battler.pbThis,itemName,moveName))
    end
    next true
  }
)

#===============================================================================
# EndOfMoveStatRestoreItem handlers
#===============================================================================

BattleHandlers::EndOfMoveStatRestoreItem.add(:WHITEHERB,
  proc { |item,battler,battle,forced|
    reducedStats = false
    GameData::Stat.each_battle do |s|
      next if battler.stages[s.id] >= 0
      battler.stages[s.id] = 0
      reducedStats = true
    end
    next false if !reducedStats
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("UseItem",battler) if !forced
    if forced
      battle.pbDisplay(_INTL("{1}'s status returned to normal!",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1} returned its status to normal using its {2}!",
         battler.pbThis,itemName))
    end
    next true
  }
)

BattleHandlers::EndOfMoveStatRestoreItem.copy(:WHITEHERB,:SAGE)

BattleHandlers::EndOfMoveStatRestoreItem.add(:DRAGONSCALE,
  proc { |item,battler,battle,forced|
    reducedStats = false
    GameData::Stat.each_battle do |s|
      next if battler.stages[s.id] >= 0
      battler.stages[s.id] = 0
      reducedStats = true
    end
    next false if !reducedStats
    next false unless battler.isFusionOf([:HORSEA, :SEADRA, :KINGDRA])
    next false if battler.pokemon.battlevariables[:dragonscale]
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}") if forced
    battle.pbCommonAnimation("UseItem",battler) if !forced
    if forced
      battle.pbDisplay(_INTL("{1}'s status returned to normal!",battler.pbThis))
    else
      battle.pbDisplay(_INTL("{1} returned its status to normal using its {2}!",
         battler.pbThis,itemName))
    end
    battler.pokemon.battlevariables[:dragonscale] = true
    next false
  }
)

#===============================================================================
# ExpGainModifierItem handlers
#===============================================================================

BattleHandlers::ExpGainModifierItem.add(:LUCKYEGG,
  proc { |item,battler,exp|
    next exp*3/2
  }
)

#===============================================================================
# EVGainModifierItem handlers
#===============================================================================

BattleHandlers::EVGainModifierItem.add(:MACHOBRACE,
  proc { |item,battler,evYield|
    evYield.each_key { |stat| evYield[stat] *= 2 }
  }
)

BattleHandlers::EVGainModifierItem.add(:POWERANKLET,
  proc { |item,battler,evYield|
    evYield[:SPEED] += 4
  }
)

BattleHandlers::EVGainModifierItem.add(:POWERBAND,
  proc { |item,battler,evYield|
    evYield[:SPECIAL_DEFENSE] += 4
  }
)

BattleHandlers::EVGainModifierItem.add(:POWERBELT,
  proc { |item,battler,evYield|
    evYield[:DEFENSE] += 4
  }
)

BattleHandlers::EVGainModifierItem.add(:POWERBRACER,
  proc { |item,battler,evYield|
    evYield[:ATTACK] += 4
  }
)

BattleHandlers::EVGainModifierItem.add(:POWERLENS,
  proc { |item,battler,evYield|
    evYield[:SPECIAL_ATTACK] += 4
  }
)

BattleHandlers::EVGainModifierItem.add(:POWERWEIGHT,
  proc { |item,battler,evYield|
    evYield[:HP] += 4
  }
)

#===============================================================================
# WeatherExtenderItem handlers
#===============================================================================

BattleHandlers::WeatherExtenderItem.add(:DAMPROCK,
  proc { |item,battler,weather,duration,battle|
    next 3 if weather == :Rain || weather == :HeavyRain
  }
)

BattleHandlers::WeatherExtenderItem.copy(:DAMPROCK,:DRAGONSCALE)

BattleHandlers::WeatherExtenderItem.add(:HEATROCK,
  proc { |item,battler,weather,duration,battle|
    next 3 if weather == :Sun || weather == :HarshSun
  }
)

BattleHandlers::WeatherExtenderItem.add(:PRIMALROCK,
  proc { |item,battler,weather,duration,battle|
    next 3 if [:Rain, :HeavyRain, :Sun, :HarshSun, :Sandstorm, :IntenseSand].include?(weather)
  }
)


BattleHandlers::WeatherExtenderItem.add(:ICYROCK,
  proc { |item,battler,weather,duration,battle|
    next 3 if weather == :Hail || weather == :Snow
  }
)

BattleHandlers::WeatherExtenderItem.add(:SMOOTHROCK,
  proc { |item,battler,weather,duration,battle|
    next 3 if [:Sandstorm, :IntenseSand].include?(weather)
  }
)

BattleHandlers::WeatherExtenderItem.add(:DESERTEDROCK,
  proc { |item,battler,weather,duration,battle|
    next 3 if [:Hail, :Snow, :Sandstorm, :IntenseSand].include?(weather)
  }
)

#===============================================================================
# TerrainExtenderItem handlers
#===============================================================================

BattleHandlers::TerrainExtenderItem.add(:TERRAINEXTENDER,
  proc { |item,battler,terrain,duration,battle|
    next 3
  }
)

#===============================================================================
# TerrainStatBoostItem handlers
#===============================================================================

BattleHandlers::TerrainStatBoostItem.add(:ELECTRICSEED,
  proc { |item,battler,battle|
    next false if battle.field.terrain != :Electric
    next false if !battler.pbCanRaiseStatStage?(:DEFENSE,battler)
    itemName = GameData::Item.get(item).name
    battle.pbCommonAnimation("UseItem",battler)
    next battler.pbRaiseStatStageByCause(:DEFENSE,1,battler,itemName)
  }
)

BattleHandlers::TerrainStatBoostItem.add(:GRASSYSEED,
  proc { |item,battler,battle|
    next false if battle.field.terrain != :Grassy
    next false if !battler.pbCanRaiseStatStage?(:DEFENSE,battler)
    itemName = GameData::Item.get(item).name
    battle.pbCommonAnimation("UseItem",battler)
    next battler.pbRaiseStatStageByCause(:DEFENSE,1,battler,itemName)
  }
)

BattleHandlers::TerrainStatBoostItem.add(:MISTYSEED,
  proc { |item,battler,battle|
    next false if battle.field.terrain != :Misty
    next false if !battler.pbCanRaiseStatStage?(:SPECIAL_DEFENSE,battler)
    itemName = GameData::Item.get(item).name
    battle.pbCommonAnimation("UseItem",battler)
    next battler.pbRaiseStatStageByCause(:SPECIAL_DEFENSE,1,battler,itemName)
  }
)

BattleHandlers::TerrainStatBoostItem.add(:PSYCHICSEED,
  proc { |item,battler,battle|
    next false if battle.field.terrain != :Psychic
    next false if !battler.pbCanRaiseStatStage?(:SPECIAL_DEFENSE,battler)
    itemName = GameData::Item.get(item).name
    battle.pbCommonAnimation("UseItem",battler)
    next battler.pbRaiseStatStageByCause(:SPECIAL_DEFENSE,1,battler,itemName)
  }
)

#===============================================================================
# EORHealingItem handlers
#===============================================================================

BattleHandlers::EORHealingItem.add(:BLACKSLUDGE,
  proc { |item,battler,battle|
    if battler.pbHasType?(:POISON)
      next if !battler.canHeal?
      battle.pbCommonAnimation("UseItem",battler)
      battler.pbRecoverHP(battler.totalhp/16)
      battle.pbDisplay(_INTL("{1} restored a little HP using its {2}!",
         battler.pbThis,battler.itemName))
    elsif battler.takesIndirectDamage?
      oldHP = battler.hp
      battle.pbCommonAnimation("UseItem",battler)
      battler.pbReduceHP(battler.totalhp/8)
      battle.pbDisplay(_INTL("{1} is hurt by its {2}!",battler.pbThis,battler.itemName))
      battler.pbItemHPHealCheck
      battler.pbAbilitiesOnDamageTaken(oldHP)
      battler.pbFaint if battler.fainted?
    end
  }
)

BattleHandlers::EORHealingItem.add(:LEFTOVERS,
  proc { |item,battler,battle|
    next if !battler.canHeal?
    battle.pbCommonAnimation("UseItem",battler)
    battler.pbRecoverHP(battler.totalhp/16)
    battle.pbDisplay(_INTL("{1} restored a little HP using its {2}!",
       battler.pbThis,battler.itemName))
  }
)

BattleHandlers::EORHealingItem.copy(:LEFTOVERS,:HEALRIBBON)

BattleHandlers::EORHealingItem.add(:ENDCRYSTAL,
  proc { |item,battler,battle|
    battle.battlers.each do |b|
      next if !b.isFusionOf(:ENDERDRAGON)
      next if !b.canHeal?
      battle.pbCommonAnimation("UseItem",battler)
      b.pbRecoverHP(b.totalhp/8)
      battle.pbDisplay(_INTL("{1} restored HP using a {2}!",
         b.pbThis,b.itemName))
    end
  }
)

BattleHandlers::EORHealingItem.add(:PROTECTOR,
  proc { |item,battler,battle|
    next if !battler.canHeal?
    next unless battler.isFusionOf([:RHYHORN, :RHYDON, :RHYPERIOR])
    battle.pbCommonAnimation("UseItem",battler)
    battler.pbRecoverHP(battler.totalhp/16)
    battle.pbDisplay(_INTL("{1} restored a little HP using its {2}!",
       battler.pbThis,battler.itemName))
  }
)

BattleHandlers::EORHealingItem.add(:BUNDLEOFBALLOONS,
  proc { |item,battler,battle|
    next if !battler.canHeal?
    battle.pbCommonAnimation("UseItem",battler)
    battler.pbRecoverHP(battler.totalhp/24)
    battle.pbDisplay(_INTL("{1} restored a little HP using its {2}!",
       battler.pbThis,battler.itemName))
  }
)

#===============================================================================
# EOREffectItem handlers
#===============================================================================

BattleHandlers::EOREffectItem.add(:BADAPPLE,
  proc { |item,battler,battle|
    battle.pbCommonAnimation("UseItem",battler)
    battler.eachOpposing do |opponent|
      opponent.pbReduceHP(opponent.totalhp/16,false)
      battle.pbDisplay(_INTL("{1} is hurt by the {2}!",opponent.pbThis,battler.itemName))
    end
  }
)

BattleHandlers::EOREffectItem.add(:FLAMEORB,
  proc { |item,battler,battle|
    next if !battler.pbCanBurn?(nil,false)
    battler.pbBurn(battler,_INTL("{1} was burned by the {2}!",battler.pbThis,battler.itemName))
  }
)

BattleHandlers::EOREffectItem.add(:STICKYBARB,
  proc { |item,battler,battle|
    next if !battler.takesIndirectDamage?
    oldHP = battler.hp
    battle.scene.pbDamageAnimation(battler)
    battler.pbReduceHP(battler.totalhp/8,false)
    battle.pbDisplay(_INTL("{1} is hurt by its {2}!",battler.pbThis,battler.itemName))
    battler.pbItemHPHealCheck
    battler.pbAbilitiesOnDamageTaken(oldHP)
    battler.pbFaint if battler.fainted?
  }
)

BattleHandlers::EOREffectItem.add(:TOXICORB,
  proc { |item,battler,battle|
    next if !battler.pbCanPoison?(nil,false)
    battler.pbPoison(battler,_INTL("{1} was badly poisoned by the {2}!",
       battler.pbThis,battler.itemName),true)
  }
)

BattleHandlers::EOREffectItem.add(:FROSTORB,
  proc { |item,battler,battle|
    next if !battler.pbCanFreeze?(nil,false)
    battler.pbFreeze(battler, _INTL("{1} got frostbite by the {2}!",
       battler.pbThis,battler.itemName))
  }
)

BattleHandlers::EOREffectItem.add(:SHOCKORB,
  proc { |item,battler,battle|
    next if !battler.pbCanParalyze?(nil,false)
    battler.pbParalyze(battler,_INTL("{1} got paralyzed by the {2}!",
       battler.pbThis,battler.itemName))
  }
)

BattleHandlers::EOREffectItem.add(:SHUDDERORB,
  proc { |item,battler,battle|
    case rand(2)
    when 0
      next if !battler.pbCanPoison?(nil,false)
      battler.pbPoison(battler,_INTL("{1} was badly poisoned by the {2}!",
         battler.pbThis,battler.itemName),true)
    when 1
      next if !battler.pbCanParalyze?(nil,false)
      battler.pbParalyze(battler,_INTL("{1} got paralyzed by the {2}!",
         battler.pbThis,battler.itemName))
    end
  }
)

BattleHandlers::EOREffectItem.add(:WINCINGORB,
  proc { |item,battler,battle|
    case rand(2)
    when 0
      next if !battler.pbCanBurn?(nil,false)
      battler.pbBurn(battler,_INTL("{1} was burned by the {2}!",battler.pbThis,battler.itemName))
    when 1
      next if !battler.pbCanFreeze?(nil,false)
      battler.pbFreeze(battler, _INTL("{1} got frostbite by the {2}!",
         battler.pbThis,battler.itemName))
    end
  }
)

BattleHandlers::EOREffectItem.add(:DUBIOUSDISC,
  proc { |item,battler,battle|
    battler.pokemon.battlevariables[:dubiousdisc] = []
    types = [:NORMAL, :FIGHTING, :FLYING, :POISON, :GROUND, :ROCK, :BUG, :GHOST, :STEEL, :QMARKS, :FIRE, :WATER, :GRASS, :ELECTRIC, :PSYCHIC, :ICE, :DRAGON, :DARK, :FAIRY, :SOUND, :GUN]
    for i in 0..3
      battler.pokemon.battlevariables[:dubiousdisc].push(types.sample)
    end
  }
)

#===============================================================================
# CertainSwitchingUserItem handlers
#===============================================================================

BattleHandlers::CertainSwitchingUserItem.add(:SHEDSHELL,
  proc { |item,battler,battle|
    next true
  }
)

#===============================================================================
# TrappingTargetItem handlers
#===============================================================================

# There aren't any!


#===============================================================================
# ItemOnSwitchIn handlers
#===============================================================================

BattleHandlers::ItemOnSwitchIn.add(:AIRBALLOON,
  proc { |item,battler,battle|
    battle.pbDisplay(_INTL("{1} floats in the air with its {2}!",
       battler.pbThis,battler.itemName))
  }
)

BattleHandlers::ItemOnSwitchIn.copy(:AIRBALLOON, :BUNDLEOFBALLOONS, :FLIGHTLESSWINGSUIT)

BattleHandlers::ItemOnSwitchIn.add(:PYRITE,
  proc { |item,battler,battle|
    battle.pbDisplay(_INTL("{1} gained a mysterious aura from its {2}!",
       battler.pbThis,battler.itemName))
  }
)

BattleHandlers::ItemOnSwitchIn.add(:ILLEGALGUNPARTS,
  proc { |item,battler,battle|
    battle.pbDisplay(_INTL("{1} is brandishing an illegal Gun-Typing!",
       battler.pbThis,battler.itemName))
  }
)

BattleHandlers::ItemOnSwitchIn.add(:BERSERKGENE,
  proc { |item,battler,battle|
    battle.pbCommonAnimation("UseItem",battler)
    battler.pbConfuse(_INTL("{1} became confused due its {2}!",battler.pbThis, battler.itemName))
    battler.effects[PBEffects::Confusion] = 256 if battler.effects[PBEffects::Confusion] > 0
    battler.pbRaiseStatStageByCause(:ATTACK,2,battler,battler.itemName)
    battler.pbRemoveItem()
  }
)

BattleHandlers::ItemOnSwitchIn.add(:BERSERKBERRY,
  proc { |item,battler,battle|
    battle.pbCommonAnimation("UseItem",battler)
    battler.pbRaiseStatStageByCause(:ATTACK,1,battler,battler.itemName)
    battler.pbRaiseStatStageByCause(:SPECIAL_ATTACK,1,battler,battler.itemName)
    battler.pbRemoveItem()
  }
)

BattleHandlers::ItemOnSwitchIn.add(:HYPERGENE,
  proc { |item,battler,battle|
    battle.pbCommonAnimation("UseItem",battler)
    battler.pbConfuse(_INTL("{1} became confused due its {2}!",battler.pbThis, battler.itemName))
    battler.pbRaiseStatStageByCause(:SPECIAL_ATTACK,2,battler,battler.itemName)
    battler.pbRemoveItem()
  }
)

BattleHandlers::ItemOnSwitchIn.add(:BOOSTERENERGY,
  proc { |item,battler,battle|
    effect = nil
    effect = PBEffects::Protosynthesis if battler.hasActiveAbility?(:PROTOSYNTHESIS) && ![:Sun, :HarshSun].include?(battle.pbWeather)
    effect = PBEffects::QuarkDrive if battler.hasActiveAbility?(:QUARKDRIVE) && battle.field.terrain != :Electric
    if effect && battler.effects[effect] == 0 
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
          battler.effects[effect] = i + 11
          break
        end
      end
      battle.pbShowAbilitySplash(battler)
      battle.pbDisplay(_INTL("The Booster Energy was used up..."))
      battle.pbCommonAnimation("UseItem",battler)
      battler.pbRemoveItem()
      battle.pbDisplay(_INTL("{1} used its Booster Energy to activate Protosynthesis!",battler.pbThis))
      battle.pbHideAbilitySplash(battler)
    end
  }
)

BattleHandlers::ItemOnSwitchIn.add(:MODIFIEDBOOSTERENERGY,
  proc { |item,battler,battle|
    paradoxes = [PARADOXLIST.keys(), PARADOXLIST.values()].flatten.uniq
    next unless paradoxes.include?(battler.species) || (getDexNumberForSpecies(battler.species) < 1000000 && (paradoxes.include?(GameData::Species.get(getBodyIDNormalized(battler.species)).species) || paradoxes.include?(GameData::Species.get(getHeadIDNormalized(battler.species)).species))) || (battler.pokemon.species_data.id_number >= 1000099 && !battler.pbOwnedByPlayer?)
    battle.pbDisplay(_INTL("{1} activates its Modified Booster Energy!",battler.pbThis))
  }
)

BattleHandlers::ItemOnSwitchIn.add(:DEEPSEASCALE,
  proc { |item,battler,battle|
    battle.applyEffect(battler, battler, :AquaRing)
  }
)

BattleHandlers::ItemOnSwitchIn.add(:WHIPPEDDREAM,
  proc { |item,user,target,move,battle|
    next unless user.isFusionOf([:SLURPUFF, :SWIRLIX])
    battle.pbStartTerrain(user, :Misty)
    user.pbUseMove(:MISTYEXPLOSION)
  }
)

BattleHandlers::ItemOnSwitchIn.add(:SANDYORB,
  proc { |item,battler,battle|
    battle.pbCommonAnimation("UseItem",battler)
    battle.pbDisplay("#{battler.pbThis} used its Sandy Orb!")
    battle.pbStartWeather(battler,:Sandstorm,true)
    battler.pbRemoveItem()
  }
)

BattleHandlers::ItemOnSwitchIn.add(:SNOWORB,
  proc { |item,battler,battle|
    battle.pbCommonAnimation("UseItem",battler)
    battle.pbDisplay("#{battler.pbThis} used its Snow Orb!")
    battle.pbStartWeather(battler,:Snow,true)
    battler.pbRemoveItem()
  }
)

BattleHandlers::ItemOnSwitchIn.add(:GOLDENSEED,
  proc { |item,battler,battle|
    battle.pbCommonAnimation("UseItem",battler)
    battle.pbDisplay("#{battler.pbThis} ate its Golden Seed!")
    for i in 1..5 do
      battler.pokemon.level += 1
      battler.level += 1
      battler.pbUpdate(false)
      battle.scene.pbRefreshOne(battler.index)
      battle.pbCommonAnimation("LevelUp", battler)
      battle.pbDisplay(_INTL("{1} grew to Lv. {2}!", battler.name, battler.level))
    end
    battler.pbRemoveItem()
  }
)

BattleHandlers::ItemOnSwitchIn.add(:ENCHANTEDGOLDENAPPLE,
  proc { |item,battler,battle|
    battle.pbCommonAnimation("UseItem",battler)
    battle.pbDisplay("#{battler.pbThis} ate its Golden Apple!")
    battler.hpbars = 1 if battler.hpbars.nil?
    battler.hpbars += 1
    battler.pbRecoverHP(battler.totalhp)
    battler.pbRemoveItem()
  }
)

BattleHandlers::ItemOnSwitchIn.add(:SILVERWING,
  proc { |item,battler,battle|
    battler.pbTypes().each do |type|
      case type
      when :WATER
        battle.pbDisplay("The Silver Wing resonated with the user's type!")
        battle.pbStartWeather(battler,:Rain,true)
        break
      when :FIRE
        battle.pbDisplay("The Silver Wing resonated with the user's type!")
        battle.pbStartWeather(battler,:Sun,true)
        break
      when :GROUND,:ROCK
        battle.pbDisplay("The Silver Wing resonated with the user's type!")
        battle.pbStartWeather(battler,:Sandstorm,true)
        break
      when :ICE
        battle.pbDisplay("The Silver Wing resonated with the user's type!")
        battle.pbStartWeather(battler,:Hail,true)
        break
      end
    end
  }
)

BattleHandlers::ItemOnSwitchIn.add(:DUBIOUSDISC,
  proc { |item,battler,battle|
    battler.pokemon.battlevariables[:dubiousdisc] = []
    types = [:NORMAL, :FIGHTING, :FLYING, :POISON, :GROUND, :ROCK, :BUG, :GHOST, :STEEL, :QMARKS, :FIRE, :WATER, :GRASS, :ELECTRIC, :PSYCHIC, :ICE, :DRAGON, :DARK, :FAIRY, :SOUND, :GUN]
    for i in 0..3
      battler.pokemon.battlevariables[:dubiousdisc].push(types.sample)
    end
  }
)

BattleHandlers::ItemOnSwitchIn.add(:MUGORB,
  proc { |item,battler,battle|
    battle.pbCommonAnimation("UseItem",battler)
    battler.pbRemoveItem()
    battle.pbDisplay("#{battler.pbThis} used its Mug Orb!")
    oldLastRoundMoved = battler.lastRoundMoved
    battler.pbUseMoveSimple(:THIEF)
    battler.lastRoundMoved = oldLastRoundMoved
  }
)

BattleHandlers::ItemOnSwitchIn.add(:BLACKKNIFE,
  proc { |item,battler,battle|
    battle.pbDisplay("Dark, Darker, Yet Darker")
    battle.pbDisplay("All non-Lightners have succumbed to Darkness.")
    battle.field.effects[PBEffects::DarkWorld] = 1000
  }
)

#===============================================================================
# ItemOnIntimidated handlers
#===============================================================================

BattleHandlers::ItemOnIntimidated.add(:ADRENALINEORB,
  proc { |item,battler,battle|
    next false if !battler.pbCanRaiseStatStage?(:SPEED,battler)
    itemName = GameData::Item.get(item).name
    battle.pbCommonAnimation("UseItem",battler)
    next battler.pbRaiseStatStageByCause(:SPEED,1,battler,itemName)
  }
)

#===============================================================================
# RunFromBattleItem handlers
#===============================================================================

BattleHandlers::RunFromBattleItem.add(:SMOKEBALL,
  proc { |item,battler|
    next true
  }
)
