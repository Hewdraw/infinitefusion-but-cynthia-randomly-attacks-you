BattleHandlers::AbilityOnBattlerFainting.add(:EMERA,
  proc { |ability,battler,fainted,battle|
    if fainted.hasActiveEmera?(:STUNSEED) && fainted.isFusionOf([:SLUGMA, :GULPIN, :SWELLOW, :RHYDON])
      fainted.tempability = EMERADICT[:STUNSEED][:name]
      battle.pbShowAbilitySplash(fainted)
      Kernel.pbMessage("Deez Nuts")
      fainted.eachOpposing do |opponent|
        opponent.pbParalyze if opponent.pbCanParalyze?(fainted, true)
      end
      battle.pbHideAbilitySplash(fainted)
    end
  }
)

BattleHandlers::AbilityOnSwitchIn.add(:EMERA,
  proc { |ability,battler,battle|
    if battler.hasActiveEmera?(:FLASHLIGHT) && battler.hasActiveAbility?(:ILLUMINATE)
      battler.tempability = EMERADICT[:FLASHLIGHT][:name]
      battle.pbShowAbilitySplash(battler)
      battle.eachOtherSideBattler(battler.index) do |b|
        next if !b.near?(battler)
        b.pbLowerAttackStatStageIntimidate(battler, :ACCURACY)
        b.pbItemOnIntimidatedCheck
      end
      battle.pbHideAbilitySplash(battler)
    end
    if battler.hasActiveEmera?(:LINGERINGPOTIONOFTURTLEMASTER)
      battler.tempability = EMERADICT[:LINGERINGPOTIONOFTURTLEMASTER][:name]
      battle.pbShowAbilitySplash(battler)
      battler.pbRaiseStatStage(:DEFENSE,2,battler) if battler.pbCanRaiseStatStage?(:DEFENSE)
      battler.pbRaiseStatStage(:SPECIAL_DEFENSE,2,battler) if battler.pbCanRaiseStatStage?(:SPECIAL_DEFENSE)
      battle.pbHideAbilitySplash(battler)
    end
  }
)

BattleHandlers::AccuracyCalcUserAbility.add(:EMERA,
  proc { |ability,user,mods,target,move,type|
    mods[:accuracy_multiplier] *= 1.1 if user.hasActiveEmera?(:LONGLENS)
  }
)

BattleHandlers::CriticalCalcUserAbility.add(:EMERA,
  proc { |ability,user,target,c|
    c += 1 if user.hasActiveEmera?(:SPINNINGLEEK)
    if user.hasActiveEmera?(:CHOICERIBBON) && user.effects[PBEffects::ChoiceRibbon] == true
      c += 1
    end
    next c
  }
)

BattleHandlers::CriticalCalcTargetAbility.add(:EMERA,
  proc { |ability,target,user,c|
    c -= 1 if target.hasActiveEmera?(:PHANTOMMEMBRAME)
    next c
  }
)

BattleHandlers::DamageCalcTargetAbility.add(:EMERA,
  proc { |ability,target,user,move,mults,baseDmg,type|
    if target.hasActiveEmera?(:INDIEPROOF)
      mults[:defense_multiplier] *= 2
    end
    if target.hasActiveEmera?(:COSMICFLUTE)
      mults[:defense_multiplier] *= 1.1
    end
    if target.hasActiveEmera?(:MILOTICSCALE) && target.pbHasAnyStatus?
      mults[:defense_multiplier] *= 1.1
    end
    if target.hasActiveEmera?(:MOONHEART) && target.hp == target.adjustedTotalhp
      mults[:final_damage_multiplier] *= 0.8
    end
    if target.hasActiveEmera?(:RUSTEDSHIELD) && move.physicalMove?
      mults[:defense_multiplier] *= 1.2
    end
    if target.hasActiveEmera?(:HEAVYCORE)
      mults[:defense_multiplier] *= 1.1
    end
  }
)

