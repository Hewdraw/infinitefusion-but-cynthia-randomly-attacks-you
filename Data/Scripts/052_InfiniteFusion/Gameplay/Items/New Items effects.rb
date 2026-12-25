ItemHandlers::UseInBattle.add(:POKEDOLL, proc { |item, battler, battle|
  battle.decision = 3
  battle.pbDisplayPaused(_INTL("Got away safely!"))
})

ItemHandlers::UseFromBag.add(:LANTERN, proc { |item|
  if useLantern()
    next 1
  else
    next 0
  end
})

ItemHandlers::UseInField.add(:LANTERN, proc { |item|
  Kernel.pbMessage(_INTL("{1} used the lantern.", $Trainer.name))
  if useLantern()
    next 1
  else
    next 0
  end
})

def useLantern()
  darkness = $PokemonTemp.darknessSprite
  if !darkness || darkness.disposed? || $PokemonGlobal.flashUsed
    Kernel.pbMessage(_INTL("It's already illuminated..."))
    return false
  end
  Kernel.pbMessage(_INTL("The Lantern illuminated the area!"))
  darkness.radius += 176
  $PokemonGlobal.flashUsed = true
  while darkness.radius < 176
    Graphics.update
    Input.update
    pbUpdateSceneMapd
    darkness.radius += 4
  end
  return true
end

ItemHandlers::UseFromBag.add(:TELEPORTER, proc { |item|
  if useTeleporter()
    next 1
  else
    next 0
  end
})

ItemHandlers::UseInField.add(:TELEPORTER, proc { |item|
  if useTeleporter()
    next 1
  else
    next 0
  end
})

def useTeleporter()
  if HiddenMoveHandlers.triggerCanUseMove(:TELEPORT, 0, true)
    Kernel.pbMessage(_INTL("Teleport to where?", $Trainer.name))
    ret = pbBetterRegionMap(-1, true, true)
    return false unless ret
    ###############################################
    if ret
      $PokemonTemp.flydata = ret
    end
    # scene = PokemonRegionMapScene.new(-1, false)
    # screen = PokemonRegionMap.new(scene)
    # ret = screen.pbStartFlyScreen
    # if ret
    #   $PokemonTemp.flydata = ret
    # end
  end

  if !$PokemonTemp.flydata
    return false
  else
    Kernel.pbMessage(_INTL("{1} used the teleporter!", $Trainer.name))
    pbFadeOutIn(99999) {
      Kernel.pbCancelVehicles
      $game_temp.player_new_map_id = $PokemonTemp.flydata[0]
      $game_temp.player_new_x = $PokemonTemp.flydata[1]
      $game_temp.player_new_y = $PokemonTemp.flydata[2]
      $PokemonTemp.flydata = nil
      $game_temp.player_new_direction = 2
      $scene.transfer_player
      $game_map.autoplay
      $game_map.refresh
    }
    pbEraseEscapePoint
    return true
  end
end

ItemHandlers::UseInBattle.add(:POKEDOLL, proc { |item, battler, battle|
  battle.decision = 3
  battle.pbDisplayPaused(_INTL("Got away safely!"))
})

ItemHandlers::UseFromBag.add(:LANTERN, proc { |item|
  darkness = $PokemonTemp.darknessSprite
  if !darkness || darkness.disposed?
    Kernel.pbMessage(_INTL("The cave is already illuminated."))
    next false
  end
  Kernel.pbMessage(_INTL("The Lantern illuminated the area!"))
  $PokemonGlobal.flashUsed = true
  darkness.radius += 176
  while darkness.radius < 176
    Graphics.update
    Input.update
    pbUpdateSceneMap
    darkness.radius += 4
  end
  next true
})

# NOT FULLY IMPLEMENTED
ItemHandlers::UseOnPokemon.add(:SECRETCAPSULE, proc { |item, poke, scene|
  abilityList = poke.getAbilityList
  numAbilities = abilityList[0].length

  if numAbilities <= 2
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  elsif abilityList[0].length <= 3
    if changeHiddenAbility1(abilityList, scene, poke)
      next true
    end
    next false
  else
    if changeHiddenAbility2(abilityList, scene, poke)
      next true
    end
    next false
  end
})

def changeHiddenAbility1(abilityList, scene, poke)
  abID1 = abilityList[0][2]
  msg = _INTL("Change {1}'s ability to {2}?", poke.name, PBAbilities.getName(abID1))
  if Kernel.pbConfirmMessage(_INTL(msg))
    poke.setAbility(2)
    abilName1 = PBAbilities.getName(abID1)
    scene.pbDisplay(_INTL("{1}'s ability was changed to {2}!", poke.name, PBAbilities.getName(abID1)))
    return true
  else
    return false
  end
end

def changeHiddenAbility2(abilityList, scene, poke)
  return false if !Kernel.pbConfirmMessage(_INTL("Change {1}'s ability?", poke.name))

  abID1 = abilityList[0][2]
  abID2 = abilityList[0][3]

  abilName2 = PBAbilities.getName(abID1)
  abilName3 = PBAbilities.getName(abID2)

  if (Kernel.pbMessage(_INTL("Choose an ability."), [_INTL("{1}", abilName2), _INTL("{1}", abilName3)], 2)) == 0
    poke.setAbility(2)
    scene.pbDisplay(_INTL("{1}'s ability was changed to {2}!", poke.name, abilName2))
  else
    return false
  end
  poke.setAbility(3)
  scene.pbDisplay(_INTL("{1}'s ability was changed to {2}!", poke.name, abilName3))
  return true
end

# ItemHandlers::UseOnPokemon.add(:ROCKETMEAL, proc { |item, pokemon, scene|
#   next pbHPItem(pokemon, 100, scene)
# })
#
# ItemHandlers::BattleUseOnPokemon.add(:ROCKETMEAL, proc { |item, pokemon, battler, scene|
#   next pbBattleHPItem(pokemon, battler, 100, scene)
# })
#
# ItemHandlers::UseOnPokemon.add(:FANCYMEAL, proc { |item, pokemon, scene|
#   next pbHPItem(pokemon, 100, scene)
# })
#
# ItemHandlers::BattleUseOnPokemon.add(:FANCYMEAL, proc { |item, pokemon, battler, scene|
#   next pbBattleHPItem(pokemon, battler, 100, scene)
# })
#
# ItemHandlers::UseOnPokemon.add(:COFFEE, proc { |item, pokemon, scene|
#   next pbHPItem(pokemon, 50, scene)
# })
#
# ItemHandlers::BattleUseOnPokemon.add(:COFFEE, proc { |item, pokemon, battler, scene|
#   next pbBattleHPItem(pokemon, battler, 50, scene)
# })

ItemHandlers::UseOnPokemon.add(:RAGECANDYBAR, proc { |item, pokemon, scene|
  if pokemon.level <= 1
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  else
    pbChangeLevel(pokemon, pokemon.level - 1, scene)
    scene.pbHardRefresh
    next true
  end
})

ItemHandlers::UseOnPokemon.add(:INCUBATOR, proc { |item, pokemon, scene|
  if pokemon.egg?
    if pokemon.eggsteps <= 1
      scene.pbDisplay(_INTL("The egg is already ready to hatch!"))
      next false
    else
      scene.pbDisplay(_INTL("Incubating..."))
      scene.pbDisplay("...")
      scene.pbDisplay("...")
      scene.pbDisplay(_INTL("Your egg is ready to hatch!"))
      pokemon.eggsteps = 1
      next true
    end
  else
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
})

ItemHandlers::UseFromBag.add(:DEBUGGER, proc { |item|
  Kernel.pbMessage(_INTL("[{1}]The debugger should ONLY be used if you are stuck somewhere because of a glitch.", Settings::GAME_VERSION_NUMBER))
  if Kernel.pbConfirmMessageSerious(_INTL("Innapropriate use of this item can lead to unwanted effects and make the game unplayable. Do you want to continue?"))
    $game_player.cancelMoveRoute()
    Kernel.pbStartOver(false)
    fixStuff
    Kernel.pbMessage(_INTL("Please report the glitch on the game's Discord, in the #bug-reports channel."))
    openUrlInBrowser(Settings::DISCORD_URL)
    next 1
  else
    next 0
  end
})

ItemHandlers::UseInField.add(:SPAWNER, proc { |item|
  old_id = pbGet(1)
  unless old_id.is_a?(Integer)
    old_id =1
  end
  species = pbChooseSpeciesList(old_id,NB_POKEMON)
  pbSet(1,species.id_number)
  echoln species.species
  spawn_ow_pokemon(species.species,5,1)
})

def useSleepingBag()
  currentSecondsValue = pbGet(UnrealTime::EXTRA_SECONDS)
  choices = [_INTL("1 hour"), _INTL("6 hours"), _INTL("12 hours"), _INTL("24 hours"), _INTL("Cancel")]
  choice = Kernel.pbMessage(_INTL("Sleep for how long?"), choices, choices.length)
  echoln choice
  return 0 if choice == choices.length - 1
  oldDay = getDayOfTheWeek()
  timeAdded = 0
  case choice
  when 0
    timeAdded = 3600
  when 1
    timeAdded = 21600
  when 2
    timeAdded = 43200
  when 3
    timeAdded = 86400
  end
  pbSet(UnrealTime::EXTRA_SECONDS, currentSecondsValue + timeAdded)
  pbSEPlay("Sleep", 100)
  pbFadeOutIn {
    if $game_weather
      mapId = $game_map.map_id
      $game_weather.try_spawn_new_weather(mapId,
                                          $game_weather.current_weather[mapId][0],
                                          40)
      $game_weather.update_weather
    end
    Kernel.pbMessage(_INTL("{1} slept for a while...", $Trainer.name))
  }
  time = pbGetTimeNow.strftime("%I:%M %p")
  newDay = getDayOfTheWeek()
  if newDay != oldDay
    Kernel.pbMessage(_INTL("The current time is now {1} on {2}.", time, newDay.downcase.capitalize))
  else
    Kernel.pbMessage(_INTL("The current time is now {1}.", time))
  end
  $scene.spriteset.addUserSprite(WeatherIcon.new)
  return 1
end

def useFieldSleepingBag()
  currentSecondsValue = pbGet(UnrealTime::EXTRA_SECONDS)
  confirmed = Kernel.pbConfirmMessage(_INTL("Sleep for an hour?"))
  if confirmed
    oldDay = getDayOfTheWeek()
    timeAdded = 0
    timeAdded = 3600

    pbSet(UnrealTime::EXTRA_SECONDS, currentSecondsValue + timeAdded)
    pbSEPlay("Sleep", 100)
    pbFadeOutIn {
      if $game_weather
        mapId = $game_map.map_id
        echoln $game_weather.current_weather[mapId]
        if $game_weather.current_weather[mapId]
          echoln "spawning...."
          $game_weather.try_spawn_new_weather(mapId,
                                              $game_weather.current_weather[mapId][0],
                                              40)
        end
        $game_weather.update_weather
      end
      Kernel.pbMessage(_INTL("{1} slept for a while...", $Trainer.name))
      $scene.reset_map(false)
    }
    time = pbGetTimeNow.strftime("%I:%M %p")
    newDay = getDayOfTheWeek()
    if newDay != oldDay
      Kernel.pbMessage(_INTL("The current time is now {1} on {2}.", time, newDay.downcase.capitalize))
    else
      Kernel.pbMessage(_INTL("The current time is now {1}.", time))
    end
    $scene.spriteset.addUserSprite(WeatherIcon.new)
    return 1
  end

end

ItemHandlers::UseFromBag.add(:SLEEPINGBAG, proc { |item|
  mapMetadata = GameData::MapMetadata.try_get($game_map.map_id)
  if !mapMetadata || !mapMetadata.outdoor_map
    Kernel.pbMessage(_INTL("Can't use that here..."))
    next 0
  end
  next useSleepingBag()
})

ItemHandlers::UseInField.add(:SLEEPINGBAG, proc { |item|
  mapMetadata = GameData::MapMetadata.try_get($game_map.map_id)
  if !mapMetadata || !mapMetadata.outdoor_map
    Kernel.pbMessage(_INTL("Can't use that here..."))
    next 0
  end
  next useSleepingBag()
})

ItemHandlers::UseFromBag.add(:FIELDSLEEPINGBAG, proc { |item|
  mapMetadata = GameData::MapMetadata.try_get($game_map.map_id)
  if !mapMetadata || !mapMetadata.outdoor_map || $PokemonGlobal.surfing
    Kernel.pbMessage(_INTL("Can't use that here..."))
    next 0
  end
  next useFieldSleepingBag()
})

ItemHandlers::UseInField.add(:FIELDSLEEPINGBAG, proc { |item|
  mapMetadata = GameData::MapMetadata.try_get($game_map.map_id)
  if !mapMetadata || !mapMetadata.outdoor_map || $PokemonGlobal.surfing
    Kernel.pbMessage(_INTL("Can't use that here..."))
    next 0
  end
  next useFieldSleepingBag()
})

ItemHandlers::UseFromBag.add(:ROCKETUNIFORM, proc { |item|
  next useRocketUniform()
})

ItemHandlers::UseInField.add(:ROCKETUNIFORM, proc { |item|
  next useRocketUniform()
})

ItemHandlers::UseFromBag.add(:MAGMAUNIFORM, proc { |item|
  next useMagmaUniform()
})

ItemHandlers::UseInField.add(:MAGMAUNIFORM, proc { |item|
  next useMagmaUniform()
})

ItemHandlers::UseFromBag.add(:AQUAUNIFORM, proc { |item|
  next useAquaUniform()
})

ItemHandlers::UseInField.add(:AQUAUNIFORM, proc { |item|
  next useAquaUniform()
})



ItemHandlers::UseFromBag.add(:FAVORITEOUTFIT, proc { |item|
  next useFavoriteOutfit()
})

ItemHandlers::UseInField.add(:FAVORITEOUTFIT, proc { |item|
  next useFavoriteOutfit()
})

