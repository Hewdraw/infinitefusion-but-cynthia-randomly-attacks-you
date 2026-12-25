#===============================================================================
# Load various wild battle music
#===============================================================================
def pbGetWildBattleBGM(_wildParty)   # wildParty is an array of Pokémon objects
  if $PokemonGlobal.nextBattleBGM
    return $PokemonGlobal.nextBattleBGM.clone
  end
  if rand(200) == 0
    $PokemonGlobal.cynthiachance += 1000
    if rand(10) == 0
      $PokemonGlobal.hatsunemikuchance += 1000
      return pbStringToAudioFile("Miku")
    end
    return pbStringToAudioFile("CynthiaEncounter1")
  end
  ret = nil
  if !ret
    # Check map metadata
    map_metadata = GameData::MapMetadata.try_get($game_map.map_id)
    music = (map_metadata) ? map_metadata.wild_battle_BGM : nil
    ret = pbStringToAudioFile(music) if music && music != ""
  end
  if !ret
    # Check global metadata
    music = GameData::Metadata.get.wild_battle_BGM
    ret = pbStringToAudioFile(music) if music && music!=""
  end
  ret = pbStringToAudioFile("battle_wild") if !ret
  return ret
end

def pbGetWildVictoryME
  if $PokemonGlobal.nextBattleME
    return $PokemonGlobal.nextBattleME.clone
  end
  ret = pbStringToAudioFile(Settings::WILD_VICTORY_MUSIC)
  ret.name = "../../Audio/ME/"+ret.name
  return ret
end

def pbGetWildCaptureME
  if $PokemonGlobal.nextBattleCaptureME
    return $PokemonGlobal.nextBattleCaptureME.clone
  end
  ret = nil
  if !ret
    # Check map metadata
    map_metadata = GameData::MapMetadata.try_get($game_map.map_id)
    music = (map_metadata) ? map_metadata.wild_capture_ME : nil
    ret = pbStringToAudioFile(music) if music && music != ""
  end
  if !ret
    # Check global metadata
    music = GameData::Metadata.get.wild_capture_ME
    ret = pbStringToAudioFile(music) if music && music!=""
  end
  ret = pbStringToAudioFile("Battle capture success") if !ret
  ret.name = "../../Audio/ME/"+ret.name
  return ret
end

#===============================================================================
# Load/play various trainer battle music
#===============================================================================
def pbPlayTrainerIntroME(trainer_type)
  trainer_type_data = GameData::TrainerType.get(trainer_type)
  return if nil_or_empty?(trainer_type_data.intro_ME)
  bgm = pbStringToAudioFile(trainer_type_data.intro_ME)
  pbMEPlay(bgm)
end

