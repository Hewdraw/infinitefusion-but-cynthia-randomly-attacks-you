def pbEncounterCynthia(encounter_type = nil, trainer_override = nil, return_trainer = false, badge_bonus = 0, amount=1)
  numbadges = pbCynthiaGetBadgeCount
  encounter_id = nil
  doublebattle = false
  losequote = nil
  $PokemonGlobal.cynthiaupgradechance = 0 if $PokemonGlobal.cynthiaupgradechance.nil?
  $PokemonGlobal.cynthiabadgetier = 0 if $PokemonGlobal.cynthiabadgetier.nil?

  if !encounter_type
    $PokemonGlobal.cynthiachance = 0 if $PokemonGlobal.cynthiachance.nil?

    chanceincrease = 1
    if !Settings::FLUTES_CHANGE_WILD_ENCOUNTER_LEVELS
      chanceincrease *= 2 if $PokemonMap.blackFluteUsed
    end
    first_pkmn = $Trainer.first_pokemon
    if first_pkmn
      case first_pkmn.item_id
      when :CLEANSETAG
        chanceincrease *= 2
      when :PUREINCENSE
        chanceincrease *= 2
      else   # Ignore ability effects if an item effect applies
        case first_pkmn.ability_id
        when :STENCH, :WHITESMOKE, :QUICKFEET, :INTIMIDATE, :MENACE, :KEENEYE, :FEAR, :BIGPECKSPLUS, :TYRANNY
          chanceincrease *= 2
        when :SANDVEIL
          if GameData::Weather.get($game_screen.weather_type).category == :Sandstorm
            chanceincrease *= 2
          end
        end
      end
    end
    $PokemonGlobal.cynthiachance += chanceincrease
    maxcynthiachance = 190
    maxcynthiachance *= 2 if pbCynthiaGetBadgeCount < 1
    maxcynthiachance *= 2 if pbCynthiaGetBadgeCount < 2
    if rand(maxcynthiachance) < $PokemonGlobal.cynthiachance || (isRepelActive() && !$PokemonTemp.pokeradar)
      encounter_type = [:CHAMPION_Sinnoh, "Cynthia"]
      if $PokemonGlobal.cynthiahandschance == nil
        $PokemonGlobal.cynthiahandschance = -10
      end
      $PokemonGlobal.cynthiahandschance += 1
      if rand(150) < $PokemonGlobal.cynthiahandschance
        $PokemonGlobal.cynthiahandschance = 1000
      end
      $PokemonGlobal.cynthiachance = 0
    end
  end

  return false if !encounter_type

  if encounter_type.is_a?(Array) && $game_map.map_id == 98 && $game_player.x >= 51 && $game_player.x <= 62
    encounter_type = [:CHAMPION_Hisui, "Shirona"]
    encounter_id = 0
  end

  numbadges += badge_bonus
  if $PokemonGlobal.towervalues.nil?
    if getDayOfTheWeek().to_s == "MONDAY" && pbCynthiaGetBadgeCount != 0
      $PokemonGlobal.cynthiaupgradechance += 18
    end
    for mon in $Trainer.party
      if pokemonExceedsLevelCap(mon) || numbadges == 16
        $PokemonGlobal.cynthiaupgradechance += 1
        break
      end
    end
    badgeupgradechance = 32
    if rand(25) < $PokemonGlobal.cynthiaupgradechance
      numbadges += 1
      $PokemonGlobal.cynthiaupgradechance = 0
      badgeupgradechance / 2
    end
    if rand(30) == 0
      numbadges += 1
      badgeupgradechance / 4
    end
    while rand(badgeupgradechance) == 0 && numbadges > pbCynthiaGetBadgeCount
      numbadges += 1
      if badgeupgradechance == 16
        badgeupgradechance / 2
      end
    end
  end
  numbadges == 17 if numbadges > 17

  if encounter_type[1] == "Cynthia"
    badges = [
      (2..6).to_a, #0
      (7..12).to_a, #1
      (13..18).to_a, #2
      (19..23).to_a, #3
      (24..28).to_a, #4
      (29..33).to_a, #5
      (34..38).to_a, #6
      (39..43).to_a, #7
      (44..48).to_a, #8
      (49..53).to_a, #9
      (54..58).to_a, #10
      (59..63).to_a, #11
      (64..68).to_a, #12
      (69..73).to_a, #13
      (74..78).to_a, #14
      (79..83).to_a, #15
      (84..88).to_a, #16
      (89..93).to_a, #17
    ]

    encounter_id = badges[numbadges]
  end

  if $PokemonGlobal.towervalues.nil?
    if !trainer_override
      mikumaxchance = 70
      if $PokemonGlobal.hatsunemikuchance == nil
        $PokemonGlobal.hatsunemikuchance = 1
      else
        $PokemonGlobal.hatsunemikuchance += 1
      end
      if getDayOfTheWeek().to_s == "MONDAY" && pbCynthiaGetBadgeCount != 0
        $PokemonGlobal.hatsunemikuchance += 3
        mikumaxchance = 30
      end

      if rand(mikumaxchance) < $PokemonGlobal.hatsunemikuchance
        $PokemonGlobal.hatsunemikuchance = 0
        if $game_map.map_id == 98 && $game_player.x >= 51 && $game_player.x <= 62
          encounter_type = [:CV01, "Hatsune Miku"]
          losequote = "sorrgy accident.."
          encounter_id = 0
        else
          encounter_type = [:CREATOR_Minecraft, "Hatsune Miku"]
        end
      end
    end
  else
    if rand($PokemonGlobal.towervalues[:maxmikuchance]) < $PokemonGlobal.towervalues[:hatsunemikuchance]
      $PokemonGlobal.towervalues[:hatsunemikuchance] = 0
      encounter_type = [:CREATOR_Minecraft, "Hatsune Miku"]
      numbadges += 1
    else
      $PokemonGlobal.towervalues[:hatsunemikuchance] += 1
    end
  end

  if !encounter_type.is_a?(Array)
    return false
  end

  if encounter_type[0] == :CREATOR_Minecraft
    encounter_id = numbadges
    encounter_id = 13 if encounter_id > 13 #temporary
    doublebattle = true
    losequote = "sorrgy accident.."
    if !trainer_override && numbadges > pbCynthiaGetBadgeCount + 2
      trainer_override = [nil, :CREATOR_Minecraft3]
    elsif !trainer_override && numbadges > pbCynthiaGetBadgeCount
      trainer_override = [nil, :CREATOR_Minecraft4]
    end
  end
  if encounter_type[1] == "Cynthia"
    if !trainer_override && numbadges >= pbCynthiaGetBadgeCount + 2
      trainer_override = [nil, :CHAMPION_Sinnoh2]
    elsif !trainer_override && numbadges > pbCynthiaGetBadgeCount
      trainer_override = ["Hatsune Miku", :CREATOR_Minecraft2]
      losequote = "sorrgy accident.."
    end
  end

  if return_trainer
    return [encounter_type[0], encounter_type[1], pbCynthiaRollEncounter(encounter_id), losequote, trainer_override[0], trainer_override[1]]
  end

  if (!doublebattle && $PokemonGlobal.partner) || amount == 2
    pbDoubleTrainerBattle(encounter_type[0], encounter_type[1], pbCynthiaRollEncounter(encounter_id), losequote, encounter_type[0], encounter_type[1], pbCynthiaRollEncounter(encounter_id), losequote, false, 1, trainer_override[0], trainer_override[1], trainer_override[0], trainer_override[1])
    return true
  end
  if !trainer_override
    trainer_override = [nil, nil]
  end
  pbTrainerBattle(encounter_type[0], encounter_type[1], losequote, doublebattle, pbCynthiaRollEncounter(encounter_id), false, 1, trainer_override[0], trainer_override[1])
  return true