BattleHandlers::DamageCalcUserAbility.add(:EMERA,
  proc { |ability,user,target,move,mults,baseDmg,type|
    if user.hasActiveEmera?(:INDIEPROOF)
      mults[:final_damage_multiplier] *= 2
    end
    if user.hasActiveEmera?(:BRAINPRISM) && Effectiveness.super_effective?(target.damageState.typeMod)
      mults[:final_damage_multiplier] *= 1.5
    end
    if user.hasActiveEmera?(:RUSTEDSWORD) && move.physicalMove?
      mults[:final_damage_multiplier] *= 1.2
    end
    if user.hasActiveEmera?(:SUNHEART) && target.hp == target.adjustedTotalhp
      mults[:final_damage_multiplier] *= 1.2
    end
    if user.hasActiveEmera?(:HEAVYCORE)
      mults[:final_damage_multiplier] *= 1.1
    end
    if user.hasActiveEmera?(:HAMBURGERSTEAK) && move.id == :ROCKSMASH
      mults[:base_damage_multiplier] *= 2
    end
    if user.hasActiveEmera?(:HOLYMACKEREL) && user.pbHasType?(:WATER)
      mults[:base_damage_multiplier] *= 1.25 if target.pbHasType?(:GHOST) || target.pbHasType?(:DARK)
    end
  }
)

BattleHandlers::PriorityChangeAbility.add(:EMERA,
  proc { |ability,battler,move,pri|
    if battler.hasActiveAbility?(:RUNAWAY) && battler.hasActiveEmera?(:NEWSHOES)
      next pri+1
    end
  }
)

BattleHandlers::SpeedCalcAbility.add(:EMERA,
  proc { |ability,battler,mult|
    if battler.hasActiveEmera?(:INDIEPROOF)
      mult *= 2
    end
    if battler.hasActiveEmera?(:POTIONOFSWIFTNESS) && battler.battle.turnCount == 0
      mult *= 2
    end
    if battler.hasActiveEmera?(:HEAVYCORE)
      mult *= 0.5
    end
    next mult
  }
)

BattleHandlers::TargetAbilityOnHit.add(:EMERA,
  proc { |ability,target,user,move,battle|
    if target.hasActiveEmera?(:ENIGMASTONE) && Effectiveness.super_effective?(target.damageState.typeMod) && !target.fainted? && target.canHeal?
      target.tempability = EMERADICT[:ENIGMASTONE][:name]
      battle.pbShowAbilitySplash(target)
      target.pbRecoverHP(target.totalhp / 4)
      battle.pbDisplay(_INTL("{1}'s HP was restored.",target.pbThis))
      battle.pbHideAbilitySplash(target)
    end
  }
)