# ItemHandlers::UseInField.add(:EMERGENCYWHISTLE, proc { |item|
#   if isOnPinkanIsland()
#     pbCommonEvent(COMMON_EVENT_PINKAN_WHISTLE)
#     $scene.reset_map(true)
#     updatePinkanBerryDisplay()
#     next 1
#   end
#   next 0
# })

# ItemHandlers::UseFromBag.add(:EMERGENCYWHISTLE, proc { |item|
#   if isOnPinkanIsland()
#     pbCommonEvent(COMMON_EVENT_PINKAN_WHISTLE)
#     $scene.reset_map(true)
#     updatePinkanBerryDisplay()
#     next 1
#   end
#   next 0
# })


ItemHandlers::UseFromBag.add(:PRESENT, proc { |item|
  quantity = $PokemonBag.pbQuantity(item)
  nb = 1
  if quantity > 1
    params = ChooseNumberParams.new
    params.setRange(1, quantity)
    params.setDefaultValue(1)
    nb = pbMessageChooseNumber(_INTL("\How many would you like to open?<br>({1} in bag)", quantity), params)
  end
  if Settings::HOENN
    pbReceiveCosmeticsMoney(600*nb)
  else
    pbReceiveMoney(400*nb)
  end
  $PokemonBag.pbDeleteItem(item, nb)
  next 1
})

ItemHandlers::UseFromBag.add(:MUSHROOMSPORES, proc { |item|
  if $game_switches[SWITCH_SPORES_REPEL]
    if pbQuantity(:MUSHROOMSPORES) >= 2
      if pbConfirmMessage(_INTL("Condense 2 spore samples into a Repel?"))
        $PokemonBag.pbDeleteItem(:MUSHROOMSPORES, 2)
        pbReceiveItem(:REPEL)
        next 1
      else
        next 1
      end

    else
      pbMessage(_INTL("Collect another sample to condense them into a Repel."))
      next 1
    end
  end
  next 0
})

ItemHandlers::UseFromBag.add(:ODDKEYSTONE, proc { |item|
  TOTAL_SPIRITS_NEEDED = 108
  nbSpirits = pbGet(VAR_ODDKEYSTONE_NB)
  if nbSpirits < TOTAL_SPIRITS_NEEDED
    nbNeeded = TOTAL_SPIRITS_NEEDED - nbSpirits
    pbBGMPlay("IKnowWhatYouAre")
    Kernel.pbMessage(_INTL("<c3=FF0000,000000>* {1} left.\\C[0]", nbNeeded.to_s))
  else
    Kernel.pbMessage(_INTL("The Odd Keystone appears to be moving on its own."))
    Kernel.pbMessage(_INTL("It seems as if some poweful energy is trying to escape from it."))
    if (Kernel.pbMessage(_INTL("Let it out?"), [_INTL("No"), _INTL("Yes")], 0)) == 1
      $PokemonGlobal.spiritomb = true
      pbWildBattle(:SPIRITOMB, 27)
      pbSet(VAR_ODDKEYSTONE_NB, 0)
    end
    next 1
  end
})

def useFavoriteOutfit()
  cmd_switch = isWearingFavoriteOutfit() ? _INTL("Take off favorite outfit") : _INTL("Switch to favorite outfit")
  cmd_mark_favorite = _INTL("Mark current outfit as favorite")
  cmd_cancel = _INTL("Cancel")

  options = [cmd_switch, cmd_mark_favorite, cmd_cancel]
  choice = optionsMenu(options)
  if options[choice] == cmd_switch
    switchToFavoriteOutfit()
  elsif options[choice] == cmd_mark_favorite
    pbSEPlay("shiny", 80, 100)
    $Trainer.favorite_clothes = $Trainer.clothes
    $Trainer.favorite_hat = $Trainer.hat
    $Trainer.favorite_hat2 = $Trainer.hat2
    pbMessage(_INTL("Your favorite outfit was updated!"))
  end
end

def switchToFavoriteOutfit()
  if !$Trainer.favorite_clothes && !$Trainer.favorite_hat && !$Trainer.favorite_hat2
    pbMessage(_INTL("You can mark clothes and hats as your favorites in the outfits menu and use this to quickly switch to them!"))
    return 0
  end

  if isWearingFavoriteOutfit()
    if (Kernel.pbConfirmMessage(_INTL("Remove your favorite outfit?")))
      last_worn_clothes_is_favorite = $Trainer.last_worn_outfit == $Trainer.favorite_clothes
      last_worn_hat_is_favorite = $Trainer.last_worn_hat == $Trainer.favorite_hat
      last_worn_hat2_is_favorite = $Trainer.last_worn_hat2 == $Trainer.favorite_hat2
      if (last_worn_clothes_is_favorite && last_worn_hat_is_favorite && last_worn_hat2_is_favorite)
        $Trainer.last_worn_outfit = getDefaultClothes(getPlayerGenderId)
      end
      playOutfitChangeAnimation()
      putOnClothes($Trainer.last_worn_outfit, true) # if $Trainer.favorite_clothes
      putOnHat($Trainer.last_worn_hat, true, false) # if $Trainer.favorite_hat
      putOnHat($Trainer.last_worn_hat2, true, true) # if $Trainer.favorite_hat2

    else
      return 0
    end

  else
    if (Kernel.pbConfirmMessage(_INTL("Put on your favorite outfit?")))
      echoln "favorite clothes: #{$Trainer.favorite_clothes}, favorite hat: #{$Trainer.favorite_hat}, favorite hat2: #{$Trainer.favorite_hat2}"

      playOutfitChangeAnimation()
      putOnClothes($Trainer.favorite_clothes, true) if $Trainer.favorite_clothes
      putOnHat($Trainer.favorite_hat, true, false) if $Trainer.favorite_hat
      putOnHat($Trainer.favorite_hat2, true, true) if $Trainer.favorite_hat2
    else
      return 0
    end
  end
end

def useRocketUniform()
  return 0 if !$game_switches[SWITCH_JOINED_TEAM_ROCKET]
  if isWearingTeamRocketOutfit()
    if (Kernel.pbConfirmMessage(_INTL("Remove the Team Rocket uniform?")))
      if ($Trainer.last_worn_outfit == CLOTHES_TEAM_ROCKET_MALE || $Trainer.last_worn_outfit == CLOTHES_TEAM_ROCKET_FEMALE) && $Trainer.last_worn_hat == HAT_TEAM_ROCKET
        $Trainer.last_worn_outfit = getDefaultClothes(getPlayerGenderId)
      end
      playOutfitChangeAnimation()
      putOnClothes($Trainer.last_worn_outfit, true)
      putOnHat($Trainer.last_worn_hat, true)
    else
      return 0
    end
  else
    if (Kernel.pbConfirmMessage(_INTL("Put on the Team Rocket uniform?")))
      playOutfitChangeAnimation()
      gender = pbGet(VAR_TRAINER_GENDER)
      if gender == GENDER_MALE
        putOnClothes(CLOTHES_TEAM_ROCKET_MALE, true)
      else
        putOnClothes(CLOTHES_TEAM_ROCKET_FEMALE, true)
      end
      putOnHat(HAT_TEAM_ROCKET, true)
      #$scene.reset_map(true)
    end
  end
  return 1
end


def useMagmaUniform()
  return 0 if !$game_switches[SWITCH_JOINED_TEAM_MAGMA]
  if isWearingTeamMagmaOutfit()
    if (Kernel.pbConfirmMessage(_INTL("Remove the Team Magma uniform?")))
      if ($Trainer.last_worn_outfit == CLOTHES_TEAM_MAGMA_M || $Trainer.last_worn_outfit == CLOTHES_TEAM_MAGMA_F) && $Trainer.last_worn_hat == HAT_TEAM_MAGMA
        gender = pbGet(VAR_TRAINER_GENDER)
        $Trainer.last_worn_outfit = getDefaultClothes(gender)
      end
      playOutfitChangeAnimation()
      putOnClothes($Trainer.last_worn_outfit, true)
      putOnHat($Trainer.last_worn_hat, true)
    else
      return 0
    end
  else
    if (Kernel.pbConfirmMessage(_INTL("Put on the Team Magma uniform?")))
      playOutfitChangeAnimation()
      gender = pbGet(VAR_TRAINER_GENDER)
      if gender == GENDER_MALE
        putOnClothes(CLOTHES_TEAM_MAGMA_M, true)
      else
        putOnClothes(CLOTHES_TEAM_MAGMA_F, true)
      end
      putOnHat(HAT_TEAM_MAGMA, true)
    end
  end
  return 1
end



def useAquaUniform()
  return 0 if !$game_switches[SWITCH_JOINED_TEAM_AQUA]
  if isWearingTeamAquaOutfit()
    if (Kernel.pbConfirmMessage(_INTL("Remove the Team Aqua uniform?")))
      if ($Trainer.last_worn_outfit == CLOTHES_TEAM_AQUA_M || $Trainer.last_worn_outfit == CLOTHES_TEAM_AQUA_F) && $Trainer.last_worn_hat == HAT_TEAM_AQUA
        gender = pbGet(VAR_TRAINER_GENDER)
        $Trainer.last_worn_outfit = getDefaultClothes(gender)
      end
      playOutfitChangeAnimation()
      putOnClothes($Trainer.last_worn_outfit, true)
      putOnHat($Trainer.last_worn_hat, true)
    else
      return 0
    end
  else
    if (Kernel.pbConfirmMessage(_INTL("Put on the Team Aqua uniform?")))
      playOutfitChangeAnimation()
      gender = pbGet(VAR_TRAINER_GENDER)
      if gender == GENDER_MALE
        putOnClothes(CLOTHES_TEAM_AQUA_M, true)
      else
        putOnClothes(CLOTHES_TEAM_AQUA_F, true)
      end
      putOnHat(HAT_TEAM_AQUA, true)
    end
  end
  return 1
end


def useDreamMirror
  visitedMap = $PokemonGlobal.visitedMaps[pbGet(226)]
  map_name = visitedMap ? getMapName(pbGet(226)).to_s : _INTL("an unknown location")

  Kernel.pbMessage(_INTL("You peeked into the Dream Mirror..."))

  Kernel.pbMessage(_INTL("You can see a faint glimpse of {1} in the reflection.", map_name))
end

def useStrangePlant
  if darknessEffectOnCurrentMap()
    Kernel.pbMessage(_INTL("The strange plant appears to be glowing."))
    $scene.spriteset.addUserSprite(LightEffect_GlowPlant.new($game_player))
  else
    Kernel.pbMessage(_INTL("It had no effect"))
  end

end

# DREAMMIRROR
ItemHandlers::UseFromBag.add(:DREAMMIRROR, proc { |item|
  useDreamMirror
  next 1
})

ItemHandlers::UseInField.add(:DREAMMIRROR, proc { |item|
  useDreamMirror
  next 1
})

# STRANGE PLANT
ItemHandlers::UseFromBag.add(:STRANGEPLANT, proc { |item|
  useStrangePlant()
  next 1
})

ItemHandlers::UseInField.add(:STRANGEPLANT, proc { |item|
  useStrangePlant()
  next 1
})

ItemHandlers::UseFromBag.add(:MAGICBOOTS, proc { |item|
  if $DEBUG
    if Kernel.pbConfirmMessageSerious(_INTL("Take off the Magic Boots?"))
      $DEBUG = false
    end
  else
    if Kernel.pbConfirmMessageSerious(_INTL("Put on the Magic Boots?"))
      Kernel.pbMessage(_INTL("Debug mode is now active."))
      $game_switches[ENABLED_DEBUG_MODE_AT_LEAST_ONCE] = true # got debug mode (for compatibility)
      $DEBUG = true
    end
  end
  next 1
})

#########################
##  DNA SPLICERS  #######
#########################

ItemHandlers::UseOnPokemon.add(:INFINITESPLICERS, proc { |item, pokemon, scene|
  next true if pbDNASplicing(pokemon, scene, item)
  next false
})

ItemHandlers::UseOnPokemon.add(:DNASPLICERS, proc { |item, pokemon, scene|
  next true if pbDNASplicing(pokemon, scene, item)
  next false
})

ItemHandlers::UseInField.add(:DNASPLICERS, proc { |item|
  fusion_success = useSplicerFromField(item)
  next 3 if fusion_success
  next false
})

ItemHandlers::UseInField.add(:SUPERSPLICERS, proc { |item|
  fusion_success = useSplicerFromField(item)
  next 3 if fusion_success
  next false
})

ItemHandlers::UseInField.add(:INFINITESPLICERS, proc { |item|
  fusion_success = useSplicerFromField(item)
  next true if fusion_success
  next false
})

ItemHandlers::UseInField.add(:INFINITESPLICERS2, proc { |item|
  fusion_success = useSplicerFromField(item)
  next true if fusion_success
  next false
})

ItemHandlers::UseInField.copy(:INFINITESPLICERS2, :PREMIERSPLICERS)

def isSuperSplicersMechanics(item)
  return [:SUPERSPLICERS, :INFINITESPLICERS2, :PREMIERSPLICERS].include?(item)
end

def useSplicerFromField(item)
  scene = PokemonParty_Scene.new
  scene.pbStartScene($Trainer.party, _INTL("Select a Pokémon"))
  screen = PokemonPartyScreen.new(scene, $Trainer.party)
  chosen = screen.pbChoosePokemon(_INTL("Select a Pokémon"))
  pokemon = $Trainer.party[chosen]
  fusion_success = pbDNASplicing(pokemon, scene, item)
  screen.pbEndScene
  scene.dispose
  return fusion_success
end

ItemHandlers::UseOnPokemon.add(:DNAREVERSER, proc { |item, pokemon, scene|
  if !pokemon.isFusion?
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
  if Kernel.pbConfirmMessage(_INTL("Should {1} be reversed?", pokemon.name))
    reverseFusion(pokemon)
    scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
    scene.pbRefresh
    next true
  end

  next false
})