def pbGetTrainerBattleBGM(trainer)   # can be a Player, NPCTrainer or an array of them
  if $PokemonGlobal.nextBattleBGM
    return $PokemonGlobal.nextBattleBGM.clone
  end
  if rand(75) == 0 && $PokemonGlobal.towervalues.nil?
    $PokemonGlobal.cynthiachance = 0 if $PokemonGlobal.cynthiachance.nil?
    $PokemonGlobal.cynthiachance += 1000
    if rand(10) == 0
      $PokemonGlobal.hatsunemikuchance = 0 if $PokemonGlobal.hatsunemikuchance.nil?
      $PokemonGlobal.hatsunemikuchance += 1000
      return pbStringToAudioFile("Miku")
    end
    return pbStringToAudioFile("CynthiaEncounter1")
  end
  ret = nil
  music = nil
  trainerarray = (trainer.is_a?(Array)) ? trainer : [trainer]
  trainerarray.each do |t|
    trainer_type_data = GameData::TrainerType.get(t.trainer_type)
    music = trainer_type_data.battle_BGM if trainer_type_data.battle_BGM
    return pbStringToAudioFile("VSGhostCynthia") if trainer_type_data.id == :GHOST_Cynthia
    return pbStringToAudioFile("VSCynthia2") if trainer_type_data.id == :CHAMPION_Sinnoh2
    return pbStringToAudioFile("VSLiterallyCynthia") if trainer_type_data.id == :WuhuIslandExecutioner || (trainer_type_data.id == :TEAMROCKET_M && trainer_type_data.name == "Giorgio")
    if [:CHAMPION_Sinnoh, :CHAMPION_Sinnoh_Alt, :CHAMPION_Sinnoh_Alt2].include?(trainer_type_data.id)
      return pbStringToAudioFile("CynthiaEncounter1") if pbCynthiaGetBadgeCount <= 2
      return pbStringToAudioFile("CynthiaEncounter2") if pbCynthiaGetBadgeCount <= 5
      return pbStringToAudioFile("CynthiaEncounter3") if pbCynthiaGetBadgeCount <= 7
      return pbStringToAudioFile("CynthiaEncounter4") if pbCynthiaGetBadgeCount <= 9
      return pbStringToAudioFile("CynthiaEncounter5") if pbCynthiaGetBadgeCount <= 12
      return pbStringToAudioFile("CynthiaEncounter6") if pbCynthiaGetBadgeCount <= 14
      return pbStringToAudioFile("CynthiaEncounter7")
    end
    return pbStringToAudioFile("VSChampionHisui") if trainer_type_data.id == :CHAMPION_Hisui
    return pbStringToAudioFile("TheSkeletonAppears") if [:Skeleton_Dev, :DarkSkeleton_Dev].include?(trainer_type_data.id) && trainerarray.length() == 1
    return pbStringToAudioFile("CtcUNOwen") if [:Dragon_Dev, :Upside_Down_Dev].include?(trainer_type_data.id) && trainerarray.length() == 1
    return pbStringToAudioFile("VSSkeletonDragon") if trainer_type_data.id == :Skeleton_Dev
    return pbStringToAudioFile("Miku") if [:CREATOR_Minecraft, :CREATOR_Minecraft2, :CREATOR_Minecraft3, :COOLTRAINER_MIKU, :Sound_of_Future].include?(trainer_type_data.id)
    return pbStringToAudioFile("Miku2") if [:CREATOR_Minecraft4].include?(trainer_type_data.id)
    return pbStringToAudioFile("MikuFairy") if trainer_type_data.id == :TYPE_EXPERT_FAIRY
    return pbStringToAudioFile("VSGennedMiku") if trainer_type_data.id == :CV01
    return pbStringToAudioFile("Volo") if trainer_type_data.id == :YOUNGSTER && trainer_type_data.name == "Joe"
    return pbStringToAudioFile("Dennis") if trainer_type_data.id == :TEAMROCKET
    return pbStringToAudioFile("VSGiovanni") if trainer_type_data.id == :LEADER_Giovanni
    return pbStringToAudioFile("CynthiaEncounter4") if trainer_type_data.id == :TOWER_TYCOON
  end
  ret = pbStringToAudioFile(music) if music && music!=""
  if !ret
    # Check map metadata
    map_metadata = GameData::MapMetadata.try_get($game_map.map_id)
    music = (map_metadata) ? map_metadata.trainer_battle_BGM : nil
    ret = pbStringToAudioFile(music) if music && music != ""
  end
  if !ret
    # Check global metadata
    music = GameData::Metadata.get.trainer_battle_BGM
    if music && music!=""
      ret = pbStringToAudioFile(music)
    end
  end
  ret = pbStringToAudioFile("battle_trainer") if !ret
  return ret
end

def pbGetTrainerBattleBGMFromType(trainertype)
  if $PokemonGlobal.nextBattleBGM
    return $PokemonGlobal.nextBattleBGM.clone
  end
  trainer_type_data = GameData::TrainerType.get(trainertype)
  ret = trainer_type_data.battle_BGM if trainer_type_data.battle_BGM
  if !ret
    # Check map metadata
    map_metadata = GameData::MapMetadata.try_get($game_map.map_id)
    music = (map_metadata) ? map_metadata.trainer_battle_BGM : nil
    ret = pbStringToAudioFile(music) if music && music != ""
  end
  if !ret
    # Check global metadata
    music = GameData::Metadata.get.trainer_battle_BGM
    ret = pbStringToAudioFile(music) if music && music!=""
  end
  ret = pbStringToAudioFile("battle_trainer") if !ret
  return ret