BattleHandlers::UserAbilityEndOfMove.add(:EMERA,
  proc { |ability,user,targets,move,battle|
    next if user.fainted?
    if user.hasActiveEmera?(:OLDCARTRIDGE)
      numFainted = 0
      targets.each { |b| numFainted += 1 if b.damageState.fainted }
      user.effects[PBEffects::HyperBeam] = 0 if numFainted > 0
    end
    if user.hasActiveEmera?(:LEPPAJUICE)
      targets.each do |b|
        next if !b.damageState.fainted
        next if !user.moves.include?(move)
        user.tempability = EMERADICT[:LEPPAJUICE][:name]
        battle.pbShowAbilitySplash(user)
        move.pp = [move.total_pp, move.pp + (move.pp / 5)].min()
        battle.pbDisplay(_INTL("{1}'s PP was restored.",user.pbThis))
        battle.pbHideAbilitySplash(user)
      end
    end
    if user.hasActiveEmera?(:ABSORPTIONEMERA) && user.canHeal?
      targets.each do |b|
        next if !b.damageState.fainted
        user.tempability = EMERADICT[:ABSORPTIONEMERA][:name]
        battle.pbShowAbilitySplash(user)
        user.pbRecoverHP(user.totalhp / 4)
        battle.pbDisplay(_INTL("{1}'s HP was restored.",user.pbThis))
        battle.pbHideAbilitySplash(user)
      end
    end
    if user.hasActiveEmera?(:GOLDENBELL) && user.canHeal?
      totalDamage = 0
      targets.each { |b| totalDamage += b.damageState.totalHPLost }
      if totalDamage > 0
        user.tempability = EMERADICT[:GOLDENBELL][:name]
        battle.pbShowAbilitySplash(user)
        user.pbRecoverHP(totalDamage/8)
        battle.pbDisplay(_INTL("{1}'s HP was restored.",user.pbThis))
        battle.pbHideAbilitySplash(user)
      end
    end

    if user.hasActiveEmera?(:SCULKSHRIEKER) && move.soundMove?
      opposingmon = []
      user.eachOpposing.each do |mon|
        next if mon.hasActiveAbility?([:SOUNDPROOF, :VOCALOID])
        next if mon.fainted?
        opposingmon.push(mon)
      end
      if opposingmon.length > 0
        opposingmon = opposingmon.sample
        user.tempability = EMERADICT[:SCULKSHRIEKER][:name]
        battle.pbShowAbilitySplash(user)
        battle.pbDisplay(_INTL("The {1} Shrieks.", EMERADICT[:SCULKSHRIEKER][:name]))
        opposingmon.pbLowerStatStage(:DEFENSE,2,user) if opposingmon.pbCanLowerStatStage?(:DEFENSE, user)
        opposingmon.pbLowerStatStage(:ACCURACY,1,user) if opposingmon.pbCanLowerStatStage?(:ACCURACY, user)
        if !$PokemonGlobal.towervalues.nil?
          $PokemonGlobal.towervalues.eventvariables[:sculkshrieker] = 0 if $PokemonGlobal.towervalues.eventvariables[:sculkshrieker].nil?
          $PokemonGlobal.towervalues.eventvariables[:sculkshrieker] += 1
          case $PokemonGlobal.towervalues.eventvariables[:sculkshrieker]
          when 1
            battle.pbDisplay("Warden approaches.")
          when 2
            battle.pbDisplay("Warden advances.")
          else
            battle.pbDisplay("Warden draws close.")
            #$PokemonGlobal.towervalues[:unknownlist].push("Warden")
          end
        end
        pbHideAbilitySplash(user)
      end
    end
    if user.hasActiveEmera?(:EMPTYGUN) && move.id != :ROULETTE && move.type == :GUN && !getLooplet.emeravariables[:EMPTYGUN]
      getLooplet.emeravariables[:EMPTYGUN] = true
      user.pbUseMoveSimple(:ROULETTE)
      getLooplet.emeravariables[:EMPTYGUN] = false
    end
  }
)