def reverseFusion(pokemon)
  if pokemon.owner.name == "RENTAL"
    pbMessage(_INTL("You cannot reverse a rental pokémon!"))
    return
  end

  body = getBasePokemonID(pokemon.species, true)
  head = getBasePokemonID(pokemon.species, false)
  newspecies = (head) * Settings::NB_POKEMON + body

  body_exp = pokemon.exp_when_fused_body
  head_exp = pokemon.exp_when_fused_head

  pokemon.exp_when_fused_body = head_exp
  pokemon.exp_when_fused_head = body_exp

  pokemon.head_shiny, pokemon.body_shiny = pokemon.body_shiny, pokemon.head_shiny
  pokemon.original_body, pokemon.original_head = pokemon.original_head, pokemon.original_body
  # play animation
  pbFadeOutInWithMusic(99999) {
    fus = PokemonEvolutionScene.new
    fus.pbStartScreen(pokemon, newspecies, true)
    fus.pbEvolution(false, true)
    fus.pbEndScreen
  }
end

ItemHandlers::UseOnPokemon.add(:INFINITEREVERSERS, proc { |item, pokemon, scene|
  if !pokemon.isFusion?
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
  if Kernel.pbConfirmMessage(_INTL("Should {1} be reversed?", pokemon.name))
    body = getBasePokemonID(pokemon.species, true)
    head = getBasePokemonID(pokemon.species, false)
    newspecies = (head) * Settings::NB_POKEMON + body

    body_exp = pokemon.exp_when_fused_body
    head_exp = pokemon.exp_when_fused_head

    pokemon.exp_when_fused_body = head_exp
    pokemon.exp_when_fused_head = body_exp

    # play animation
    pbFadeOutInWithMusic(99999) {
      fus = PokemonEvolutionScene.new
      fus.pbStartScreen(pokemon, newspecies, true)
      fus.pbEvolution(false, true)
      fus.pbEndScreen
      scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
      scene.pbRefresh
    }
    next true
  end

  next false
})

#
# def pbDNASplicing(pokemon, scene, supersplicers = false, superSplicer = false)
#   if (pokemon.species <= NB_POKEMON)
#     if pokemon.fused != nil
#       if $Trainer.party.length >= 6
#         scene.pbDisplay("Your party is full! You can't unfuse {1}.", pokemon.name)
#         return false
#       else
#         $Trainer.party[$Trainer.party.length] = pokemon.fused
#         pokemon.fused = nil
#         pokemon.form = 0
#         scene.pbHardRefresh
#         scene.pbDisplay("{1} changed Forme!", pokemon.name)
#         return true
#       end
#     else
#       chosen = scene.pbChoosePokemon("Fuse with which Pokémon?")
#       if chosen >= 0
#         poke2 = $Trainer.party[chosen]
#         if (poke2.species <= NB_POKEMON) && poke2 != pokemon
#           #check if fainted
#           if pokemon.hp == 0 || poke2.hp == 0
#             scene.pbDisplay("A fainted Pokémon cannot be fused!")
#             return false
#           end
#           if pbFuse(pokemon, poke2, supersplicers)
#             pbRemovePokemonAt(chosen)
#           end
#         elsif pokemon == poke2
#           scene.pbDisplay("{1} can't be fused with itself!", pokemon.name)
#           return false
#         else
#           scene.pbDisplay("{1} can't be fused with {2}.", poke2.name, pokemon.name)
#           return false
#
#         end
#
#       else
#         return false
#       end
#     end
#   else
#     return true if pbUnfuse(pokemon, scene, supersplicers)
#
#     #unfuse
#   end
# end
#
# def pbUnfuse(pokemon, scene, supersplicers, pcPosition = nil)
#   #pcPosition nil   : unfusing from party
#   #pcPosition [x,x] : unfusing from pc
#   #
#
#   if (pokemon.obtain_method == 2 || pokemon.ot != $Trainer.name) # && !canunfuse
#     scene.pbDisplay("You can't unfuse a Pokémon obtained in a trade!")
#     return false
#   else
#     if Kernel.pbConfirmMessageSerious("Should {1} be unfused?", pokemon.name)
#       if pokemon.species > (NB_POKEMON * NB_POKEMON) + NB_POKEMON #triple fusion
#         scene.pbDisplay("{1} cannot be unfused.", pokemon.name)
#         return false
#       elsif $Trainer.party.length >= 6 && !pcPosition
#         scene.pbDisplay("Your party is full! You can't unfuse {1}.", pokemon.name)
#         return false
#       else
#         scene.pbDisplay("Unfusing ... ")
#         scene.pbDisplay(" ... ")
#         scene.pbDisplay(" ... ")
#
#         bodyPoke = getBasePokemonID(pokemon.species, true)
#         headPoke = getBasePokemonID(pokemon.species, false)
#
#
#         if pokemon.exp_when_fused_head == nil || pokemon.exp_when_fused_body == nil
#           new_level = calculateUnfuseLevelOldMethod(pokemon, supersplicers)
#           body_level = new_level
#           head_level = new_level
#           poke1 = Pokemon.new(bodyPoke, body_level)
#           poke2 = Pokemon.new(headPoke, head_level)
#         else
#           exp_body = pokemon.exp_when_fused_body + pokemon.exp_gained_since_fused
#           exp_head = pokemon.exp_when_fused_head + pokemon.exp_gained_since_fused
#
#           poke1 = Pokemon.new(bodyPoke, pokemon.level)
#           poke2 = Pokemon.new(headPoke, pokemon.level)
#           poke1.exp = exp_body
#           poke2.exp = exp_head
#         end
#
#         #poke1 = PokeBattle_Pokemon.new(bodyPoke, lev, $Trainer)
#         #poke2 = PokeBattle_Pokemon.new(headPoke, lev, $Trainer)
#
#         if pcPosition == nil
#           box = pcPosition[0]
#           index = pcPosition[1]
#           $PokemonStorage.pbStoreToBox(poke2, box, index)
#         else
#           Kernel.pbAddPokemonSilent(poke2, poke2.level)
#         end
#         #On ajoute l'autre dans le pokedex aussi
#         $Trainer.seen[poke1.species] = true
#         $Trainer.owned[poke1.species] = true
#         $Trainer.seen[poke2.species] = true
#         $Trainer.owned[poke2.species] = true
#
#         pokemon.species = poke1.species
#         pokemon.level = poke1.level
#         pokemon.name = poke1.name
#         pokemon.moves = poke1.moves
#         pokemon.obtain_method = 0
#         poke1.obtain_method = 0
#
#         #scene.pbDisplay(p1.to_s + " " + p2.to_s)
#         scene.pbHardRefresh
#         scene.pbDisplay("Your Pokémon were successfully unfused! ")
#         return true
#       end
#     end
#   end
# end

def calculateUnfuseLevelOldMethod(pokemon, supersplicers)
  if pokemon.level > 1
    if supersplicers
      lev = pokemon.level * 0.9
    else
      lev = pokemon.obtain_method == 2 ? pokemon.level * 0.65 : pokemon.level * 0.75
    end
  else
    lev = 1
  end
  return lev.floor
end

def drawFusionPreviewText(viewport, text, x, y)
  label_base_color = Color.new(248, 248, 248)
  label_shadow_color = Color.new(104, 104, 104)
  overlay = BitmapSprite.new(Graphics.width, Graphics.height, viewport).bitmap
  textpos = [[text, x, y, 0, label_base_color, label_shadow_color]]
  pbDrawTextPositions(overlay, textpos)
end

def drawPokemonType(pokemon_id, x_pos = 192, y_pos = 264)
  width = 66

  viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
  viewport.z = 1000001

  overlay = BitmapSprite.new(Graphics.width, Graphics.height, viewport).bitmap

  pokemon = GameData::Species.get(pokemon_id)
  typebitmap = AnimatedBitmap.new("Graphics/Pictures/types")
  type1_number = GameData::Type.get(pokemon.type1).id_number
  type2_number = GameData::Type.get(pokemon.type2).id_number
  type1rect = Rect.new(0, type1_number * 28, 64, 28)
  type2rect = Rect.new(0, type2_number * 28, 64, 28)
  if pokemon.type1 == pokemon.type2
    overlay.blt(x_pos + (width / 2), y_pos, typebitmap.bitmap, type1rect)
  else
    overlay.blt(x_pos, y_pos, typebitmap.bitmap, type1rect)
    overlay.blt(x_pos + width, y_pos, typebitmap.bitmap, type2rect)
  end
  return viewport
end

ItemHandlers::UseOnPokemon.add(:SUPERSPLICERS, proc { |item, pokemon, scene|
  next true if pbDNASplicing(pokemon, scene, item)
})

def returnItemsToBag(pokemon, poke2)

  it1 = pokemon.item
  it2 = poke2.item
  if it1 != nil
    $PokemonBag.pbStoreItem(it1, 1)
  end
  if it2 != nil
    $PokemonBag.pbStoreItem(it2, 1)
  end
  pokemon.item = nil
  poke2.item = nil
end

# A AJOUTER: l'attribut dmgup ne modifie presentement pas
#           le damage d'une attaque
#
ItemHandlers::UseOnPokemon.add(:DAMAGEUP, proc { |item, pokemon, scene|
  move = scene.pbChooseMove(pokemon, _INTL("Boost Damage of which move?"))
  if move >= 0
    # if pokemon.moves[move].damage==0 ||  pokemon.moves[move].accuracy<=5 || pokemon.moves[move].dmgup >=3
    #  scene.pbDisplay("It won't have any effect.")
    #  next false
    # else
    # pokemon.moves[move].dmgup+=1
    # pokemon.moves[move].damage +=5
    # pokemon.moves[move].accuracy -=5

    # movename=PBMoves.getName(pokemon.moves[move].id)
    # scene.pbDisplay("{1}'s damage increased.",movename)
    # next true
    scene.pbDisplay(_INTL("This item has not been implemented into the game yet. It had no effect."))
    next false
    # end
  end
})

##New "stones"
# ItemHandlers::UseOnPokemon.add(:UPGRADE, proc { |item, pokemon, scene|
#   if (pokemon.isShadow? rescue false)
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   end
#   newspecies = pbCheckEvolution(pokemon, item)
#   if newspecies <= 0
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   else
#     pbFadeOutInWithMusic(99999) {
#       evo = PokemonEvolutionScene.new
#       evo.pbStartScreen(pokemon, newspecies)
#       evo.pbEvolution(false)
#       evo.pbEndScreen
#       scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
#       scene.pbRefresh
#     }
#     next true
#   end
# })
#
# ItemHandlers::UseOnPokemon.add(:DUBIOUSDISC, proc { |item, pokemon, scene|
#   if (pokemon.isShadow? rescue false)
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   end
#   newspecies = pbCheckEvolution(pokemon, item)
#   if newspecies <= 0
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   else
#     pbFadeOutInWithMusic(99999) {
#       evo = PokemonEvolutionScene.new
#       evo.pbStartScreen(pokemon, newspecies)
#       evo.pbEvolution(false)
#       evo.pbEndScreen
#       scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
#       scene.pbRefresh
#     }
#     next true
#   end
# })
#
# ItemHandlers::UseOnPokemon.add(:ICESTONE, proc { |item, pokemon, scene|
#   if (pokemon.isShadow? rescue false)
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   end
#   newspecies = pbCheckEvolution(pokemon, item)
#   if newspecies <= 0
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   else
#     pbFadeOutInWithMusic(99999) {
#       evo = PokemonEvolutionScene.new
#       evo.pbStartScreen(pokemon, newspecies)
#       evo.pbEvolution(false)
#       evo.pbEndScreen
#       scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
#       scene.pbRefresh
#     }
#     next true
#   end
# })
# #
# ItemHandlers::UseOnPokemon.add(:MAGNETSTONE, proc { |item, pokemon, scene|
#   if (pokemon.isShadow? rescue false)
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   end
#   newspecies = pbCheckEvolution(pokemon, item)
#   if newspecies <= 0
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   else
#     pbFadeOutInWithMusic(99999) {
#       evo = PokemonEvolutionScene.new
#       evo.pbStartScreen(pokemon, newspecies)
#       evo.pbEvolution(false)
#       evo.pbEndScreen
#       scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
#       scene.pbRefresh
#     }
#     next true
#   end
# })

# easter egg for evolving shellder into slowbro's tail
ItemHandlers::UseOnPokemon.add(:SLOWPOKETAIL, proc { |item, pokemon, scene|
  next evolveSlowpokeTail(item, pokemon, scene)
})

def evolveSlowpokeTail(item, pokemon, scene)
  if pokemon.species != :SHELLDER
    pbMessage(_INTL("It won't have any effect."))
    return false
  end
  pbFadeOutInWithMusic(99999) {
    evo = PokemonEvolutionScene.new
    evo.pbStartScreen(pokemon, :B90H80)
    evo.pbEvolution(false)
    evo.pbEndScreen
    if scene.respond_to?(:pbHasAnnotations) && scene.pbHasAnnotations?
      scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
    end
    scene.pbRefresh
  }
  return true
end

#
# ItemHandlers::UseOnPokemon.add(:SHINYSTONE, proc { |item, pokemon, scene|
#   if (pokemon.isShadow? rescue false)
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   end
#   newspecies = pbCheckEvolution(pokemon, item)
#   if newspecies <= 0
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   else
#     pbFadeOutInWithMusic(99999) {
#       evo = PokemonEvolutionScene.new
#       evo.pbStartScreen(pokemon, newspecies)
#       evo.pbEvolution(false)
#       evo.pbEndScreen
#       scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
#       scene.pbRefresh
#     }
#     next true
#   end
# })
#
# ItemHandlers::UseOnPokemon.add(:DAWNSTONE, proc { |item, pokemon, scene|
#   if (pokemon.isShadow? rescue false)
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   end
#   newspecies = pbCheckEvolution(pokemon, item)
#   if newspecies <= 0
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   else
#     pbFadeOutInWithMusic(99999) {
#       evo = PokemonEvolutionScene.new
#       evo.pbStartScreen(pokemon, newspecies)
#       evo.pbEvolution(false)
#       evo.pbEndScreen
#       scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
#       scene.pbRefresh
#     }
#     next true
#   end
# })
ItemHandlers::UseOnPokemon.add(:POISONMUSHROOM, proc { |item, pkmn, scene|
  if pkmn.status != :POISON
    pkmn.status = :POISON
    scene.pbRefresh
    scene.pbDisplay(_INTL("{1} was poisoned from eating the mushroom.", pkmn.name))
  end
  next pbHPItem(pkmn, 10, scene)
})
ItemHandlers::BattleUseOnPokemon.add(:POISONMUSHROOM, proc { |item, pokemon, battler, choices, scene|
  if pokemon.status != :POISON
    pokemon.status = :POISON
    scene.pbRefresh
    scene.pbDisplay(_INTL("{1} was poisoned from eating the mushroom.", pokemon.name))
  end
  pbBattleHPItem(pokemon, battler, 10, scene)
})