end

def pbCynthiaRollEncounter(badgelist)
  if badgelist.is_a?(Integer)
    return badgelist
  end
  if $PokemonGlobal.cynthiaprevious == nil
    $PokemonGlobal.cynthiaprevious = []
  end
  cynthiaencounter = rand(5)
  if $PokemonGlobal.cynthiaprevious.include?(cynthiaencounter)
    cynthiaencounter = rand(5)
  end
  $PokemonGlobal.cynthiaprevious.push(cynthiaencounter)
  if $PokemonGlobal.cynthiaprevious.length > 2
    $PokemonGlobal.cynthiaprevious.delete_at(0)
  end
  return badgelist[cynthiaencounter]
end

def increaseInevitable()
    $PokemonGlobal.cynthiachance += 1
    $PokemonGlobal.cynthiadoubleschance += 1
    $PokemonGlobal.cynthiatripleschance += 1
    $PokemonGlobal.cynthiafieldchance += 5000
    $PokemonGlobal.cynthiaupgradechance += 1
    $PokemonGlobal.cynthiahandschance += 1
    $PokemonGlobal.hatsunemikuchance += 1
end

def pbCynthiaGetBadgeCount()
  return $PokemonGlobal.towervalues[:badges] if !$PokemonGlobal.towervalues.nil?
  return $Trainer.badge_count
end

def pbGetRotomCount()
  rotomcount = 0
  rotomcount += 1 if $game_switches[621] #goldenrod
  rotomcount += 1 if $game_switches[697] #saffron
  rotomcount += 1 if $game_switches[698] #celadon
  return rotomcount
end

def pbClearSinnohCoins()
  Kernel.pbMessage("You feel your bag be slightly lighter as your Sinnoh Coins are no longer there.")
  $PokemonBag.pbDeleteItem(:SINNOHCOIN, 999)
  if $PokemonGlobal.pcItemStorage
    $PokemonGlobal.pcItemStorage.pbDeleteItem(:SINNOHCOIN,999)
  end
  $PokemonGlobal.cynthiaupgradechance = 0
  $PokemonGlobal.cynthiabadgetier = pbCynthiaGetBadgeCount
  $PokemonGlobal.cynthiachance = 1000
end

def pbRotomEncounter()
  case pbGetRotomCount()
  when 0
    $PokemonGlobal.nextBattleBGM = "VSRotom"
    return false if !pbLegendaryBattle("Rotom")
    pbReceiveItem(:TEACHYTV)
  when 1
    $PokemonGlobal.nextBattleBGM = "VSStaticMiku"
    return false if !pbTrainerBattle(:STATIC, "Hatsune Miku", nil, true)
    pbAddPokemon(:ROTOM, 5)
    pbReceiveItem(:ROTOMCATALOG)
  when 2
    $PokemonGlobal.nextBattleBGM = "VSFlopEraRemix"
    return false if !pbDoubleTrainerBattle(:FLOP_ERA, "Akita Neru", 0, nil, :SPOKEN_FOR, "Kasane Teto")
    pbAddPokemon(:ROTOM, 5)
  end
  return true
end