class PokeBattle_Battle
  def pbStartEmeras
    playerside = []
    opponentside = []
    idxBattler = -1
    loop do
      idxBattler += 1
      break if idxBattler>=@battlers.length
      battler = @battlers[idxBattler]
      next if !battler
      playerside.push(battler) if battler.idxOwnSide == 0
      opponentside.push(battler) if battler.idxOpposingSide == 0
    end
    if hasEmera?(:CHAOSEMERALD)
      playerside[0].tempability = EMERADICT[:CHAOSEMERALD][:name]
      pbShowAbilitySplash(playerside[0])
      randomemera = getEmeras[3].sample
      pbDisplay(_INTL("Your Chaos Emera-ld grants the power of {1}!", EMERADICT[randomemera][:name]))
      getLooplet.emeravariables[:CHAOSEMERALD] = randomemera
      pbHideAbilitySplash(playerside[0])
    end
    if hasEmera?(:TOPHAT)
      playerside[0].tempability = EMERADICT[:TOPHAT][:name]
      pbShowAbilitySplash(playerside[0])
      applyEffect(playerside[0], @field.effects, :MagicRoom, 5)
      @battle.pbDisplay(_INTL("The Top Hat created a bizarre area in which Pokémon's held items lose their effects!"))
      pbHideAbilitySplash(playerside[0])
    end
    if hasEmera?(:BAGOFTRICKS) && @field.effects[PBEffects::TrickRoom] == 0
      playerside[0].tempability = EMERADICT[:BAGOFTRICKS][:name]
      pbShowAbilitySplash(playerside[0])
      applyEffect(playerside[0], @field.effects, :TrickRoom, 5)
      @battle.pbDisplay(_INTL("The Bag of Tricks twisted the dimensions!"))
      pbHideAbilitySplash(playerside[0])
    end
    if hasEmera?(:FERMENTEDSPIDEREYE) && @field.effects[PBEffects::InverseRoom] == 0
      playerside[0].tempability = EMERADICT[:FERMENTEDSPIDEREYE][:name]
      pbShowAbilitySplash(playerside[0])
      applyEffect(playerside[0], @field.effects, :InverseRoom, 5)
      @battle.pbDisplay(_INTL("The Fermended Spider Eye inverted the battlefield!"))
      pbHideAbilitySplash(playerside[0])
    end
    if hasEmera?(:MAGICKALBLEACH)
      playerside[0].tempability = EMERADICT[:MAGICKALBLEACH][:name]
      pbShowAbilitySplash(playerside[0])
      pbDisplay(_INTL("{1} hits the opposing Pokemon!", EMERADICT[:MAGICKALBLEACH][:name]))
      opponentside.each do |battler|
        applyEffect(playerside[0], battler, :GastroAcid)
      end
      pbHideAbilitySplash(playerside[0])
    end
    if hasEmera?(:CALTROPS)
      playerside[0].tempability = EMERADICT[:CALTROPS][:name]
      pbShowAbilitySplash(playerside[0])
      playerside[0].pbOpposingSide.effects[PBEffects::Spikes] += 1
      @battle.pbDisplay(_INTL("Spikes were scattered all around {1}'s feet!",
                              playerside[0].pbOpposingTeam(true)))
      pbHideAbilitySplash(playerside[0])
    end
    if hasEmera?(:POTIONOFREGENERATION)
      playerside[0].tempability = EMERADICT[:POTIONOFREGENERATION][:name]
      pbShowAbilitySplash(playerside[0])
      pbDisplay(_INTL("Your Pokemon are surrounded by a veil of water!"))
      playerside.each do |battler|
        applyEffect(battler, battler, :AquaRing, true, {:nomessage => true})
      end
      pbHideAbilitySplash(playerside[0])
    end
    if hasEmera?(:SPLASHPOTIONOFHARMING)
      playerside[0].tempability = EMERADICT[:SPLASHPOTIONOFHARMING][:name]
      pbShowAbilitySplash(playerside[0])
      pbDisplay(_INTL("A {1} hits the opposing Pokemon!", EMERADICT[:SPLASHPOTIONOFHARMING][:name]))
      opponentside.each do |battler|
        battler.pbReduceHP(battler.totalhp / 4,false)
      end
      pbHideAbilitySplash(playerside[0])
    end
    if hasEmera?(:SPLASHPOTIONOFPOISON)
      playerside[0].tempability = EMERADICT[:SPLASHPOTIONOFPOISON][:name]
      pbShowAbilitySplash(playerside[0])
      pbDisplay(_INTL("A {1} hits the opposing Pokemon!", EMERADICT[:SPLASHPOTIONOFPOISON][:name]))
      opponentside.each do |battler|
        battler.pbPoison if battler.pbCanPoison?(battler, true)
      end
      pbHideAbilitySplash(playerside[0])
    end
    if hasEmera?(:SPLASHPOTIONOFSLOWNESS)
      playerside[0].tempability = EMERADICT[:SPLASHPOTIONOFSLOWNESS][:name]
      pbShowAbilitySplash(playerside[0])
      pbDisplay(_INTL("A {1} hits the opposing Pokemon!", EMERADICT[:SPLASHPOTIONOFSLOWNESS][:name]))
      opponentside.each do |battler|
        battler.pbLowerStatStage(:SPEED,1,battler) if battler.pbCanLowerStatStage?(:SPEED)
      end
      pbHideAbilitySplash(playerside[0])
    end
    if hasEmera?(:SPLASHPOTIONOFWEAKNESS)
      playerside[0].tempability = EMERADICT[:SPLASHPOTIONOFWEAKNESS][:name]
      pbShowAbilitySplash(playerside[0])
      pbDisplay(_INTL("A {1} hits the opposing Pokemon!", EMERADICT[:SPLASHPOTIONOFWEAKNESS][:name]))
      opponentside.each do |battler|
        battler.pbLowerStatStage(:ATTACK,1,battler) if battler.pbCanLowerStatStage?(:ATTACK)
      end
      pbHideAbilitySplash(playerside[0])
    end
    if hasEmera?(:TOTEMSTICKER)
      pbDisplay("Your Pokemons Totem aura flared to life!")
      playerside[0].tempability = EMERADICT[:TOTEMSTICKER][:name]
      pbShowAbilitySplash(playerside[0])
      playerside.each do |battler|
        userStats = battler.plainStats
        lowestStatValue = 10000
        userStats.each_value { |value| lowestStatValue = value if lowestStatValue > value }
        GameData::Stat.each_main_battle do |s|
          next if userStats[s.id] > lowestStatValue
          if battler.pbCanRaiseStatStage?(s.id, battler)
            battler.pbRaiseStatStage(s.id, 1, battler)
          end
          break
        end
      end
      pbHideAbilitySplash(playerside[0])
    end

    if hasEmera?(:REDCHAIN) && legendaryBattle?
      playerside[0].tempability = EMERADICT[:REDCHAIN][:name]
      pbShowAbilitySplash(playerside[0])
      opponentside.each do |battler|
        next if !battler.hasActiveAbility?(:LEGENDARYPRESSURE)
        pbDisplay(_INTL("The {1} binds {2}", EMERADICT[:REDCHAIN][:name], battler.pbThis))
        GameData::Stat.each_main_battle do |s|
          if battler.pbCanLowerStatStage?(s.id, battler)
            battler.pbLowerStatStage(s.id, 1, battler)
          end
        end
      end
      pbHideAbilitySplash(playerside[0])
    end
    if $PokemonGlobal.towervalues && $PokemonGlobal.towervalues[:activeevent] == "Legendary" && legendaryBattle?
      getLooplet.emeras.each do |emera|
        next if !EMERADICT[emera][:Legendary]
        next if !EMERADICT[emera][:Legendary].include?($PokemonGlobal.towervalues[:activevariable])
        playerside[0].tempability = EMERADICT[emera][:name]
        pbShowAbilitySplash(playerside[0])
        pbDisplay(_INTL("Your {1} shines brightly", EMERADICT[emera][:name]))
        playerside.each do |battler|
          GameData::Stat.each_main_battle do |s|
            if battler.pbCanRaiseStatStage?(s.id, battler)
              battler.pbRaiseStatStage(s.id, 1, battler)
            end
          end
        end
        pbHideAbilitySplash(playerside[0])
        break
      end
    end
  end