ItemHandlers::UseOnPokemon.add(:TINYMUSHROOM, proc { |item, pkmn, scene|
  next pbHPItem(pkmn, 10, scene)
})
ItemHandlers::BattleUseOnPokemon.add(:TINYMUSHROOM, proc { |item, pokemon, battler, choices, scene|
  next pbBattleHPItem(pokemon, battler, 50, scene)
})
ItemHandlers::UseOnPokemon.add(:BIGMUSHROOM, proc { |item, pkmn, scene|
  next pbHPItem(pkmn, 10, scene)
})
ItemHandlers::BattleUseOnPokemon.add(:BIGMUSHROOM, proc { |item, pokemon, battler, choices, scene|
  next pbBattleHPItem(pokemon, battler, 50, scene)
})
ItemHandlers::UseOnPokemon.add(:BALMMUSHROOM, proc { |item, pkmn, scene|
  next pbHPItem(pkmn, 999, scene)
})
ItemHandlers::BattleUseOnPokemon.add(:BALMMUSHROOM, proc { |item, pokemon, battler, choices, scene|
  next pbBattleHPItem(pokemon, battler, 999, scene)
})


ItemHandlers::UseOnPokemon.add(:FLAMEORB, proc { |item, pkmn, scene|
  if pkmn.status != :BURN
    pkmn.status = :BURN
    scene.pbRefresh
    scene.pbDisplay(_INTL("{1} was burned.", pkmn.name))
  end
  next false
})

ItemHandlers::UseOnPokemon.add(:TOXICORB, proc { |item, pkmn, scene|
  if pkmn.status != :POISON
    pkmn.status = :POISON
    scene.pbRefresh
    scene.pbDisplay(_INTL("{1} was poisoned.", pkmn.name))
  end
  next false
})

ItemHandlers::UseOnPokemon.add(:FROSTORB, proc { |item, pkmn, scene|
  if pkmn.status != :FROZEN
    pkmn.status = :FROZEN
    scene.pbRefresh
    scene.pbDisplay(_INTL("{1} got frostbite.", pkmn.name))
  end
  next false
})

ItemHandlers::UseOnPokemon.add(:SHOCKORB, proc { |item, pkmn, scene|
  if pkmn.status != :PARALYSIS
    pkmn.status = :PARALYSIS
    scene.pbRefresh
    scene.pbDisplay(_INTL("{1} got paralyzed.", pkmn.name))
  end
  next false
})

ItemHandlers::UseOnPokemon.add(:TUTORMACHINE, proc { |item, pkmn, scene|
  pbTutorMoveScreen(pkmn)
  next false
})

ItemHandlers::UseOnPokemon.add(:TEACHYTV, proc { |item, pkmn, scene|
  pbExpertTutorMoveScreen(pkmn)
  next false
})

ItemHandlers::UseOnPokemon.add(:BADINCUBATOR, proc { |item, pkmn, scene|
  if $Trainer.money < 4000
    Kernel.pbMessage("Broke Ass.")
    next false
  end
  playingBGS = nil
  playingBGM = nil
  if $game_system && $game_system.is_a?(Game_System)
    playingBGS = $game_system.getPlayingBGS
    playingBGM = $game_system.getPlayingBGM
    $game_system.bgm_pause
    $game_system.bgs_pause
  end
  pbBGMPlay("ClaireTheme")
  if pbRelearnEggMoveScreen(pkmn)
    Kernel.pbMessage("The Bad Incubator took $4000.")
    $Trainer.money -= 4000
  end
  if $game_system && $game_system.is_a?(Game_System)
    $game_system.bgm_resume(playingBGM)
    $game_system.bgs_resume(playingBGS)
  end
  next false
})

ItemHandlers::UseOnPokemon.add(:OMNITUTOR, proc { |item, pkmn, scene|
  playingBGS = nil
  playingBGM = nil
  if $game_system && $game_system.is_a?(Game_System)
    playingBGS = $game_system.getPlayingBGS
    playingBGM = $game_system.getPlayingBGM
    $game_system.bgm_pause
    $game_system.bgs_pause
  end
  pbBGMPlay("ClaireTheme")
  pbTowerMoveScreen(pkmn)
  if $game_system && $game_system.is_a?(Game_System)
    $game_system.bgm_resume(playingBGM)
    $game_system.bgs_resume(playingBGS)
  end
  next false
})

ItemHandlers::UseOnPokemon.add(:TUTORNTMACHINE, proc { |item, pkmn, scene|
  next false if pkmn.numMoves == 1
  choice = nil
  pbFadeOutIn {
    scene = PokemonSummary_Scene.new
    screen = PokemonSummaryScreen.new(scene)
    choice = screen.pbStartForgetScreen([pkmn], 0, nil)
  }
  next false if choice < 0
  pkmn.forget_move_at_index(choice)
  next false
})

ItemHandlers::UseOnPokemon.add(:SINNOHCOIN, proc { |item, pkmn, scene|
  if pkmn.isSpecies?(:ROTOM)
    transForm(pkmn, :WASHROTOM)
    next true
  end
  if pkmn.isSpecies?(:WASHROTOM)
    transForm(pkmn, :ROTOM)
    next true
  end
  next false
})

ItemHandlers::UseOnPokemon.copy(:SINNOHCOIN, :HISUICOIN, :HOKKAIDOCOIN)

ItemHandlers::UseOnPokemon.add(:GIMMIGHOULCOIN, proc { |item, pkmn, scene|
  if pkmn.isSpecies?(:ROTOM)
    transForm(pkmn, :WASHROTOM)
    next false
  end
  if pkmn.isSpecies?(:WASHROTOM)
    transForm(pkmn, :ROTOM)
    next false
  end
  if pkmn.isSpecies?(:GIMMIGHOUL)
    transForm(pkmn, :GIMMIGHOULROAMING)
    next false
  end
  if pkmn.isSpecies?(:GIMMIGHOULROAMING)
    transForm(pkmn, :GIMMIGHOUL)
    next false
  end
  next false
})

ItemHandlers::UseOnPokemon.add(:ICESPHERE, proc { |item, pkmn, scene|
  REGIONALLIST.each do |regional|
    next if !regional.include?(pkmn.species)
    regional.each_with_index do |region, i|
      next if region != pkmn.species
      transForm(pkmn, regional[(i+1) % regional.length])
      break
    end
  end
  next false
})

ItemHandlers::UseOnPokemon.copy(:ICESPHERE, :FIRESPHERE, :LIGHTNINGSPHERE)

ItemHandlers::UseOnPokemon.add(:ROTOMCATALOG, proc { |item, pkmn, scene|
  next false if ![:ROTOM, :WASHROTOM, :HEATROTOM, :FROSTROTOM, :FANROTOM, :MOWROTOM, :STEREOROTOM, :BIKEROTOMMIRAIDON, :BIKEROTOMKORAIDON, :BIKEROTOMCYCLIZAR, :PHONEROTOM, :DRONEROTOM].include?(pkmn.species)
  formlist = []
  namelist = []
  pkmn.getFormList("Rotom")[0].each do |rotom|
    formname = rotom.form_name
    formname = "Rotom" if formname.nil?
    formlist.push(rotom.form)
    namelist.push(formname)
  end
  next false if namelist.length == 0
  commandtext = _INTL("Select Rotom Form")
  command = scene.pbShowCommands(commandtext, namelist)
  transForm(pkmn, [:ROTOM, :WASHROTOM, :HEATROTOM, :FROSTROTOM, :FANROTOM, :MOWROTOM, :STEREOROTOM, :BIKEROTOMMIRAIDON, :PHONEROTOM, :DRONEROTOM][formlist[command]])
  next false
})

ItemHandlers::UseOnPokemon.add(:MODIFIEDBOOSTERENERGY, proc { |item, pkmn, scene|
  next false if pkmn.species == :OMNIMON
  PARADOXLIST.each do |unparadox, paradox|
    if unparadox.include?(pkmn.species)
      if pkmn.unparadox.nil?
        pkmn.unparadox = pkmn.species
      end
      transForm(pkmn, paradox[0])
      break
    end
    if paradox.include?(pkmn.species)
      paradox.each_with_index do |para, i|
        next if para != pkmn.species
        if i == paradox.length - 1
          if !pkmn.unparadox.nil? && unparadox.include?(pkmn.unparadox)
            transForm(pkmn, pkmn.unparadox)
          else
            transForm(pkmn, unparadox[0])
          end
          pkmn.unparadox = nil
        else
          transForm(pkmn, paradox[i+1])
        end
        break
      end
      break
    end
  end
  next false
})

ItemHandlers::UseOnPokemon.add(:MEGASHARD, proc { |item, pkmn, scene|
  megalist = {
    :METALGREYMON => :WARGREYMON,
    :WEREGARURUMON => :METALGARURUMON,
    :LILLYMON => :ROSEMON
  }
  megalist.each do |unmega, mega|
    if unmega == pkmn.species
      transForm(pkmn, mega)
      break
    end
    if mega == pkmn.species
      transForm(pkmn, unmega)
      break
    end
  end
  next false
})