end

def pbGetTrainerVictoryME(trainer)   # can be a Player, NPCTrainer or an array of them
begin
  if $PokemonGlobal.nextBattleME
    return $PokemonGlobal.nextBattleME.clone
  end
  if trainer.is_a?(Array)
    npcTrainer=trainer[0]
  else
    npcTrainer=trainer
  end

  if is_gym_leader(npcTrainer)
    ret = pbStringToAudioFile(Settings::LEADER_VICTORY_MUSIC)
  elsif is_champion(npcTrainer)
    ret = pbStringToAudioFile(Settings::CHAMPION_VICTORY_MUSIC)
  elsif is_evil_team(npcTrainer)
    ret = pbStringToAudioFile(Settings::GRUNT_VICTORY_MUSIC)
  else
    ret = pbStringToAudioFile(Settings::TRAINER_VICTORY_MUSIC)
  end
  ret.name = "../../Audio/ME/"+ret.name
  return ret
rescue
  ret = pbStringToAudioFile(Settings::TRAINER_VICTORY_MUSIC)
  ret.name = "../../Audio/ME/"+ret.name
  return ret
end

end

GYM_LEADERS_TYPES=[:LEADER_Brock,:LEADER_Misty, :LEADER_Surge, :LEADER_Erika, :LEADER_Koga, :LEADER_Sabrina, :LEADER_Blaine,
             :LEADER_Giovanni, :ELITEFOUR_Lorelei, :ELITEFOUR_Bruno, :ELITEFOUR_Agatha, :ELITEFOUR_Lance, :CHAMPION,
             :LEADER_Whitney, :LEADER_Kurt, :LEADER_Falkner, :LEADER_Clair, :LEADER_Morty, :LEADER_Pryce, :LEADER_Chuck,
             :LEADER_Jasmine,
                   :ROCKETBOSS,
             :LEADER_Roxanne, :LEADER_Brawly, :LEADER_Wattson, :LEADER_Flannery, :LEADER_Norman, :LEADER_Winona,
             :LEADER_Tate, :LEADER_Liza,
             :LEADER_Wallace, :LEADER_Juan,
             :ELITEFOUR_Sidney, :ELITEFOUR_Phoebe, :ELITEFOUR_Glacia, :ELITEFOUR_Drake,
]
EVIL_TEAM_TYPES=[:TEAMROCKET_M,:TEAMROCKET_F,:ROCKETEXEC_F, :ROCKETEXEC_M, :ROCKETEXEC_Ariana, :ROCKETEXEC_Archer,
                 :TEAM_AQUA_GRUNT_M, :TEAM_AQUA_GRUNT_F, :TEAM_AQUA_EXEC_M, :TEAM_AQUA_EXEC_F, :TEAM_AQUA_BOSS,
                 :TEAM_MAGMA_GRUNT_M, :TEAM_MAGMA_GRUNT_F, :TEAM_MAGMA_EXEC_M, :TEAM_MAGMA_EXEC_F, :TEAM_MAGMA_BOSS,
                 :TEAM_MAGMAQUA_GRUNT_M, :TEAM_MAGMAQUA_GRUNT_F]

CHAMPION_TYPES=[:CHAMPION_Steven, :CHAMPION, :CHAMPION_Sinnoh]

def is_gym_leader(trainer)
  return GYM_LEADERS_TYPES.include?(trainer.trainer_type)
end

def is_evil_team(trainer)
  return EVIL_TEAM_TYPES.include?(trainer.trainer_type)
end

def is_champion(trainer)
  return CHAMPION_TYPES.include?(trainer.trainer_type)
end