end

def pbFloorEmeras
  if hasEmera?(:CATCHINGNET) && $PokemonGlobal.towervalues[:floor] % 3 == 0
      mon = getTowerPokemon("Bug")
      pbAddPokemon(mon, getCurrentLevelCap())
  end
  if hasEmera?(:BERRYTREE)
    itemlist = [:CHERIBERRY, :CHESTOBERRY, :PECHABERRY, :RAWSTBERRY, :ASPEARBERRY, :LEPPABERRY, :ORANBERRY, :PERSIMBERRY, :LUMBERRY, :SITRUSBERRY, :FIGYBERRY, :WIKIBERRY, :MAGOBERRY, :AGUAVBERRY, :IAPAPABERRY, :OCCABERRY, :PASSHOBERRY, :WACANBERRY, :RINDOBERRY, :YACHEBERRY, :CHOPLEBERRY, :KEBIABERRY, :SHUCABERRY, :COBABERRY, :PAYAPABERRY, :TANGABERRY, :CHARTIBERRY, :KASIBBERRY, :HABANBERRY, :COLBURBERRY, :BABIRIBERRY, :CHILANBERRY, :LIECHIBERRY, :GANLONBERRY, :SALACBERRY, :PETAYABERRY, :APICOTBERRY, :LANSATBERRY, :STARFBERRY, :ENIGMABERRY, :MICLEBERRY, :CUSTAPBERRY, :JABOCABERRY, :ROWAPBERRY, :SITRUSPAW, :BERSERKBERRY, :BANANA, :DEKUNUT]
    item = itemlist.sample
    $PokemonBag.pbStoreItem(item, 1)
  end
  if hasEmera?(:BREWINGSTAND)
    itemlist = [:FULLHEAL, :FULLRESTORE, :HYPERPOTION, :MAXELIXIR, :MAXPOTION, :POTION, :SUPERPOTION, :ANTIDOTE, :AWAKENING, :BURNHEAL, :ICEHEAL, :PARLYZHEAL, :ELIXIR, :ETHER, :MAXETHER]
    item = itemlist.sample
    $PokemonBag.pbStoreItem(item, 1)
  end
  if hasEmera?(:MINTPLANT)
    itemlist = [:LONELYMINT, :ADAMANTMINT, :NAUGHTYMINT, :BRAVEMINT, :BOLDMINT, :IMPISHMINT, :LAXMINT, :RELAXEDMINT, :MODESTMINT, :MILDMINT, :RASHMINT, :QUIETMINT, :CALMMINT, :GENTLEMINT, :CAREFULMINT, :SASSYMINT, :TIMIDMINT, :HASTYMINT, :JOLLYMINT, :NAIVEMINT, :SERIOUSMINT]
    item = itemlist.sample
    $PokemonBag.pbStoreItem(item, 1)
  end
  if hasEmera?(:OGREBALLOON)
    amount = rand(5) + 1
    for i in 0...amount do
      itemlist = [:FRESHSTARTMOCHI, :HEALTHMOCHI, :MUSCLEMOCHI, :RESISTMOCHI, :GENIUSMOCHI, :CLEVERMOCHI, :SWIFTMOCHI]
      item = itemlist.sample
      $PokemonBag.pbStoreItem(item, 1)
    end
  end
  if hasEmera?(:TRASHBAGS)
    pickupList = pbDynamicItemList(
       :POTION,
       :ANTIDOTE,
       :SUPERPOTION,
       :GREATBALL,
       :REPEL,
       :ESCAPEROPE,
       :FULLHEAL,
       :HYPERPOTION,
       :ULTRABALL,
       :REVIVE,
       :RARECANDY,
       :SUNSTONE,
       :MOONSTONE,
       :HEARTSCALE,
       :FULLRESTORE,
       :MAXREVIVE,
       :PPUP,
       :MAXELIXIR
    )
    pickupListRare = pbDynamicItemList(
       :HYPERPOTION,
       :NUGGET,
       :KINGSROCK,
       :FULLRESTORE,
       :ETHER,
       :IRONBALL,
       :DESTINYKNOT,
       :ELIXIR,
       :DESTINYKNOT,
       :LEFTOVERS,
       :DESTINYKNOT
    )
    items = []
    level = 4 + [$PokemonGlobal.towervalues[:floor], 30].min + [(($PokemonGlobal.towervalues[:floor] - 30) * 66 / 170), 0].max
    itemStartIndex = (level-1)/10
    itemStartIndex = 0 if itemStartIndex<0
    for i in 0...9
      items.push(pickupList[itemStartIndex+i])
    end
    for i in 0...2
      items.push(pickupListRare[itemStartIndex+i])
    end
    # Probabilities of choosing each item in turn from the pool
    chances = [30,10,10,10,10,10,10,4,4,1,1]   # Needs to be 11 numbers
    chanceSum = 0
    chances.each { |c| chanceSum += c }
    # Randomly choose an item from the pool to give to the Pokémon
    rnd = rand(chanceSum)
    cumul = 0
    chances.each_with_index do |c,i|
      cumul += c
      next if rnd>=cumul
      $PokemonBag.pbStoreItem(items[i])
      break
    end
  end
  if hasEmera?(:DIAMONDPICKAXE) && $PokemonGlobal.towervalues[:floor] % 5 == 0 && $PokemonGlobal.towervalues[:floor] > 1
      pbBGMPlay("Mining")
      pbMiningGame
      pbBGMPlay($PokemonGlobal.towervalues[:activebgm])
  end
end