ItemHandlers::UseOnPokemon.add(:OMNIDRIVE, proc { |item, pkmn, scene|
  upgradelist = {
    [:LUGIA] => [[:AEROBLAST]],
    [:VESPIQUEN] => [[:ATTACKORDER]],
    [:CHARMANDER, :CHARMELEON, :CHARIZARD, :AGUMON, :GREYMON, :METALGREYMON, :WARGREYMON, :OMNIMON] => [[:BLASTBURN]],
    [:ZORUA, :ZOROARK, :HISUIZORUA, :HISUIZOROARK] => [[:BITTERMALICE]],
    [:TORCHIC, :COMBUSKEN, :BLAZIKEN] => [[:BLAZEKICK]],
    [:RESHIRAM, :ZEKROM] => [[:BLUEFLARE], [:BOLTSTRIKE]],
    [:TYRANTRUM] => [[:BODYPRESS]],
    [:CUBONE, :MAROWAK, :ALOLACUBONE, :ALOLAMAROWAK] => [[:BONEMERANG]],
    [:IGGLYBUFF, :JIGGLYPUFF, :WIGGLYTUFF, :SCREAMTAIL] => [[:BOOMBURST]],
    [:ENTEI, :GOUGINGFIRE] => [[:BURNINGBULWARK]],
    [:TYNAMO, :EELEKTRICK, :EELEKTROSS] => [[:CHARGEBEAM]],
    [:JANGMOO, :HAKAMOO, :KOMMOO] => [[:CLANGINGSCALES]],
    [:CHIMCHAR, :MONFERNO, :INFERNAPE] => [[:CLOSECOMBAT]],
    [:PORYGON, :PORYGON2, :PORYGONZ] => [[:CONVERSION, :CONVERSION2], [:CONVERSION2, :CONVERSION3]],
    [:LARVITAR, :PUPITAR, :TYRANITAR, :IRONTHORNS] => [[:CRUNCH]],
    [:REGIGIGAS] => [[:CRUSHGRIP]],
    [:KANGASKHAN, :HITMONCHAN] => [[:DIZZYPUNCH]],
    [:DEINO, :ZWEILOUS, :HYDREIGON, :IRONJUGULIS] => [[:DARKPULSE], [:DRACOMETEOR]],
    [:GIBLE, :GABITE, :GARCHOMP, :ALPHAMON] => [[:DRAGONCLAW]],
    [:TURTWIG, :GROTLE, :TORTERRA] => [[:EARTHQUAKE]],
    [:KOFFING, :WEEZING, :GALARWEEZING, :CREEPER, :GRIMER, :MUK, :ALOLAGRIMER, :ALOLAMUK, :SNORUNT, :GLALIE, :FROSLASS] => [[:EXPLOSION]],
    [:DRATINI, :DRAGONAIR, :DRAGONITE] => [[:EXTREMESPEED]],
    [:BUNEARY, :LOPUNNY] => [[:FAKEOUT]],
    [:LARVESTA, :VOLCARONA, :SLITHERWING, :IRONMOTH] => [[:FIERYDANCE, :TORCHSONG]],
    [:MOLTRES, :GALARMOLTRES] => [[:FIERYWRATH]],
    [:WIMPOD, :GOLISOPOD, :LARVESTA, :VOLCARONA, :SLITHERWING, :IRONMOTH] => [[:FIRSTIMPRESSION, :MAXXSPEED]],
    [:PIPLUP, :PRINPLUP, :EMPOLEON] => [[:FLASHCANNON]],
    [:DIANCIE, :MAGEARNA] => [[:DIAMONDSTORM], [:FLEURCANNON]],
    [:ARTICUNO, :GALARARTICUNO] => [[:FREEZINGGLARE]],
    [:BULBASAUR, :IVYSAUR, :VENUSAUR, :PALMON, :TOGEMON, :LILLYMON, :ROSEMON, :ROSEMONBM] => [[:FRENZYPLANT]],
    [pkmn.species, pkmn.materials].flatten => [[:HIDDENPOWER, :TERABLAST], [:FOCUSBLAST]],
    [:CELEBI] => [[:FUTURESIGHT], [:SEEDFLARE]],
    [:BUNEARY, :LOPUNNY, :HITMONLEE] => [[:HIJUMPKICK]],
    [:SQUIRTLE, :WARTORTLE, :BLASTOISE, :MACHINEDRAMON] => [[:HYDROCANNON]],
    [:DELIBIRD, :IRONBUNDLE, :LUGIA, :ROTOM, :WASHROTOM] => [[:HYDROPUMP]],
    [:SUICUNE, :WALKINGWAKE] => [[:HYDROSTEAM]],
    [:MELOETTA_A, :MELOETTA_P, :VOCALLEEK, :VOCALDRILL, :VOCALCELL] => [[:HYPNOSIS, :MESMERIZER]],
    [:REGICE, :ARTICUNO, :GALARARTICUNO] => [[:ICEBEAM]],
    [:DUSKULL, :DUSCLOPS, :DUSKNOIR, :HITMONCHAN, :ELEKID, :ELECTABUZZ, :ELECTIVIRE] => [[:ICEPUNCH]],
    [:REGISTEEL, :MAWILE] => [[:IRONHEAD]],
    [:BAGON, :SHELGON, :SALAMENCE, :ROARINGMOON] => [[:JAWLOCK]],
    [:PAWNIARD, :BISHARP, :KINGAMBIT] => [[:KOWTOWCLEAVE]],
    [:TREEKO, :GROVYLE, :SCEPTILE] => [[:LEAFBLADE]],
    [:LATIOS] => [[:LUSTERPURGE]],
    [:MAGNEMITE, :MAGNETON, :MAGNEZONE, :SANDYSHOCKS, :NOSEPASS, :PROBOPASS] => [[:MAGNETBOMB]],
    [:HERACROSS] => [[:MEGAHORN]],
    [:BELDUM, :METANG, :METAGROSS] => [[:METEORMASH]],
    [:LATIAS] => [[:MISTBALL]],
    [:MUDKIP, :MARSHTOMP ,:SWAMPERT] => [[:MUDDYWATER]],
    [:MISDREAVUS, :MISMAGIUS, :FLUTTERMANE, :FENNEKIN, :BRAIXEN, :DELPHOX] => [[:MYSTICALFIRE]],
    [:REMORAID, :OCTILLERY] => [[:OCTAZOOKA]],
    [:BUDEW, :ROSERADE, :BULBASAUR, :IVYSAUR, :VENUSAUR, :PALMON, :TOGEMON, :LILLYMON, :ROSEMON, :ROSEMONBM] => [[:PETALDANCE]],
    [:MAWILE] => [[:PLAYROUGH]],
    [:GROUDON] => [[:PRECIPICEBLADES]],
    [:MEW] => [[:PSYCHIC], [:GENESISSUPERNOVA]],
    [:RALTS, :KIRLIA, :GARDEVOIR, :GALLADE, :IRONVALIANT] => [[:PSYSHOCK]],
    [:PHANPY, :DONPHAN, :GREATTUSK, :IRONTREADS] => [[:RAPIDSPIN]],
    [:RHYHORN, :RHYDON, :RHYPERIOR] => [[:ROCKWRECKER]],
    [:LARVITAR, :PUPITAR, :TYRANITAR, :IRONTHORNS] => [[:ROCKSLIDE]],
    [:HOOH, :ENTEI, :GOUGINGFIRE] => [[:SACREDFIRE]],
    [:SLAKOTH, :VIGOROTH, :SLAKING] => [[:SLACKOFF]],
    [:YAMASK, :COFAGRIGUS, :KANTORUNERIGUS, :GALARYAMASK, :GALARCOFAGRIGUS, :RUNERIGUS, :ABSOL] => [[:SHADOWCLAW]],
    [:CHESPIN, :QUILLADIN, :CHESNAUGHT, :CACNEA, :CACTURNE] => [[:SPIKYSHIELD]],
    [:MAGIKARP, :GYARADOS] => [[:SPLASH]],
    [:STUNFISK, :GALARSTUNFISK] => [[:SNAPTRAP]],
    [:LARVITAR, :PUPITAR, :TYRANITAR, :IRONTHORNS, :REGIROCK] => [[:STONEEDGE]],
    [:GENESECT] => [[:TECHNOBLAST]],
    [:KABUTO, :KABUTOPS, :REAPINGSHELL] => [[:TECHNOBLAST, :HYDROBURST]],
    [:UNOWN] => [[:TERABLAST, :TERASTARSTORM]],
    [:RAIKOU, :RAGINGBOLT] => [[:THUNDERCLAP]],
    [:ZAPDOS, :GALARZAPDOS] => [[:THUNDEROUSKICK]],
    [:DODUO, :DODRIO, :DIGLET, :DUGTRIO, :ALOLADIGLETT, :ALOLADUGTRIO, :DEINO, :ZWEILOUS, :HYDREIGON, :PORYGON, :PORYGON2, :PORYGONZ, :ZAPMOLTICUNO, :GALARZAPMOLTICUNO, :ENRAICUNE, :MAIMINGSOUL, :ZEKYUSHIRAM, :REGITRIO, :WITHER] => [[:TRIATTACK]],
    [:WEEDLE, :KAKUNA, :BEEDRILL, :VESPIQUEN] => [[:TWINEEDLE]],
    [:FROAKIE, :FROGADIER,:GRENINJA] => [[:WATERSHURIKEN]],
  }
  allmoves = pkmn.isFusionOf([:GENESECT, :SMEARGLE])
  upgradelist.each do |pokemon, movearray|
    pokemon.each do |mon|
      next unless allmoves || pkmn.isFusionOf(mon) || (TRIPLEFUSIONS[mon] && TRIPLEFUSIONS[mon].flatten.include?(mon))
      movearray.each do |moves|
        pkmn.moves.each_with_index do |move, i|
          next unless moves[0] == move.id
          if moves.length == 1
            pkmn.moves[i] = Pokemon::Move.new((move.id.to_s + "PLUS").to_sym)
          else
            pkmn.moves[i] = Pokemon::Move.new(moves[1])
          end
          scene.pbDisplay(_INTL("{1} learned {2}!", pkmn.name, pkmn.moves[i].name)) { pbSEPlay("Pkmn move learnt") }
        end
      end
    end
  end
  next false
})

ItemHandlers::UseOnPokemon.add(:ILLEGALGUNPARTS, proc { |item, pkmn, scene|
  hasshootminus = pkmn.hasMove?(:SHOOTMINUS)
  hasshoot = false
  pkmn.moves.each_with_index do |move, i|
    next if move.id != :SHOOT
    hasshoot = true
    next if hasshootminus
    pkmn.moves[i] = Pokemon::Move.new(:SHOOTMINUS)
    scene.pbDisplay(_INTL("{1} learned {2}!", pkmn.name, pkmn.moves[i].name)) { pbSEPlay("Pkmn move learnt") }
  end
  next false if hasshoot
  pbLearnMove(pkmn, :SHOOT)
  next false
})

ItemHandlers::UseOnPokemon.add(:BLANKPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :NORMAL
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:DRACOPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :DRAGON
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:DREAD, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :DARK
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:EARTHPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :GROUND
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:FISTPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :FIGHTING
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:FLAMEPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :FIRE
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:ICICLEPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :ICE
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:INSECTPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :BUG
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:IRONPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :STEEL
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:MEADOWPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :GRASS
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:MINDPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :PSYCHIC
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:PIXIEPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :FAIRY
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:SKYPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :FLYING
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:SPLASHPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :WATER
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:SPOOKYPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :GHOST
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:STONEPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :ROCK
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:TOXICPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :ZAPPLATE
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:ZAPPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :ELECTRIC
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:DREADPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :DARK
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:AMMOPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :GUN
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:REVERBPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :SOUND
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

ItemHandlers::UseOnPokemon.add(:MYSTERYPLATE, proc { |item, pkmn, scene|
  pkmn.hiddenPowerType = :QMARKS
  scene.pbDisplay("#{pkmn.name}'s Hidden Power type changed!")
  next false
})

#
# #TRACKER (for roaming legendaries)
# ItemHandlers::UseInField.add(:REVEALGLASS, proc { |item|
#   if Settings::ROAMING_SPECIES.length == 0
#     Kernel.pbMessage("No roaming Pokémon defined.")
#   else
#     text = "\\l[8]"
#     min = $game_switches[350] ? 0 : 1
#     for i in min...Settings::ROAMING_SPECIES.length
#       poke = Settings::ROAMING_SPECIES[i]
#       next if poke == PBSPecies::FEEBAS
#       if $game_switches[poke[2]]
#         status = $PokemonGlobal.roamPokemon[i]
#         if status == true
#           if $PokemonGlobal.roamPokemonCaught[i]
#             text += "{1} has been caught.",
#                           PBSpecies.getName(getID(PBSpecies, poke[0]))
#           else
#             text += "{1} has been defeated.",
#                           PBSpecies.getName(getID(PBSpecies, poke[0]))
#           end
#         else
#           curmap = $PokemonGlobal.roamPosition[i]
#           if curmap
#             mapinfos = $RPGVX ? load_data("Data/MapInfos.rvdata") : load_data("Data/MapInfos.rxdata")
#
#             if curmap == $game_map.map_id
#               text += "Beep beep! {1} appears to be nearby!",
#                             PBSpecies.getName(getID(PBSpecies, poke[0]))
#             else
#               text += "{1} is roaming around {3}",
#                             PBSpecies.getName(getID(PBSpecies, poke[0])), curmap,
#                             mapinfos[curmap].name, (curmap == $game_map.map_id) ? "(this route!)") : ""
#             end
#           else
#             text += "{1} is roaming in an unknown area.",
#                           PBSpecies.getName(getID(PBSpecies, poke[0])), poke[1]
#           end
#         end
#       else
#         #text+="{1} does not appear to be roaming.",
#         #   PBSpecies.getName(getID(PBSpecies,poke[0])),poke[1],poke[2]
#       end
#       text += "\n" if i < Settings::ROAMING_SPECIES.length - 1
#     end
#     Kernel.pbMessage(text)
#   end
# })

####EXP. ALL
# Methodes relative a l'exp sont pas encore la et pas compatibles
# avec cette version de essentials donc
# ca fait fuck all pour l'instant.
ItemHandlers::UseFromBag.add(:EXPALL, proc { |item|
  $PokemonBag.pbChangeItem(:EXPALL, :EXPALLOFF)
  Kernel.pbMessage(_INTL("The Exp All was turned off."))
  $game_switches[920] = false
  next 1 # Continue
})

ItemHandlers::UseFromBag.add(:EXPALLOFF, proc { |item|
  $PokemonBag.pbChangeItem(:EXPALLOFF, :EXPALL)
  Kernel.pbMessage(_INTL("The Exp All was turned on."))
  $game_switches[920] = true
  next 1 # Continue
})

ItemHandlers::BattleUseOnPokemon.add(:BANANA, proc { |item, pokemon, battler, choices, scene|
  if pbRaiseEffortValues(pokemon, :ATTACK, 4) >0
    scene.pbDisplay(_INTL("{1}'s ATTACK increased.", pokemon.name))
    pokemon.changeHappiness("vitamin")
    next true
  end
  scene.pbDisplay(_INTL("It won't have any effect."))
  next false
})

ItemHandlers::UseOnPokemon.add(:BANANA, proc { |item, pokemon, scene|
  if pbRaiseEffortValues(pokemon, :ATTACK, 4) >0
    scene.pbDisplay(_INTL("{1}'s ATTACK increased.", pokemon.name))
    pokemon.changeHappiness("vitamin")
    next true
  end
  scene.pbDisplay(_INTL("It won't have any effect."))
  next false
})

ItemHandlers::BattleUseOnPokemon.add(:GOLDENBANANA, proc { |item, pkmn, battler, choices, scene|
  if pbRaiseEffortValues(pkmn, :ATTACK, 252) == 0
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
  scene.pbDisplay(_INTL("{1}'s ATTACK increased.", pkmn.name))
  pkmn.changeHappiness("vitamin")
  next false
})
ItemHandlers::UseOnPokemon.add(:GOLDENBANANA, proc { |item, pkmn, scene|
  if pbRaiseEffortValues(pkmn, :ATTACK, 252) == 0
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
  scene.pbDisplay(_INTL("{1}'s ATTACK increased.", pkmn.name))
  pkmn.changeHappiness("vitamin")
  next false
})

ItemHandlers::UseOnPokemon.add(:TRANSGENDERSTONE, proc { |item, pokemon, scene|
  if [:NIDORANmA, :NIDORANfE, :NIDORINO, :NIDORINA, :NIDORINOF, :NIDORINAM].include?(pokemon.species)
    pbForceEvo(pokemon)
    if pokemon.gender == 0
      scene.pbDisplay(_INTL("The Pokémon became male!"))
      next true
    elsif pokemon.gender == 1
      scene.pbDisplay(_INTL("The Pokémon became female!"))
      next true
    end
  end
  pbForceEvo(pokemon, :SYLVEON) if pokemon.species == :EEVEE
  if pokemon.gender == 0
    pokemon.makeFemale
    scene.pbRefresh
    scene.pbDisplay(_INTL("The Pokémon became female!"))
    next true
  elsif pokemon.gender == 1
    pokemon.makeMale
    scene.pbRefresh
    scene.pbDisplay(_INTL("The Pokémon became male!"))
    next true
  else
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
})

# ItemHandlers::UseOnPokemon.add(:ABILITYCAPSULE, proc { |item, poke, scene|
#   abilityList = poke.getAbilityList
#   abil1 = 0; abil2 = 0
#   for i in abilityList
#     abil1 = i[0] if i[1] == 0
#     abil2 = i[1] if i[1] == 1
#   end
#   if poke.abilityIndex() >= 2 || abil1 == abil2
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   end
#   if Kernel.pbConfirmMessage("Do you want to change {1}'s ability?",
#                                    poke.name)
#
#     if poke.abilityIndex() == 0
#       poke.setAbility(1)
#     else
#       poke.setAbility(0)
#     end
#     scene.pbDisplay("{1}'s ability was changed!", poke.name)
#     next true
#   end
#   next false
#
# })

# NOT FULLY IMPLEMENTED
ItemHandlers::UseOnPokemon.add(:SECRETCAPSULE, proc { |item, poke, scene|
  abilityList = poke.getAbilityList
  numAbilities = abilityList[0].length

  if numAbilities <= 2
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  elsif abilityList[0].length <= 3
    if changeHiddenAbility1(abilityList, scene, poke)
      next true
    end
    next false
  else
    if changeHiddenAbility2(abilityList, scene, poke)
      next true
    end
    next false
  end
})

def changeHiddenAbility1(abilityList, scene, poke)
  abID1 = abilityList[0][2]
  msg = _INTL("Change {1}'s ability to {2}?", poke.name, PBAbilities.getName(abID1))
  if Kernel.pbConfirmMessage(_INTL(msg))
    poke.setAbility(2)
    abilName1 = PBAbilities.getName(abID1)
    scene.pbDisplay(_INTL("{1}'s ability was changed to {2}!", poke.name, PBAbilities.getName(abID1)))
    return true
  else
    return false
  end
end

def changeHiddenAbility2(abilityList, scene, poke)
  return false if !Kernel.pbConfirmMessage(_INTL("Change {1}'s ability?", poke.name))

  abID1 = abilityList[0][2]
  abID2 = abilityList[0][3]

  abilName2 = PBAbilities.getName(abID1)
  abilName3 = PBAbilities.getName(abID2)

  if (Kernel.pbMessage(_INTL("Choose an ability."), [_INTL("{1}", abilName2), _INTL("{1}", abilName3)], 2)) == 0
    poke.setAbility(2)
    scene.pbDisplay(_INTL("{1}'s ability was changed to {2}!", poke.name, abilName2))
  else
    return false
  end
  poke.setAbility(3)
  scene.pbDisplay(_INTL("{1}'s ability was changed to {2}!", poke.name, abilName3))
  return true
end

ItemHandlers::UseOnPokemon.add(:ROCKETMEAL, proc { |item, pokemon, scene|
  next pbHPItem(pokemon, 100, scene)
})

ItemHandlers::BattleUseOnPokemon.add(:ROCKETMEAL, proc { |item, pokemon, battler, choices, scene|
  pbBattleHPItem(pokemon, battler, 100, scene)
})

ItemHandlers::UseOnPokemon.add(:FANCYMEAL, proc { |item, pokemon, scene|

  next pbHPItem(pokemon, 100, scene)
})

ItemHandlers::BattleUseOnPokemon.add(:FANCYMEAL, proc { |item, pokemon, battler, choices, scene|
  pbBattleHPItem(pokemon, battler, 100, scene)
})

ItemHandlers::UseOnPokemon.add(:COFFEE, proc { |item, pokemon, scene|
  next pbHPItem(pokemon, 50, scene)
})

ItemHandlers::BattleUseOnPokemon.add(:COFFEE, proc { |item, pokemon, battler, choices, scene|
  battler.pbRaiseStatStage(:SPEED, (Settings::X_STAT_ITEMS_RAISE_BY_TWO_STAGES) ? 2 : 1, battler) if battler
  pbBattleHPItem(pokemon, battler, 50, scene)
})

ItemHandlers::UseOnPokemon.add(:RAGECANDYBAR, proc { |item, pokemon, scene|
  if pokemon.level <= 1
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  else
    pbChangeLevel(pokemon, pokemon.level - 1, scene)
    scene.pbHardRefresh
    next true
  end
})

ItemHandlers::UseOnPokemon.add(:INCUBATOR, proc { |item, pokemon, scene|
  if pokemon.egg?
    if pokemon.steps_to_hatch <= 1
      scene.pbDisplay(_INTL("The egg is already ready to hatch!"))
      next false
    else
      scene.pbDisplay(_INTL("Incubating..."))
      scene.pbDisplay("...")
      scene.pbDisplay("...")
      scene.pbDisplay(_INTL("Your egg is ready to hatch!"))
      pokemon.steps_to_hatch = 1
      next true
    end
  else
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
})

ItemHandlers::UseOnPokemon.add(:INCUBATOR_NORMAL, proc { |item, pokemon, scene|
  if pokemon.egg?
    steps = pokemon.steps_to_hatch
    steps = (steps / 1.5).ceil
    # steps -= 2000 / (pokemon.nbIncubatorsUsed + 1).ceil
    if steps <= 1
      pokemon.steps_to_hatch = 1
    else
      pokemon.steps_to_hatch = steps
    end
    scene.pbDisplay(_INTL("Incubating..."))
    scene.pbDisplay("...")
    scene.pbDisplay("...")
    scene.pbDisplay(_INTL("The egg is closer to hatching!"))

    # if pokemon.steps_to_hatch <= 1
    #   scene.pbDisplay("Incubating...")
    #   scene.pbDisplay("...")
    #   scene.pbDisplay("...")
    #   scene.pbDisplay("The egg is ready to hatch!")
    #   next false
    # else
    #   scene.pbDisplay("Incubating...")
    #   scene.pbDisplay("...")
    #   scene.pbDisplay("...")
    #   if pokemon.nbIncubatorsUsed >= 10
    #     scene.pbDisplay("The egg is a bit closer to hatching")
    #   else
    #     scene.pbDisplay("The egg is closer to hatching")
    #   end
    #   pokemon.incrIncubator()
    #   next true
    # end
  else
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
})

ItemHandlers::UseOnPokemon.add(:MISTSTONE, proc { |item, pokemon, scene|
  next false if pokemon.egg?
  if pbForceEvo(pokemon)
    next true
  else
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
})

def pbForceEvo(pokemon, target=nil)
  evolutions = getEvolvedSpecies(pokemon)
  forcedevolutions = []
  if evolutions.empty?
    return false if pokemon.miststone
    preevo = GameData::Species.get(pokemon.species).get_previous_species
    evolutions = GameData::Species.get(preevo).get_evolutions(true)
    evolutions.each do |evolution|
      forcedevolutions.push(evolution) if evolution[2] == :MISTSTONE
    end
    return false if forcedevolutions.empty?
  else
    evolutions.each do |evolution|
      forcedevolutions.push(evolution) if evolution[2] == :MISTSTONE
    end
  end
  evolutions = forcedevolutions if !forcedevolutions.empty? && (pokemon.id_number < NB_POKEMON || pokemon.id_number > 1000000)
  # if multiple evolutions, pick a random one
  #(format of returned value is [[speciesNum, level]])
  newspecies = evolutions[rand(evolutions.length)][0]
  newspecies = target if target
  return false if newspecies == nil
  return false if [:OMNIMON, :ROSEMONBM].include?(newspecies)
  return false if newspecies == :DUDUDUNSPARCE && $PokemonGlobal.towervalues.nil?
  evo = PokemonEvolutionScene.new
  evo.pbStartScreen(pokemon, newspecies)
  evo.pbEvolution
  evo.pbEndScreen
  if !forcedevolutions.empty?
    pokemon.ability = :FORCEDEVOLUTION
    pokemon.calc_stats
    pokemon.miststone = true
  end
  return true
end

# format of returned value is [[speciesNum, evolutionMethod],[speciesNum, evolutionMethod],etc.]
def getEvolvedSpecies(pokemon)
  return GameData::Species.get(pokemon.species).get_evolutions(true)
end

#########################
##  DNA SPLICERS  #######
#########################

ItemHandlers::UseOnPokemon.add(:INFINITESPLICERS, proc { |item, pokemon, scene|
  next true if pbDNASplicing(pokemon, scene, item)
  next false
})

ItemHandlers::UseOnPokemon.add(:INFINITESPLICERS2, proc { |item, pokemon, scene|
  next true if pbDNASplicing(pokemon, scene, item)
  next false
})

ItemHandlers::UseOnPokemon.add(:DNASPLICERS, proc { |item, pokemon, scene|
  next true if pbDNASplicing(pokemon, scene, item)
  next false
})

ItemHandlers::UseOnPokemon.copy(:INFINITESPLICERS2, :PREMIERSPLICERS)

def getPokemonPositionInParty(pokemon)
  for i in 0..$Trainer.party.length
    if $Trainer.party[i] == pokemon
      return i
    end
  end
  return -1
end

# don't remember why there's two Supersplicers arguments.... probably a mistake
def pbDNASplicing(pokemon, scene, item = :DNASPLICERS, partyPosition =nil)
  is_supersplicer = isSuperSplicersMechanics(item)

  playingBGM = $game_system.getPlayingBGM
  dexNumber = pokemon.species_data.id_number
  if [:WARGREYMON, :METALGARURUMON].include?(pokemon.species_data.id)
    chosen = scene.pbChoosePokemon(_INTL("Fuse with which Pokémon?"))
    if chosen >= 0
      poke2 = $Trainer.party[chosen]

      if pokemon.hp == 0 || poke2.hp == 0
        scene.pbDisplay(_INTL("A fainted Pokémon cannot be fused!"))
        return false
      end
      if [:WARGREYMON, :METALGARURUMON].include?(poke2.species_data.id) && poke2.species_data.id != pokemon.species_data.id
        if (Kernel.pbConfirmMessage(_INTL("Fuse {1} and {2}?", pokemon.name, poke2.name)))
          fus = PokemonFusionScene.new
          fus.pbStartScreen(pokemon, poke2, :OMNIMON, item)
          returnItemsToBag(pokemon, poke2)
          fus.pbFusionScreen(false, is_supersplicer)
          $game_variables[VAR_FUSE_COUNTER] += 1 #fuse counter
          fus.pbEndScreen
          pbRemovePokemonAt(chosen)
          scene.pbHardRefresh
          pbBGMPlay(playingBGM)
          return true
        end
      else
        scene.pbDisplay(_INTL("{1} can't be fused with {2}.", poke2.name, pokemon.name))
        return false
      end
    end
  elsif (pokemon.species_data.id_number <= NB_POKEMON)
    if pokemon.fused != nil
      if $Trainer.party.length >= 6
        scene.pbDisplay(_INTL("Your party is full! You can't unfuse {1}.", pokemon.name))
        return false
      else
        $Trainer.party[$Trainer.party.length] = pokemon.fused
        pokemon.fused = nil
        pokemon.form = 0
        scene.pbHardRefresh
        scene.pbDisplay(_INTL("{1} changed Forme!", pokemon.name))
        return true
      end
    else
      chosen = scene.pbChoosePokemon(_INTL("Fuse with which Pokémon?"))
      if chosen >= 0
        poke2 = $Trainer.party[chosen]
        if (poke2.species_data.id_number <= NB_POKEMON) && poke2 != pokemon
          # check if fainted

          if pokemon.egg? || poke2.egg?
            scene.pbDisplay(_INTL("It's impossible to fuse an egg!"))
            return false
          end
          if pokemon.hp == 0 || poke2.hp == 0
            scene.pbDisplay(_INTL("A fainted Pokémon cannot be fused!"))
            return false
          end

          selectedHead, selected_sprite = selectFusion(pokemon, poke2, is_supersplicer)
          if selectedHead == -1 # cancelled
            return false
          end
          if selectedHead == nil # can't fuse (egg, etc.)
            scene.pbDisplay(_INTL("It won't have any effect."))
            return false
          end
          selectedBase = selectedHead == pokemon ? poke2 : pokemon

          firstOptionSelected = selectedHead == pokemon
          if !firstOptionSelected
            chosen = getPokemonPositionInParty(pokemon)
            if chosen == -1
              scene.pbDisplay(_INTL("There was an error..."))
              return false
            end
          end

          if (Kernel.pbConfirmMessage(_INTL("Fuse {1} and {2}?", selectedHead.name, selectedBase.name)))
            pbFuse(selectedHead, selectedBase, item, selected_sprite)
            pbRemovePokemonAt(chosen)
            scene.pbHardRefresh
            pbBGMPlay(playingBGM)
            return true
          end

        elsif pokemon == poke2
          scene.pbDisplay(_INTL("{1} can't be fused with itself!", pokemon.name))
          return false
        else
          scene.pbDisplay(_INTL("{1} can't be fused with {2}.", poke2.name, pokemon.name))
          return false
        end
      else
        return false
      end
    end
  else
    partyPosition = getPokemonPositionInParty(pokemon) unless partyPosition
    return true if pbUnfuse(pokemon, scene, partyPosition, nil)
  end
end

def selectFusion(pokemon, poke2, supersplicers = false)
  return nil if !pokemon.is_a?(Pokemon) || !poke2.is_a?(Pokemon)
  return nil if pokemon.egg? || poke2.egg?

  selectorWindow = FusionPreviewScreen.new(poke2, pokemon, supersplicers) # PictureWindow.new(picturePath)
  selectedHead = selectorWindow.getSelection
  fusion_pif_sprite = selectorWindow.get_selected_sprite if selectedHead.is_a?(Pokemon)
  selectorWindow.dispose
  return selectedHead, fusion_pif_sprite
end

# firstOptionSelected= selectedHead == pokemon
# selectedBody = selectedHead == pokemon ? poke2 : pokemon
# newid = (selectedBody.species_data.id_number) * NB_POKEMON + selectedHead.species_data.id_number

# def pbFuse(pokemon, poke2, supersplicers = false)
#   newid = (pokemon.species_data.id_number) * NB_POKEMON + poke2.species_data.id_number
#   previewwindow = FusionPreviewScreen.new(pokemon, poke2)#PictureWindow.new(picturePath)
#
#   if (Kernel.pbConfirmMessage("Fuse the two Pokémon?", newid))
#     previewwindow.dispose
#     fus = PokemonFusionScene.new
#     if (fus.pbStartScreen(pokemon, poke2, newid))
#       returnItemsToBag(pokemon, poke2)
#       fus.pbFusionScreen(false, supersplicers)
#       $game_variables[126] += 1 #fuse counter
#       fus.pbEndScreen
#       return true
#     end
#   else
#     previewwindow.dispose
#     return false
#   end
# end

def pbFuse(pokemon_body, pokemon_head, splicer_item, fusion_pif_sprite=nil)
  original_head = pokemon_head.clone
  original_body = pokemon_body.clone

  use_supersplicers_mechanics = isSuperSplicersMechanics(splicer_item)

  newid = (pokemon_body.species_data.id_number) * NB_POKEMON + pokemon_head.species_data.id_number
  fus = PokemonFusionScene.new

  if (fus.pbStartScreen(pokemon_body, pokemon_head, newid, splicer_item, fusion_pif_sprite))
    returnItemsToBag(pokemon_body, pokemon_head)
    fus.pbFusionScreen(false, use_supersplicers_mechanics)
    $game_variables[VAR_FUSE_COUNTER] += 1 # fuse counter
    fus.pbEndScreen
    $PokemonTemp.fuse_count_today = 0 unless $PokemonTemp.fuse_count_today
    $PokemonTemp.fuse_count_today += 1
    checkFuseChallenges(original_head,original_body)
    return true
  end
end







# Todo: refactor this, this is a mess
def unfusePokemonLegacy(pokemon, scene, supersplicers, pcPosition = nil)
  if pokemon.species_data.id_number > (NB_POKEMON * NB_POKEMON) + NB_POKEMON && pokemon.species_data.id != :OMNIMON # triple fusion
    scene.pbDisplay(_INTL("{1} cannot be unfused.", pokemon.name))
    return false
  end
  if pokemon.owner.name == "RENTAL"
    scene.pbDisplay(_INTL("You cannot unfuse a rental pokémon!"))
    return
  end

  pokemon.spriteform_body = nil
  pokemon.spriteform_head = nil
  if pokemon.species_data.id != :OMNIMON 
    bodyPoke = getBasePokemonID(pokemon.species_data.id_number, true)
    headPoke = getBasePokemonID(pokemon.species_data.id_number, false)
  else
    bodyPoke = :WARGREYMON
    headPoke = :METALGARURUMON
  end

  if (pokemon.foreign?($Trainer)) # && !canunfuse
    scene.pbDisplay(_INTL("You can't unfuse a Pokémon obtained in a trade!"))
    return false
  else
    if Kernel.pbConfirmMessageSerious(_INTL("Should {1} be unfused?", pokemon.name))
      keepInParty = 0
      if $Trainer.party.length >= 6 && !pcPosition

        scene.pbDisplay(_INTL("Your party is full! Keep which Pokémon in party?"))
        choice = Kernel.pbMessage("Select a Pokémon to keep in your party.", ["#{PBSpecies.getName(bodyPoke)}", "#{PBSpecies.getName(headPoke)}", _INTL("Cancel")], 2)
        if choice == 2
          return false
        else
          keepInParty = choice
        end
      end

      pbSEPlay("Minimize")
      pbMessage(_INTL("Unfusing...\\....\\....\\....\\wtnp[5]"))
      pbSEPlay("Voltorb Flip Point")

      body_level = pokemon.level
      head_level = pokemon.level
      poke1 = Pokemon.new(bodyPoke, body_level)
      poke2 = Pokemon.new(headPoke, head_level)

      pokemon.exp_gained_since_fused = 0
      pokemon.exp_when_fused_head = nil
      pokemon.exp_when_fused_body = nil

      pokemon.pif_sprite = nil
      poke1.pif_sprite=nil
      poke2.pif_sprite = nil


      if pokemon.shiny?
        pokemon.shiny = false
        if pokemon.bodyShiny? && pokemon.headShiny?
          pokemon.shiny = true
          poke2.shiny = true
          pokemon.natural_shiny = true if pokemon.natural_shiny && !pokemon.debug_shiny
          poke2.natural_shiny = true if pokemon.natural_shiny && !pokemon.debug_shiny
        elsif pokemon.bodyShiny?
          pokemon.shiny = true
          poke2.shiny = false
          pokemon.natural_shiny = true if pokemon.natural_shiny && !pokemon.debug_shiny
        elsif pokemon.headShiny?
          poke2.shiny = true
          pokemon.shiny = false
          poke2.natural_shiny = true if pokemon.natural_shiny && !pokemon.debug_shiny
        else
          # shiny was obtained already fused
          if rand(2) == 0
            pokemon.shiny = true
            pokemon.natural_shiny = true if pokemon.natural_shiny && !pokemon.debug_shiny
          else
            poke2.shiny = true
            poke2.natural_shiny = true if pokemon.natural_shiny && !pokemon.debug_shiny
          end
        end
      end

      fused_pokemon_learned_moved = pokemon.learned_moves
      fused_pokemon_learned_moved = [] if !fused_pokemon_learned_moved
      pokemon.moves.each do |move|
        fused_pokemon_learned_moved << move.id unless fused_pokemon_learned_moved.include?(move.id)
      end
      fused_pokemon_learned_moved.each do |move|
        pokemon.add_learned_move(move)
        poke2.add_learned_move(move)
      end

      pokemon.ability_index = pokemon.body_original_ability_index if pokemon.body_original_ability_index
      poke2.ability_index = pokemon.head_original_ability_index if pokemon.head_original_ability_index

      pokemon.debug_shiny = true if pokemon.debug_shiny && pokemon.body_shiny
      poke2.debug_shiny = true if pokemon.debug_shiny && poke2.head_shiny

      pokemon.body_shiny = false
      pokemon.head_shiny = false

      if !pokemon.shiny?
        pokemon.debug_shiny = false
      end
      if !poke2.shiny?
        poke2.debug_shiny = false
      end

      if $Trainer.party.length >= 6
        if (keepInParty == 0)
          $PokemonStorage.pbStoreCaught(poke2)
          scene.pbDisplay(_INTL("{1} was sent to the PC.", poke2.name))
        else
          poke2 = Pokemon.new(bodyPoke, body_level)
          poke1 = Pokemon.new(headPoke, head_level)

          # Fusing from PC
          if pcPosition != nil
            box = pcPosition[0]
            index = pcPosition[1]
            # todo: store at next available position from current position
            $PokemonStorage.pbStoreCaught(poke2)
          else
            # Fusing from party
            $PokemonStorage.pbStoreCaught(poke2)
            scene.pbDisplay(_INTL("{1} was sent to the PC.", poke2.name))
          end
        end
      else
        if pcPosition != nil
          box = pcPosition[0]
          index = pcPosition[1]
          # todo: store at next available position from current position
          $PokemonStorage.pbStoreCaught(poke2)
        else
          Kernel.pbAddPokemonSilent(poke2, poke2.level)
        end
      end

      # On ajoute les poke au pokedex
      $Trainer.pokedex.set_seen(poke1.species)
      $Trainer.pokedex.set_owned(poke1.species)
      $Trainer.pokedex.set_seen(poke2.species)
      $Trainer.pokedex.set_owned(poke2.species)

      pokemon.species = poke1.species
      pokemon.level = poke1.level
      pokemon.name = poke1.name
      pokemon.moves = poke1.moves
      pokemon.obtain_method = 0
      poke1.obtain_method = 0

      poke1.setDefaultForms(true)
      poke1.calc_stats
      poke2.setDefaultForms(true)
      poke2.calc_stats

      # scene.pbDisplay(p1.to_s + " " + p2.to_s)
      scene.pbHardRefresh
      pbMessage(_INTL("Your Pokémon were successfully unfused!"))
      return true
    end
  end
end

ItemHandlers::UseOnPokemon.add(:SUPERSPLICERS, proc { |item, pokemon, scene|
  next true if pbDNASplicing(pokemon, scene, item)
})

def returnItemsToBag(pokemon, poke2)

  it1 = pokemon.item
  it2 = poke2.item

  $PokemonBag.pbStoreItem(it1, 1) if it1 != nil
  $PokemonBag.pbStoreItem(it2, 1) if it2 != nil

  pokemon.item = nil
  poke2.item = nil
end

# A AJOUTER: l'attribut dmgup ne modifie presentement pas
#           le damage d'une attaque
#
ItemHandlers::UseOnPokemon.add(:DAMAGEUP, proc { |item, pokemon, scene|
  move = scene.pbChooseMove(pokemon, _INTL("Boost Damage of which move?"))
  if move >= 0
    # if pokemon.moves[move].damage==0 ||  pokemon.moves[move].accuracy<=5 || pokemon.moves[move].dmgup >=3
    #  scene.pbDisplay("It won't have any effect.")
    #  next false
    # else
    # pokemon.moves[move].dmgup+=1
    # pokemon.moves[move].damage +=5
    # pokemon.moves[move].accuracy -=5

    # movename=PBMoves.getName(pokemon.moves[move].id)
    # scene.pbDisplay("{1}'s damage increased.",movename)
    # next true
    scene.pbDisplay(_INTL("This item has not been implemented into the game yet. It had no effect."))
    next false
    # end
  end
})

##New "stones"
# ItemHandlers::UseOnPokemon.add(:UPGRADE, proc { |item, pokemon, scene|
#   if (pokemon.isShadow? rescue false)
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   end
#   newspecies = pbCheckEvolution(pokemon, item)
#   if newspecies <= 0
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   else
#     pbFadeOutInWithMusic(99999) {
#       evo = PokemonEvolutionScene.new
#       evo.pbStartScreen(pokemon, newspecies)
#       evo.pbEvolution(false)
#       evo.pbEndScreen
#       scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
#       scene.pbRefresh
#     }
#     next true
#   end
# })
#
# ItemHandlers::UseOnPokemon.add(:DUBIOUSDISC, proc { |item, pokemon, scene|
#   if (pokemon.isShadow? rescue false)
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   end
#   newspecies = pbCheckEvolution(pokemon, item)
#   if newspecies <= 0
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   else
#     pbFadeOutInWithMusic(99999) {
#       evo = PokemonEvolutionScene.new
#       evo.pbStartScreen(pokemon, newspecies)
#       evo.pbEvolution(false)
#       evo.pbEndScreen
#       scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
#       scene.pbRefresh
#     }
#     next true
#   end
# })
#
# ItemHandlers::UseOnPokemon.add(:ICESTONE, proc { |item, pokemon, scene|
#   if (pokemon.isShadow? rescue false)
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   end
#   newspecies = pbCheckEvolution(pokemon, item)
#   if newspecies <= 0
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   else
#     pbFadeOutInWithMusic(99999) {
#       evo = PokemonEvolutionScene.new
#       evo.pbStartScreen(pokemon, newspecies)
#       evo.pbEvolution(false)
#       evo.pbEndScreen
#       scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
#       scene.pbRefresh
#     }
#     next true
#   end
# })
#
# ItemHandlers::UseOnPokemon.add(:MAGNETSTONE, proc { |item, pokemon, scene|
#   if (pokemon.isShadow? rescue false)
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   end
#   newspecies = pbCheckEvolution(pokemon, item)
#   if newspecies <= 0
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   else
#     pbFadeOutInWithMusic(99999) {
#       evo = PokemonEvolutionScene.new
#       evo.pbStartScreen(pokemon, newspecies)
#       evo.pbEvolution(false)
#       evo.pbEndScreen
#       scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
#       scene.pbRefresh
#     }
#     next true
#   end
# })

# ItemHandlers::UseOnPokemon.add(:SHINYSTONE, proc { |item, pokemon, scene|
#   if (pokemon.isShadow? rescue false)
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   end
#   newspecies = pbCheckEvolution(pokemon, item)
#   if newspecies <= 0
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   else
#     pbFadeOutInWithMusic(99999) {
#       evo = PokemonEvolutionScene.new
#       evo.pbStartScreen(pokemon, newspecies)
#       evo.pbEvolution(false)
#       evo.pbEndScreen
#       scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
#       scene.pbRefresh
#     }
#     next true
#   end
# })
#
# ItemHandlers::UseOnPokemon.add(:DAWNSTONE, proc { |item, pokemon, scene|
#   if (pokemon.isShadow? rescue false)
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   end
#   newspecies = pbCheckEvolution(pokemon, item)
#   if newspecies <= 0
#     scene.pbDisplay("It won't have any effect.")
#     next false
#   else
#     pbFadeOutInWithMusic(99999) {
#       evo = PokemonEvolutionScene.new
#       evo.pbStartScreen(pokemon, newspecies)
#       evo.pbEvolution(false)
#       evo.pbEndScreen
#       scene.pbRefreshAnnotations(proc { |p| pbCheckEvolution(p, item) > 0 })
#       scene.pbRefresh
#     }
#     next true
#   end
# })

#
# ItemHandlers::UseOnPokemon.copy(:FIRESTONE,
#    :THUNDERSTONE,:WATERSTONE,:LEAFSTONE,:MOONSTONE,
#    :SUNSTONE,:DUSKSTONE,:DAWNSTONE,:SHINYSTONE,:OVALSTONE,
#    :UPGRADE,:DUBIOUSDISC,:ICESTONE,:MAGNETSTONE)

# Quest log

ItemHandlers::UseFromBag.add(:DEVONSCOPE, proc { |item|
  pbQuestlog()
  next 1
})

ItemHandlers::UseInField.add(:DEVONSCOPE, proc { |item|
  pbQuestlog()
})

ItemHandlers::UseFromBag.add(:NOTEBOOK, proc { |item|
  pbQuestlog()
  next 1
})

ItemHandlers::UseInField.add(:NOTEBOOK, proc { |item|
  pbQuestlog()
})

# TRACKER (for roaming legendaries)
ItemHandlers::UseInField.add(:REVEALGLASS, proc { |item|
  track_pokemon()
  next true
})
ItemHandlers::UseFromBag.add(:REVEALGLASS, proc { |item|
  track_pokemon()
  next true
})

def getAllCurrentlyRoamingPokemon
  currently_roaming = []
  Settings::ROAMING_SPECIES.each_with_index do |data, i|
    next if !GameData::Species.exists?(data[0])
    next if data[2] > 0 && !$game_switches[data[2]] # Isn't roaming
    next if $PokemonGlobal.roamPokemon[i] == true # Roaming Pokémon has been caught
    currently_roaming << i
  end
  return currently_roaming
end

def track_pokemon()
  currently_roaming = getAllCurrentlyRoamingPokemon()
  echoln currently_roaming
  weather_data = []
  mapinfos = $RPGVX ? load_data("Data/MapInfos.rvdata") : load_data("Data/MapInfos.rxdata")
  currently_roaming.each do |roamer_id|
    map_id = $PokemonGlobal.roamPosition[roamer_id]
    map_name = mapinfos[map_id].name
    weather_type = Settings::ROAMING_SPECIES[roamer_id][6]
    case weather_type
    when :Storm
      forecast_msg = _INTL("An unusual \\c[6]thunderstorm\\c[0] has been detected around \\c[6]{1}", map_name)
    when :StrongWinds
      forecast_msg = _INTL("Unusually \\c[9]strong winds\\c[0] have been detected around \\c[9]{1}", map_name)
    when :Sunny
      forecast_msg = _INTL("Unusually \\c[10]harsh sunlight\\c[0] has been detected around \\c[10]{1}", map_name)
    end
    weather_data << forecast_msg if forecast_msg && !weather_data.include?(forecast_msg)
  end
  weather_data << _INTL("No unusual weather patterns have been detected.") if weather_data.empty?
  weather_data.each do |message|
    Kernel.pbMessage(message)
  end

  # nbRoaming = 0
  # if Settings::ROAMING_SPECIES.length == 0
  #   Kernel.pbMessage("No roaming Pokémon defined.")
  # else
  #   text = "\\l[8]"
  #   min = $game_switches[350] ? 0 : 1
  #   for i in min...Settings::ROAMING_SPECIES.length
  #     poke = Settings::ROAMING_SPECIES[i]
  #     next if poke[0] == :FEEBAS
  #     if $game_switches[poke[2]]
  #       status = $PokemonGlobal.roamPokemon[i]
  #       if status == true
  #         if $PokemonGlobal.roamPokemonCaught[i]
  #           text += "{1} has been caught.",
  #                         PBSpecies.getName(getID(PBSpecies, poke[0]))
  #         else
  #           text += "{1} has been defeated.",
  #                         PBSpecies.getName(getID(PBSpecies, poke[0]))
  #         end
  #       else
  #         nbRoaming += 1
  #         curmap = $PokemonGlobal.roamPosition[i]
  #         if curmap
  #           mapinfos = $RPGVX ? load_data("Data/MapInfos.rvdata") : load_data("Data/MapInfos.rxdata")
  #
  #           if curmap == $game_map.map_id
  #             text += "Beep beep! {1} appears to be nearby!",
  #                           PBSpecies.getName(getID(PBSpecies, poke[0]))
  #           else
  #             text += "{1} is roaming around {3}",
  #                           PBSpecies.getName(getID(PBSpecies, poke[0]), curmap,
  #                           mapinfos[curmap].name, (curmap == $game_map.map_id) ? "(this route!)") : ""
  #           end
  #         else
  #           text += "{1} is roaming in an unknown area.",
  #                         PBSpecies.getName(getID(PBSpecies, poke[0])), poke[1]
  #         end
  #       end
  #     else
  #       #text+="{1} does not appear to be roaming.",
  #       #   PBSpecies.getName(getID(PBSpecies,poke[0])),poke[1],poke[2]
  #     end
  #     #text += "\n" if i < Settings::ROAMING_SPECIES.length - 1
  #   end
  #   if nbRoaming == 0
  #     text = "No Pokémon appears to be roaming at this moment."
  #   end
  #   Kernel.pbMessage(text)
  # end
end

####EXP. ALL
# Methodes relative a l'exp sont pas encore la et pas compatibles
# avec cette version de essentials donc
# ca fait fuck all pour l'instant.
ItemHandlers::UseFromBag.add(:EXPALL, proc { |item|
  $PokemonBag.pbChangeItem(:EXPALL, :EXPALLOFF)
  Kernel.pbMessage(_INTL("The Exp All was turned off."))
  $game_switches[920] = false
  next 1 # Continue
})

ItemHandlers::UseFromBag.add(:EXPALLOFF, proc { |item|
  $PokemonBag.pbChangeItem(:EXPALLOFF, :EXPALL)
  Kernel.pbMessage(_INTL("The Exp All was turned on."))
  $game_switches[920] = true
  next 1 # Continue
})

ItemHandlers::UseInField.add(:BOXLINK, proc { |item|
  storage = $PokemonStorage
  pbFadeOutIn {
    scene = PokemonStorageScene.new
    screen = PokemonStorageScreen.new(scene, storage)
    screen.pbStartScreen(0) #Boot PC in organize mode
  }
  next 1
})

ItemHandlers::UseInField.add(:DIGIVICE, proc { |item|
  storage = $PokemonStorage
  pbFadeOutIn {
    scene = PokemonStorageScene.new
    screen = PokemonStorageScreen.new(scene, storage)
    screen.pbStartScreen(0) #Boot PC in organize mode
  }
  next 1
})

ItemHandlers::UseOnPokemon.add(:ANCESTRALGENE, proc { |item, pkmn, scene|
  scene.pbDisplay(_INTL("Stored {1} Ability.", pkmn.ability.name))
  $PokemonGlobal.ancestralgeneability = pkmn.ability_id
  next false
})

ItemHandlers::UseFromBag.add(:HEALIES, proc { |item|
  $Trainer.party.each do |pkmn|
    pkmn.heal
    abilities = pkmn.getAllAbilities(true)
    if abilities.include?(:POISONHEAL) || abilities.include?(:MAGICGUARD) || abilities.include?(:TOXICBOOST)
      pkmn.status = :POISON
      next
    end
    if abilities.include?(:GUTS) || abilities.include?(:GUTSPLUS) || abilities.include?(:FLAREBOOST) || abilities.include?(:FLAREBOOSTPLUS) || abilities.include?(:WILDFIRE)
      pkmn.status = :BURN
      next
    end
    if abilities.include?(:ICEBODY)
      pkmn.status = :FROZEN
      next
    end
    if abilities.include?(:QUICKFEET)
      pkmn.status = :PARALYSIS
      next
    end
  end
  pbMessage(_INTL("Your Pokémon were fully healed."))
  $PokemonGlobal.healies = true
  next 1
})

ItemHandlers::UseInField.add(:HEALIES, proc { |item|
  $Trainer.party.each do |pkmn|
    pkmn.heal
    abilities = pkmn.getAllAbilities(true)
    if abilities.include?(:POISONHEAL) || abilities.include?(:MAGICGUARD) || abilities.include?(:TOXICBOOST)
      pkmn.status = :POISON
      next
    end
    if abilities.include?(:GUTS) || abilities.include?(:GUTSPLUS) || abilities.include?(:FLAREBOOST) || abilities.include?(:FLAREBOOST) || abilities.include?(:WILDFIRE)
      pkmn.status = :BURN
      next
    end
    if abilities.include?(:ICEBODY)
      pkmn.status = :FROZEN
      next
    end
    if abilities.include?(:QUICKFEET)
      pkmn.status = :PARALYSIS
      next
    end
  end
  pbMessage(_INTL("Your Pokémon were fully healed."))
  $PokemonGlobal.healies = true
  next 1
})

ItemHandlers::UseFromBag.add(:HIGHHEALS, proc { |item|
  $Trainer.party.each do |pkmn|
    pkmn.heal
    abilities = pkmn.getAllAbilities(true)
    if abilities.include?(:POISONHEAL) || abilities.include?(:MAGICGUARD) || abilities.include?(:TOXICBOOST)
      pkmn.status = :POISON
      next
    end
    if abilities.include?(:GUTS) || abilities.include?(:GUTSPLUS) || abilities.include?(:FLAREBOOST) || abilities.include?(:FLAREBOOSTPLUS) || abilities.include?(:WILDFIRE)
      pkmn.status = :BURN
      next
    end
    if abilities.include?(:ICEBODY)
      pkmn.status = :FROZEN
      next
    end
    if abilities.include?(:QUICKFEET)
      pkmn.status = :PARALYSIS
      next
    end
  end
  pbMessage(_INTL("Your Pokémon were fully healed."))
  next 1
})

ItemHandlers::UseInField.add(:HIGHHEALS, proc { |item|
  $Trainer.party.each do |pkmn|
    pkmn.heal
    abilities = pkmn.getAllAbilities(true)
    if abilities.include?(:POISONHEAL) || abilities.include?(:MAGICGUARD) || abilities.include?(:TOXICBOOST)
      pkmn.status = :POISON
      next
    end
    if abilities.include?(:GUTS) || abilities.include?(:GUTSPLUS) || abilities.include?(:FLAREBOOST) || abilities.include?(:FLAREBOOST) || abilities.include?(:WILDFIRE)
      pkmn.status = :BURN
      next
    end
    if abilities.include?(:ICEBODY)
      pkmn.status = :FROZEN
      next
    end
    if abilities.include?(:QUICKFEET)
      pkmn.status = :PARALYSIS
      next
    end
  end
  pbMessage(_INTL("Your Pokémon were fully healed."))
  next 1
})

ItemHandlers::UseFromBag.add(:ENDGATEWAY, proc { |item|
  if useEndGateway()
    next 1
  else
    next 0
  end
})

ItemHandlers::UseInField.add(:ENDGATEWAY, proc { |item|
  if useEndGateway()
    next 1
  else
    next 0
  end
})

def useEndGateway()
  if pbInSafari? || isDarkWorld
    Kernel.pbMessage("nuh uh.")
    return false
  end
  if [51, 46, 428, 531].include?($game_map.map_id) && $PokemonGlobal.endgatewaylocation
    Kernel.pbMessage(_INTL("{1} used the End Gateway!", $Trainer.name))
    transferPlayer(*$PokemonGlobal.endgatewaylocation)
    pbEraseEscapePoint
    return true
  end

  if !HiddenMoveHandlers.triggerCanUseMove(:TELEPORT, 0, true)
    return false
  end

  Kernel.pbMessage(_INTL("{1} used the End Gateway!", $Trainer.name))
  $PokemonGlobal.endgatewaylocation = [$game_map.map_id, $game_player.x, $game_player.y]
  transferPlayer(51, 39, 52)
  pbEraseEscapePoint
  return true
end

def changeOricorioFormFromItem(pokemon, form_name, new_form)
  if !(Kernel.isPartPokemon(pokemon, :ORICORIO_1) ||
    Kernel.isPartPokemon(pokemon, :ORICORIO_2) ||
    Kernel.isPartPokemon(pokemon, :ORICORIO_3) ||
    Kernel.isPartPokemon(pokemon, :ORICORIO_4))
    pbMessage(_INTL("It had no effect."))
    return false
  end
  if changeOricorioForm(pokemon, new_form)
    pbMessage(_INTL("{1} switched to the {2} style", pokemon.name, form_name))
    pbSet(1, pokemon.name)
    return true
  else
    pbMessage(_INTL("{1} remained the same...", pokemon.name, form_name))
    return false
  end
end

ItemHandlers::UseOnPokemon.add(:REDNECTAR, proc { |item, poke, scene|
  form_name = "Baile"
  form = 1
  next changeOricorioFormFromItem(poke, form_name, form)
})

ItemHandlers::BattleUseOnPokemon.add(:REDNECTAR, proc { |item, poke, scene|
  form_name = "Baile"
  form = 1
  next changeOricorioFormFromItem(poke, form_name, form)
})

ItemHandlers::UseOnPokemon.add(:YELLOWNECTAR, proc { |item, poke, scene|
  form_name = "Pom-Pom"
  form = 2
  next changeOricorioFormFromItem(poke, form_name, form)
})

ItemHandlers::BattleUseOnPokemon.add(:YELLOWNECTAR, proc { |item, poke, scene|
  form_name = "Pom-Pom"
  form = 2
  next changeOricorioFormFromItem(poke, form_name, form)
})

ItemHandlers::UseOnPokemon.add(:PINKNECTAR, proc { |item, poke, scene|
  form_name = "Pa'u"
  form = 3
  next changeOricorioFormFromItem(poke, form_name, form)
})

ItemHandlers::BattleUseOnPokemon.add(:PINKNECTAR, proc { |item, poke, scene|
  form_name = "Pa'u"
  form = 3
  next changeOricorioFormFromItem(poke, form_name, form)
})

ItemHandlers::UseOnPokemon.add(:BLUENECTAR, proc { |item, poke, scene|
  form_name = "Sensu"
  form = 4
  next changeOricorioFormFromItem(poke, form_name, form)
})

ItemHandlers::BattleUseOnPokemon.add(:BLUENECTAR, proc { |item, poke, scene|
  form_name = "Sensu"
  form = 4
  next changeOricorioFormFromItem(poke, form_name, form)
})

ItemHandlers::UseFromBag.add(:BADEGG, proc { |item|
  pbSEPlay("egg")
  Kernel.pbMessage("* (You used the Bad Egg.)")
})

ItemHandlers::UseFromBag.add(:TRIPLESPLICER, proc { |item|
  tripleFusion(true)
})

ItemHandlers::UseFromBag.add(:MILLENNIUMANKH, proc { |item|
  bgm = $game_system.playing_bgm
  pbBGMStop(1)
  pbBGMPlay("ExodiaSummon")
  $PokemonGlobal.speedupdisabled = true
  delay = (Graphics.frame_rate*16*0.94).to_i
  viewport = Viewport.new(0,0,Graphics.width,Graphics.height)
  viewport.z = 99999
  animation = IconSprite.new(viewport)
  animation.setBitmap("Graphics/Animations/gifs/ExodiaSummon")
  pbWait(delay)
  animation.dispose
  $PokemonGlobal.speedupdisabled = false
  $PokemonGlobal.nextBattleBGM = "VSExodia"
  $PokemonBag.pbDeleteItem(:MILLENNIUMANKH) if pbLegendaryBattle("Exodia")
  pbBGMStop(1)
  pbBGMPlay(bgm)
})

ItemHandlers::UseFromBag.add(:MISSINGGIMMIGHOULCOIN, proc { |item|
  next false if !$PokemonBag.pbHasItem?(:GIMMIGHOULCOIN)
  $PokemonBag.pbDeleteItem(:MISSINGGIMMIGHOULCOIN)
  $PokemonBag.pbDeleteItem(:GIMMIGHOULCOIN)
  $PokemonBag.pbStoreItem(:ALLGIMMIGHOULCOINS)
  Kernel.pbMessage("Your 998 Gimmighoul Coins and your Gimmighoul Coin combine into 999 Gimmighoul Coins!")
})