#===============================================================================
# Starts rainy weather. (Rain Dance)
#===============================================================================
class PokeBattle_Move_100 < PokeBattle_WeatherMove
  def initialize(battle, move)
    super
    @weatherType = :Rain
  end
end

#===============================================================================
# Starts sandstorm weather. (Sandstorm)
#===============================================================================
class PokeBattle_Move_101 < PokeBattle_WeatherMove
  def initialize(battle, move)
    super
    @weatherType = :Sandstorm
  end
end

#===============================================================================
# Starts hail weather. (Hail)
#===============================================================================
class PokeBattle_Move_102 < PokeBattle_WeatherMove
  def initialize(battle, move)
    super
    @weatherType = :Hail
  end
end

#===============================================================================
# Entry hazard. Lays spikes on the opposing side (max. 3 layers). (Spikes)
#===============================================================================
class PokeBattle_Move_103 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if user.pbOpposingSide.effects[PBEffects::Spikes] >= 3 && statusMove?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    return if user.pbOpposingSide.effects[PBEffects::Spikes] >= 3
    user.pbOpposingSide.effects[PBEffects::Spikes] += 1
    @battle.pbDisplay(_INTL("Spikes were scattered all around {1}'s feet!",
                            user.pbOpposingTeam(true)))
  end
end

#===============================================================================
# Entry hazard. Lays poison spikes on the opposing side (max. 2 layers).
# (Toxic Spikes)
#===============================================================================
class PokeBattle_Move_104 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if user.pbOpposingSide.effects[PBEffects::ToxicSpikes] >= 2
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    user.pbOpposingSide.effects[PBEffects::ToxicSpikes] += 1
    @battle.pbDisplay(_INTL("Poison spikes were scattered all around {1}'s feet!",
                            user.pbOpposingTeam(true)))
  end
end

#===============================================================================
# Entry hazard. Lays stealth rocks on the opposing side. (Stealth Rock)
#===============================================================================
class PokeBattle_Move_105 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if user.pbOpposingSide.effects[PBEffects::StealthRock] && statusMove?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    user.pbOpposingSide.effects[PBEffects::StealthRock] = true
    @battle.pbDisplay(_INTL("Pointed stones float in the air around {1}!",
                            user.pbOpposingTeam(true)))
  end
end

#===============================================================================
# Combos with another Pledge move used by the ally. (Grass Pledge)
# If the move is a combo, power is doubled and causes either a sea of fire or a
# swamp on the opposing side.
#===============================================================================
class PokeBattle_Move_106 < PokeBattle_PledgeMove
  def initialize(battle, move)
    super
    # [Function code to combo with, effect, override type, override animation]
    @combos = [["107", :SeaOfFire, :FIRE, :FIREPLEDGE],
               ["108", :Swamp, nil, nil]]
  end
end

#===============================================================================
# Combos with another Pledge move used by the ally. (Fire Pledge)
# If the move is a combo, power is doubled and causes either a rainbow on the
# user's side or a sea of fire on the opposing side.
#===============================================================================
class PokeBattle_Move_107 < PokeBattle_PledgeMove
  def initialize(battle, move)
    super
    # [Function code to combo with, effect, override type, override animation]
    @combos = [["108", :Rainbow, :WATER, :WATERPLEDGE],
               ["106", :SeaOfFire, nil, nil]]
  end
end

#===============================================================================
# Combos with another Pledge move used by the ally. (Water Pledge)
# If the move is a combo, power is doubled and causes either a swamp on the
# opposing side or a rainbow on the user's side.
#===============================================================================
class PokeBattle_Move_108 < PokeBattle_PledgeMove
  def initialize(battle, move)
    super
    # [Function code to combo with, effect, override type, override animation]
    @combos = [["106", :Swamp, :GRASS, :GRASSPLEDGE],
               ["107", :Rainbow, nil, nil]]
  end
end

#===============================================================================
# Scatters coins that the player picks up after winning the battle. (Pay Day)
# NOTE: In Gen 6+, if the user levels up after this move is used, the amount of
#       money picked up depends on the user's new level rather than its level
#       when it used the move. I think this is sill
# y, so I haven't coded this
#       effect.
#===============================================================================
class PokeBattle_Move_109 < PokeBattle_Move
  def pbEffectGeneral(user)
    if user.pbOwnedByPlayer?
      @battle.field.effects[PBEffects::PayDay] += 5 * user.level
    end
    @battle.pbDisplay(_INTL("Coins were scattered everywhere!"))
  end
end

#===============================================================================
# Ends the opposing side's Light Screen, Reflect and Aurora Break. (Brick Break,
# Psychic Fangs)
#===============================================================================
class PokeBattle_Move_10A < PokeBattle_Move
  def ignoresReflect?
    return true;
  end

  def pbEffectGeneral(user)
    if user.pbOpposingSide.effects[PBEffects::LightScreen] > 0
      user.pbOpposingSide.effects[PBEffects::LightScreen] = 0
      @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::Reflect] > 0
      user.pbOpposingSide.effects[PBEffects::Reflect] = 0
      @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::AuroraVeil] > 0
      user.pbOpposingSide.effects[PBEffects::AuroraVeil] = 0
      @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", user.pbOpposingTeam))
    end
  end

  def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    if user.pbOpposingSide.effects[PBEffects::LightScreen] > 0 ||
      user.pbOpposingSide.effects[PBEffects::Reflect] > 0 ||
      user.pbOpposingSide.effects[PBEffects::AuroraVeil] > 0
      hitNum = 1 # Wall-breaking anim
    end
    super
  end
end

#===============================================================================
# If attack misses, user takes crash damage of 1/2 of max HP.
# (High Jump Kick, Jump Kick)
#===============================================================================
class PokeBattle_Move_10B < PokeBattle_Move
  def recoilMove?
    return true;
  end

  def unusableInGravity?
    return true;
  end

  def pbCrashDamage(user)
    return if !user.takesIndirectDamage?
    @battle.pbDisplay(_INTL("{1} kept going and crashed!", user.pbThis))
    @battle.scene.pbDamageAnimation(user)
    user.pbReduceHP(user.totalhp / 2, false)
    user.pbItemHPHealCheck
    user.pbFaint if user.fainted?
  end
end

#===============================================================================
# User turns 1/4 of max HP into a substitute. (Substitute)
#===============================================================================
class PokeBattle_Move_10C < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if user.effects[PBEffects::Substitute] > 0 || user.effects[PBEffects::RedstoneCube] > 0
      @battle.pbDisplay(_INTL("{1} already has a substitute!", user.pbThis))
      return true
    end
    @subLife = user.totalhp / 4
    @subLife = 1 if @subLife < 1
    if user.hp <= @subLife
      @battle.pbDisplay(_INTL("But it does not have enough HP left to make a substitute!"))
      return true
    end
    return false
  end

  def pbOnStartUse(user, targets)
    user.pbReduceHP(@subLife, false, false)
    user.pbItemHPHealCheck
  end

  def pbEffectGeneral(user)
    user.effects[PBEffects::Trapping] = 0
    user.effects[PBEffects::TrappingMove] = nil
    user.effects[PBEffects::Substitute] = @subLife
    @battle.pbDisplay(_INTL("{1} put in a substitute!", user.pbThis))
    @battle.scene.pbChangePokemon(user,Pokemon.new(:PLACEHOLDER1, 1))
  end
end

#===============================================================================
# User is Ghost: User loses 1/2 of max HP, and curses the target.
# Cursed Pokémon lose 1/4 of their max HP at the end of each round.
# User is not Ghost: Decreases the user's Speed by 1 stage, and increases the
# user's Attack and Defense by 1 stage each. (Curse)
#===============================================================================
class PokeBattle_Move_10D < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbTarget(user)
    return GameData::Target.get(:NearFoe) if user.pbHasType?(:GHOST)
    return super
  end

  def pbMoveFailed?(user, targets)
    return false if user.pbHasType?(:GHOST)
    if !user.pbCanLowerStatStage?(:SPEED, user, self) &&
      !user.pbCanRaiseStatStage?(:ATTACK, user, self) &&
      !user.pbCanRaiseStatStage?(:DEFENSE, user, self)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbFailsAgainstTarget?(user, target)
    if user.pbHasType?(:GHOST) && target.effects[PBEffects::Curse]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    return if user.pbHasType?(:GHOST)
    # Non-Ghost effect
    if user.pbCanLowerStatStage?(:SPEED, user, self)
      user.pbLowerStatStage(:SPEED, 1, user)
    end
    showAnim = true
    if user.pbCanRaiseStatStage?(:ATTACK, user, self)
      if user.pbRaiseStatStage(:ATTACK, 1, user, showAnim)
        showAnim = false
      end
    end
    if user.pbCanRaiseStatStage?(:DEFENSE, user, self)
      user.pbRaiseStatStage(:DEFENSE, 1, user, showAnim)
    end
  end

  def pbEffectAgainstTarget(user, target)
    return if !user.pbHasType?(:GHOST)
    # Ghost effect
    @battle.pbDisplay(_INTL("{1} cut its own HP and laid a curse on {2}!", user.pbThis, target.pbThis(true)))
    @battle.applyEffect(user, target, :Curse, true, {:nomessage => true})
    user.pbReduceHP(user.totalhp / 2, false)
    user.pbItemHPHealCheck
  end

  def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    hitNum = 1 if !user.pbHasType?(:GHOST) # Non-Ghost anim
    super
  end
end

#===============================================================================
# Target's last move used loses 4 PP. (Spite)
#===============================================================================
class PokeBattle_Move_10E < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbFailsAgainstTarget?(user, target)
    failed = true
    if target.lastRegularMoveUsed
      target.eachMove do |m|
        next if m.id != target.lastRegularMoveUsed || m.pp == 0 || m.total_pp <= 0
        failed = false; break
      end
    end
    if failed
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.eachMove do |m|
      next if m.id != target.lastRegularMoveUsed
      reduction = [4, m.pp].min
      target.pbSetPP(m, m.pp - reduction)
      @battle.pbDisplay(_INTL("It reduced the PP of {1}'s {2} by {3}!",
                              target.pbThis(true), m.name, reduction))
      break
    end
  end
end

#===============================================================================
# Target will lose 1/4 of max HP at end of each round, while asleep. (Nightmare)
#===============================================================================
class PokeBattle_Move_10F < PokeBattle_Move
  def pbFailsAgainstTarget?(user, target)
    if !target.asleep? || target.effects[PBEffects::Nightmare]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::Nightmare] = true
    @battle.pbDisplay(_INTL("{1} began having a nightmare!", target.pbThis))
  end
end

#===============================================================================
# Removes trapping moves, entry hazards and Leech Seed on user/user's side.
# (Rapid Spin)
#===============================================================================
class PokeBattle_Move_110 < PokeBattle_StatUpMove
  def initialize(battle, move)
    super
    @statUp = [:SPEED, 1]
  end

  def pbEffectAfterAllHits(user, target)
    return if user.fainted? || target.damageState.unaffected
    if user.effects[PBEffects::Trapping] > 0
      trapMove = GameData::Move.get(user.effects[PBEffects::TrappingMove]).name
      trapUser = @battle.battlers[user.effects[PBEffects::TrappingUser]]
      @battle.pbDisplay(_INTL("{1} got free of {2}'s {3}!", user.pbThis, trapUser.pbThis(true), trapMove))
      user.effects[PBEffects::Trapping] = 0
      user.effects[PBEffects::TrappingMove] = nil
      user.effects[PBEffects::TrappingUser] = -1
    end
    if user.effects[PBEffects::LeechSeed] >= 0
      user.effects[PBEffects::LeechSeed] = -1
      @battle.pbDisplay(_INTL("{1} shed Leech Seed!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::StealthRock]
      user.pbOwnSide.effects[PBEffects::StealthRock] = false
      @battle.pbDisplay(_INTL("{1} blew away stealth rocks!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::Spikes] > 0
      user.pbOwnSide.effects[PBEffects::Spikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::ToxicSpikes] > 0
      user.pbOwnSide.effects[PBEffects::ToxicSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away poison spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::FlameSpikes] > 0
      user.pbOwnSide.effects[PBEffects::FlameSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away flame spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::FrostSpikes] > 0
      user.pbOwnSide.effects[PBEffects::FrostSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away frost spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::ChargeStones]
      user.pbOwnSide.effects[PBEffects::ChargeStones] = false
      @battle.pbDisplay(_INTL("{1} blew away charge stones!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::StickyWeb]
      user.pbOwnSide.effects[PBEffects::StickyWeb] = false
      @battle.pbDisplay(_INTL("{1} blew away sticky webs!", user.pbThis))
    end
  end
end

#===============================================================================
# Attacks 2 rounds in the future. (Doom Desire, Future Sight)
#===============================================================================
class PokeBattle_Move_111 < PokeBattle_Move
  def cannotRedirect?
    return true;
  end

  def pbDamagingMove? # Stops damage being dealt in the setting-up turn
    return false if !@battle.futureSight
    return super
  end

  def pbAccuracyCheck(user, target)
    return true if !@battle.futureSight
    return super
  end

  def pbDisplayUseMessage(user)
    super if !@battle.futureSight
  end

  def pbFailsAgainstTarget?(user, target)
    if !@battle.futureSight &&
      @battle.positions[target.index].effects[PBEffects::FutureSightCounter] > 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    return if @battle.futureSight # Attack is hitting
    effects = @battle.positions[target.index].effects
    effects[PBEffects::FutureSightCounter] = 3
    effects[PBEffects::FutureSightMove] = @id
    effects[PBEffects::FutureSightUserIndex] = user.index
    effects[PBEffects::FutureSightUserPartyIndex] = user.pokemonIndex
    if @id == :DOOMDESIRE
      @battle.pbDisplay(_INTL("{1} chose Doom Desire as its destiny!", user.pbThis))
    else
      @battle.pbDisplay(_INTL("{1} foresaw an attack!", user.pbThis))
    end
  end

  def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    hitNum = 1 if !@battle.futureSight # Charging anim
    super
  end
end

#===============================================================================
# Increases the user's Defense and Special Defense by 1 stage each. Ups the
# user's stockpile by 1 (max. 3). (Stockpile)
#===============================================================================
class PokeBattle_Move_112 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if user.effects[PBEffects::Stockpile] >= 3
      @battle.pbDisplay(_INTL("{1} can't stockpile any more!", user.pbThis))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    user.effects[PBEffects::Stockpile] += 1
    @battle.pbDisplay(_INTL("{1} stockpiled {2}!",
                            user.pbThis, user.effects[PBEffects::Stockpile]))
    showAnim = true
    if user.pbCanRaiseStatStage?(:DEFENSE, user, self)
      if user.pbRaiseStatStage(:DEFENSE, 1, user, showAnim)
        user.effects[PBEffects::StockpileDef] += 1
        showAnim = false
      end
    end
    if user.pbCanRaiseStatStage?(:SPECIAL_DEFENSE, user, self)
      if user.pbRaiseStatStage(:SPECIAL_DEFENSE, 1, user, showAnim)
        user.effects[PBEffects::StockpileSpDef] += 1
      end
    end
  end
end

#===============================================================================
# Power is 100 multiplied by the user's stockpile (X). Resets the stockpile to
# 0. Decreases the user's Defense and Special Defense by X stages each. (Spit Up)
#===============================================================================
class PokeBattle_Move_113 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if user.effects[PBEffects::Stockpile] == 0
      @battle.pbDisplay(_INTL("But it failed to spit up a thing!"))
      return true
    end
    return false
  end

  def pbBaseDamage(baseDmg, user, target)
    return 100 * user.effects[PBEffects::Stockpile]
  end

  def pbEffectAfterAllHits(user, target)
    return if user.fainted? || user.effects[PBEffects::Stockpile] == 0
    return if target.damageState.unaffected
    @battle.pbDisplay(_INTL("{1}'s stockpiled effect wore off!", user.pbThis))
    return if @battle.pbAllFainted?(target.idxOwnSide)
    showAnim = true
    if user.effects[PBEffects::StockpileDef] > 0 &&
      user.pbCanLowerStatStage?(:DEFENSE, user, self)
      if user.pbLowerStatStage(:DEFENSE, user.effects[PBEffects::StockpileDef], user, showAnim)
        showAnim = false
      end
    end
    if user.effects[PBEffects::StockpileSpDef] > 0 &&
      user.pbCanLowerStatStage?(:SPECIAL_DEFENSE, user, self)
      user.pbLowerStatStage(:SPECIAL_DEFENSE, user.effects[PBEffects::StockpileSpDef], user, showAnim)
    end
    user.effects[PBEffects::Stockpile] = 0
    user.effects[PBEffects::StockpileDef] = 0
    user.effects[PBEffects::StockpileSpDef] = 0
  end
end

#===============================================================================
# Heals user depending on the user's stockpile (X). Resets the stockpile to 0.
# Decreases the user's Defense and Special Defense by X stages each. (Swallow)
#===============================================================================
class PokeBattle_Move_114 < PokeBattle_Move
  def healingMove?
    return true;
  end

  def pbMoveFailed?(user, targets)
    if user.effects[PBEffects::Stockpile] == 0
      @battle.pbDisplay(_INTL("But it failed to swallow a thing!"))
      return true
    end
    if !user.canHeal? &&
      user.effects[PBEffects::StockpileDef] == 0 &&
      user.effects[PBEffects::StockpileSpDef] == 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    hpGain = 0
    case [user.effects[PBEffects::Stockpile], 1].max
    when 1 then
      hpGain = user.totalhp / 4
    when 2 then
      hpGain = user.totalhp / 2
    when 3 then
      hpGain = user.totalhp
    end
    if user.pbRecoverHP(hpGain) > 0
      @battle.pbDisplay(_INTL("{1}'s HP was restored.", user.pbThis))
    end
    @battle.pbDisplay(_INTL("{1}'s stockpiled effect wore off!", user.pbThis))
    showAnim = true
    if user.effects[PBEffects::StockpileDef] > 0 &&
      user.pbCanLowerStatStage?(:DEFENSE, user, self)
      if user.pbLowerStatStage(:DEFENSE, user.effects[PBEffects::StockpileDef], user, showAnim)
        showAnim = false
      end
    end
    if user.effects[PBEffects::StockpileSpDef] > 0 &&
      user.pbCanLowerStatStage?(:SPECIAL_DEFENSE, user, self)
      user.pbLowerStatStage(:SPECIAL_DEFENSE, user.effects[PBEffects::StockpileSpDef], user, showAnim)
    end
    user.effects[PBEffects::Stockpile] = 0
    user.effects[PBEffects::StockpileDef] = 0
    user.effects[PBEffects::StockpileSpDef] = 0
  end
end

#===============================================================================
# Fails if user was hit by a damaging move this round. (Focus Punch)
#===============================================================================
class PokeBattle_Move_115 < PokeBattle_Move
  def pbDisplayChargeMessage(user)
    user.effects[PBEffects::FocusPunch] = true
    @battle.pbCommonAnimation("FocusPunch", user)
    @battle.pbDisplay(_INTL("{1} is tightening its focus!", user.pbThis))
  end

  def pbDisplayUseMessage(user)
    super if !user.effects[PBEffects::FocusPunch] || user.lastHPLost == 0
  end

  def pbMoveFailed?(user, targets)
    if user.effects[PBEffects::FocusPunch] && user.lastHPLost > 0
      @battle.pbDisplay(_INTL("{1} lost its focus and couldn't move!", user.pbThis))
      return true
    end
    return false
  end
end

#===============================================================================
# Fails if the target didn't chose a damaging move to use this round, or has
# already moved. (Sucker Punch)
#===============================================================================
class PokeBattle_Move_116 < PokeBattle_Move
  def pbFailsAgainstTarget?(user, target)
    if @battle.choices[target.index][0] != :UseMove
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    oppMove = @battle.choices[target.index][2]
    if !oppMove ||
      (oppMove.function != "0B0" && # Me First
        (target.movedThisRound? || oppMove.statusMove?))
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end
end

#===============================================================================
# This round, user becomes the target of attacks that have single targets.
# (Follow Me, Rage Powder)
#===============================================================================
class PokeBattle_Move_117 < PokeBattle_Move
  def pbEffectGeneral(user)
    user.effects[PBEffects::FollowMe] = 1
    user.eachAlly do |b|
      next if b.effects[PBEffects::FollowMe] < user.effects[PBEffects::FollowMe]
      user.effects[PBEffects::FollowMe] = b.effects[PBEffects::FollowMe] + 1
    end
    user.effects[PBEffects::RagePowder] = true if @id == :RAGEPOWDER
    @battle.pbDisplay(_INTL("{1} became the center of attention!", user.pbThis))
  end
end

#===============================================================================
# For 5 rounds, increases gravity on the field. Pokémon cannot become airborne.
# (Gravity)
#===============================================================================
class PokeBattle_Move_118 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if @battle.field.effects[PBEffects::Gravity] > 0 || user.hasActiveEmera?(:HEAVYCORE)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    @battle.applyEffect(user, @battle.field, :Gravity, 5)
  end
end

#===============================================================================
# For 5 rounds, user becomes airborne. (Magnet Rise)
#===============================================================================
class PokeBattle_Move_119 < PokeBattle_Move
  def unusableInGravity?
    return true;
  end

  def pbMoveFailed?(user, targets)
    if user.effects[PBEffects::Ingrain] ||
      user.effects[PBEffects::SmackDown] ||
      user.effects[PBEffects::MagnetRise] > 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    user.effects[PBEffects::MagnetRise] = 5
    @battle.pbDisplay(_INTL("{1} levitated with electromagnetism!", user.pbThis))
  end
end

#===============================================================================
# For 3 rounds, target becomes airborne and can always be hit. (Telekinesis)
#===============================================================================
class PokeBattle_Move_11A < PokeBattle_Move
  def unusableInGravity?
    return true;
  end

  def pbFailsAgainstTarget?(user, target)
    if target.effects[PBEffects::Ingrain] ||
      target.effects[PBEffects::SmackDown] ||
      target.effects[PBEffects::Telekinesis] > 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    if target.isSpecies?(:DIGLETT) ||
      target.isSpecies?(:DUGTRIO) ||
      target.isSpecies?(:SANDYGAST) ||
      target.isSpecies?(:PALOSSAND) ||
      (target.isSpecies?(:GENGAR) && target.mega?)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::Telekinesis] = 3
    @battle.pbDisplay(_INTL("{1} was hurled into the air!", target.pbThis))
  end
end

#===============================================================================
# Hits airborne semi-invulnerable targets. (Sky Uppercut)
#===============================================================================
class PokeBattle_Move_11B < PokeBattle_Move
  def hitsFlyingTargets?
    return true;
  end
end

#===============================================================================
# Grounds the target while it remains active. Hits some semi-invulnerable
# targets. (Smack Down, Thousand Arrows)
#===============================================================================
class PokeBattle_Move_11C < PokeBattle_Move
  def hitsFlyingTargets?
    return true;
  end

  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::NORMAL_EFFECTIVE_ONE if moveType == :GROUND && defType == :FLYING && !target.isFusionOf(:FANROTOM)
    return super
  end

  def pbEffectAfterAllHits(user, target)
    return if target.fainted?
    return if target.damageState.unaffected || target.damageState.substitute
    return if target.inTwoTurnAttack?("0CE") || target.effects[PBEffects::SkyDrop] >= 0 # Sky Drop
    return if !target.airborne? && !target.inTwoTurnAttack?("0C9", "0CC") # Fly/Bounce
    target.effects[PBEffects::SmackDown] = true
    if target.inTwoTurnAttack?("0C9", "0CC") # Fly/Bounce. NOTE: Not Sky Drop.
      target.effects[PBEffects::TwoTurnAttack] = nil
      @battle.pbClearChoice(target.index) if !target.movedThisRound?
    end
    target.effects[PBEffects::MagnetRise] = 0
    target.effects[PBEffects::Telekinesis] = 0
    @battle.pbDisplay(_INTL("{1} fell straight down!", target.pbThis))
  end
end

#===============================================================================
# Target moves immediately after the user, ignoring priority/speed. (After You)
#===============================================================================
class PokeBattle_Move_11D < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbFailsAgainstTarget?(user, target)
    # Target has already moved this round
    return true if pbMoveFailedTargetAlreadyMoved?(target)
    # Target was going to move next anyway (somehow)
    if target.effects[PBEffects::MoveNext]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    # Target didn't choose to use a move this round
    oppMove = @battle.choices[target.index][2]
    if !oppMove
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::MoveNext] = true
    target.effects[PBEffects::Quash] = 0
    @battle.pbDisplay(_INTL("{1} took the kind offer!", target.pbThis))
  end
end

#===============================================================================
# Target moves last this round, ignoring priority/speed. (Quash)
#===============================================================================
class PokeBattle_Move_11E < PokeBattle_Move
  def pbFailsAgainstTarget?(user, target)
    return true if pbMoveFailedTargetAlreadyMoved?(target)
    # Target isn't going to use a move
    oppMove = @battle.choices[target.index][2]
    if !oppMove
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    # Target is already maximally Quashed and will move last anyway
    highestQuash = 0
    @battle.battlers.each do |b|
      next if b.effects[PBEffects::Quash] <= highestQuash
      highestQuash = b.effects[PBEffects::Quash]
    end
    if highestQuash > 0 && target.effects[PBEffects::Quash] == highestQuash
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    # Target was already going to move last
    if highestQuash == 0 && @battle.pbPriority.last.index == target.index
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    highestQuash = 0
    @battle.battlers.each do |b|
      next if b.effects[PBEffects::Quash] <= highestQuash
      highestQuash = b.effects[PBEffects::Quash]
    end
    target.effects[PBEffects::Quash] = highestQuash + 1
    target.effects[PBEffects::MoveNext] = false
    @battle.pbDisplay(_INTL("{1}'s move was postponed!", target.pbThis))
  end
end

#===============================================================================
# For 5 rounds, for each priority bracket, slow Pokémon move before fast ones.
# (Trick Room)
#===============================================================================
class PokeBattle_Move_11F < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if @battle.field.effects[PBEffects::TrickRoom] > 100
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    if @battle.field.effects[PBEffects::TrickRoom] > 0
      @battle.field.effects[PBEffects::TrickRoom] = 0
      @battle.pbDisplay(_INTL("{1} reverted the dimensions!", user.pbThis))
    else
      @battle.applyEffect(user, @battle.field, :TrickRoom, 5)
      @battle.pbDisplay(_INTL("{1} twisted the dimensions!", user.pbThis))
    end
  end

  def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    return if @battle.field.effects[PBEffects::TrickRoom] > 0 # No animation
    super
  end
end

#===============================================================================
# User switches places with its ally. (Ally Switch)
#===============================================================================
class PokeBattle_Move_120 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    numTargets = 0
    if !user.effects[PBEffects::Commander]
      @idxAlly = -1
      idxUserOwner = @battle.pbGetOwnerIndexFromBattlerIndex(user.index)
      user.eachAlly do |b|
        next if @battle.pbGetOwnerIndexFromBattlerIndex(b.index) != idxUserOwner
        next if !b.near?(user)
        next if b.effects[PBEffects::Commander]
        numTargets += 1
        @idxAlly = b.index
      end
    end
    if numTargets != 1
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    idxA = user.index
    idxB = @idxAlly
    if @battle.pbSwapBattlers(idxA, idxB)
      @battle.pbDisplay(_INTL("{1} and {2} switched places!",
                              @battle.battlers[idxB].pbThis, @battle.battlers[idxA].pbThis(true)))
    end
  end
end

#===============================================================================
# Target's Attack is used instead of user's Attack for this move's calculations.
# (Foul Play)
#===============================================================================
class PokeBattle_Move_121 < PokeBattle_Move
  def pbGetAttackStats(user, target)
    if specialMove?
      return target.spatk, target.stages[:SPECIAL_ATTACK] + 6
    end
    return target.attack, target.stages[:ATTACK] + 6
  end
end

#===============================================================================
# Target's Defense is used instead of its Special Defense for this move's
# calculations. (Psyshock, Psystrike, Secret Sword)
#===============================================================================
class PokeBattle_Move_122 < PokeBattle_Move
  def pbGetDefenseStats(user, target)
    return target.defense, target.stages[:DEFENSE] + 6
  end
end

#===============================================================================
# Only damages Pokémon that share a type with the user. (Synchronoise)
#===============================================================================
class PokeBattle_Move_123 < PokeBattle_Move
  def pbFailsAgainstTarget?(user, target)
    userTypes = user.pbTypes(true)
    targetTypes = target.pbTypes(true)
    sharesType = false
    userTypes.each do |t|
      next if !targetTypes.include?(t)
      sharesType = true
      break
    end
    if !sharesType
      @battle.pbDisplay(_INTL("{1} is unaffected!", target.pbThis))
      return true
    end
    return false
  end
end

#===============================================================================
# For 5 rounds, swaps all battlers' base Defense with base Special Defense.
# (Wonder Room)
#===============================================================================
class PokeBattle_Move_124 < PokeBattle_Move
  def pbEffectGeneral(user)
    if @battle.field.effects[PBEffects::WonderRoom] > 0
      @battle.field.effects[PBEffects::WonderRoom] = 0
      @battle.pbDisplay(_INTL("Wonder Room wore off, and the Defense and Sp. Def stats returned to normal!"))
    else
      @battle.applyEffect(user, @battle.field, :WonderRoom, 5)
      @battle.pbDisplay(_INTL("It created a bizarre area in which the Defense and Sp. Def stats are swapped!"))
    end
  end

  def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    return if @battle.field.effects[PBEffects::WonderRoom] > 0 # No animation
    super
  end
end

#===============================================================================
# Fails unless user has already used all other moves it knows. (Last Resort)
#===============================================================================
class PokeBattle_Move_125 < PokeBattle_Move
  def pbFailsAgainstTarget?(user, target)
    hasThisMove = false; hasOtherMoves = false; hasUnusedMoves = false
    user.eachMove do |m|
      hasThisMove = true if m.id == @id
      hasOtherMoves = true if m.id != @id
      hasUnusedMoves = true if m.id != @id && !user.movesUsed.include?(m.id)
    end
    if !hasThisMove || !hasOtherMoves || hasUnusedMoves
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end
end

#===============================================================================
# NOTE: Shadow moves use function codes 126-132 inclusive.
#===============================================================================

#===============================================================================
# Does absolutely nothing. (Hold Hands)
#===============================================================================
class PokeBattle_Move_133 < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbMoveFailed?(user, targets)
    hasAlly = false
    user.eachAlly do |_b|
      hasAlly = true
      break
    end
    if !hasAlly
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end
end

#===============================================================================
# Does absolutely nothing. Shows a special message. (Celebrate)
#===============================================================================
class PokeBattle_Move_134 < PokeBattle_Move
  def pbEffectGeneral(user)
    if @battle.wildBattle? && user.opposes?
      @battle.pbDisplay(_INTL("Congratulations from {1}!", user.pbThis(true)))
    else
      @battle.pbDisplay(_INTL("Congratulations, {1}!", @battle.pbGetOwnerName(user.index)))
    end
  end
end

#===============================================================================
# Freezes the target. Effectiveness against Water-type is 2x. (Freeze-Dry)
#===============================================================================
class PokeBattle_Move_135 < PokeBattle_FreezeMove
  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::SUPER_EFFECTIVE_ONE if defType == :WATER
    return super
  end
end

#===============================================================================
# Increases the user's Defense by 2 stages. (Diamond Storm)
#===============================================================================
class PokeBattle_Move_136 < PokeBattle_Move_02F
  # NOTE: In Gen 6, this move increased the user's Defense by 1 stage for each
  #       target it hit. This effect changed in Gen 7 and is now identical to
  #       function code 02F.
end

#===============================================================================
# Increases the user's and its ally's Defense and Special Defense by 1 stage
# each, if they have Plus or Minus. (Magnetic Flux)
#===============================================================================
# NOTE: In Gen 5, this move should have a target of UserSide, while in Gen 6+ it
#       should have a target of UserAndAllies. This is because, in Gen 5, this
#       move shouldn't call def pbSuccessCheckAgainstTarget for each Pokémon
#       currently in battle that will be affected by this move (i.e. allies
#       aren't protected by their substitute/ability/etc., but they are in Gen
#       6+). We achieve this by not targeting any battlers in Gen 5, since
#       pbSuccessCheckAgainstTarget is only called for targeted battlers.
class PokeBattle_Move_137 < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbMoveFailed?(user, targets)
    @validTargets = []
    @battle.eachSameSideBattler(user) do |b|
      next if !b.hasActiveAbility?([:MINUS, :PLUS])
      next if !b.pbCanRaiseStatStage?(:DEFENSE, user, self) &&
        !b.pbCanRaiseStatStage?(:SPECIAL_DEFENSE, user, self)
      @validTargets.push(b)
    end
    if @validTargets.length == 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbFailsAgainstTarget?(user, target)
    return false if @validTargets.any? { |b| b.index == target.index }
    return true if !target.hasActiveAbility?([:MINUS, :PLUS])
    @battle.pbDisplay(_INTL("{1}'s stats can't be raised further!", target.pbThis))
    return true
  end

  def pbEffectAgainstTarget(user, target)
    showAnim = true
    if target.pbCanRaiseStatStage?(:DEFENSE, user, self)
      if target.pbRaiseStatStage(:DEFENSE, 1, user, showAnim)
        showAnim = false
      end
    end
    if target.pbCanRaiseStatStage?(:SPECIAL_DEFENSE, user, self)
      target.pbRaiseStatStage(:SPECIAL_DEFENSE, 1, user, showAnim)
    end
  end

  def pbEffectGeneral(user)
    return if pbTarget(user) != :UserSide
    @validTargets.each { |b| pbEffectAgainstTarget(user, b) }
  end
end

#===============================================================================
# Increases target's Special Defense by 1 stage. (Aromatic Mist)
#===============================================================================
class PokeBattle_Move_138 < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbFailsAgainstTarget?(user, target)
    return true if !target.pbCanRaiseStatStage?(:SPECIAL_DEFENSE, user, self, true)
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.pbRaiseStatStage(:SPECIAL_DEFENSE, 1, user)
  end
end

#===============================================================================
# Decreases the target's Attack by 1 stage. Always hits. (Play Nice)
#===============================================================================
class PokeBattle_Move_139 < PokeBattle_TargetStatDownMove
  def ignoresSubstitute?(user)
    ; return true;
  end

  def initialize(battle, move)
    super
    @statDown = [:ATTACK, 1]
  end

  def pbAccuracyCheck(user, target)
    return false if target.isCommander?
    return true;
  end
end

#===============================================================================
# Decreases the target's Attack and Special Attack by 1 stage each. Always hits.
# (Noble Roar)
#===============================================================================
class PokeBattle_Move_13A < PokeBattle_TargetMultiStatDownMove
  def ignoresSubstitute?(user)
    ; return true;
  end

  def initialize(battle, move)
    super
    @statDown = [:ATTACK, 1, :SPECIAL_ATTACK, 1]
  end

  def pbAccuracyCheck(user, target)
    return false if target.isCommander?
    return true
  end
end

#===============================================================================
# Decreases the user's Defense by 1 stage. Always hits. Ends target's
# protections immediately. (Hyperspace Fury)
#===============================================================================
class PokeBattle_Move_13B < PokeBattle_StatDownMove
  def ignoresSubstitute?(user)
    ; return true;
  end

  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 1]
  end

  # def pbMoveFailed?(user, targets)
  #   if !user.isSpecies?(:HOOPA)
  #     @battle.pbDisplay(_INTL("But {1} can't use the move!", user.pbThis(true)))
  #     return true
  #   elsif user.form != 1
  #     @battle.pbDisplay(_INTL("But {1} can't use it the way it is now!", user.pbThis(true)))
  #     return true
  #   end
  #   return false
  # end

  def pbAccuracyCheck(user, target)
    return false if target.isCommander?
    return true
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::BanefulBunker] = false
    target.effects[PBEffects::KingsShield] = false
    target.effects[PBEffects::Protect] = false
    target.effects[PBEffects::SpikyShield] = false
    target.pbOwnSide.effects[PBEffects::CraftyShield] = false
    target.pbOwnSide.effects[PBEffects::MatBlock] = false
    target.pbOwnSide.effects[PBEffects::QuickGuard] = false
    target.pbOwnSide.effects[PBEffects::WideGuard] = false
    target.effects[PBEffects::BurningBulwark] = false
    target.effects[PBEffects::Obstruct]          = false
    target.effects[PBEffects::ShieldAndCounter] = false
  end
end

#===============================================================================
# Decreases the target's Special Attack by 1 stage. Always hits. (Confide)
#===============================================================================
class PokeBattle_Move_13C < PokeBattle_TargetStatDownMove
  def ignoresSubstitute?(user)
    ; return true;
  end

  def initialize(battle, move)
    super
    @statDown = [:SPECIAL_ATTACK, 1]
  end

  def pbAccuracyCheck(user, target)
    return false if target.isCommander?
    return true
  end
end

#===============================================================================
# Decreases the target's Special Attack by 2 stages. (Eerie Impulse)
#===============================================================================
class PokeBattle_Move_13D < PokeBattle_TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:SPECIAL_ATTACK, 2]
  end
end

#===============================================================================
# Increases the Attack and Special Attack of all Grass-type Pokémon in battle by
# 1 stage each. Doesn't affect airborne Pokémon. (Rototiller)
#===============================================================================
class PokeBattle_Move_13E < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    @validTargets = []
    @battle.eachBattler do |b|
      next if !b.pbHasType?(:GRASS)
      next if b.airborne? || b.semiInvulnerable?
      next if !b.pbCanRaiseStatStage?(:ATTACK, user, self) &&
        !b.pbCanRaiseStatStage?(:SPECIAL_ATTACK, user, self)
      @validTargets.push(b.index)
    end
    if @validTargets.length == 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbFailsAgainstTarget?(user, target)
    return false if @validTargets.include?(target.index)
    return true if !target.pbHasType?(:GRASS)
    return true if target.airborne? || target.semiInvulnerable?
    @battle.pbDisplay(_INTL("{1}'s stats can't be raised further!", target.pbThis))
    return true
  end

  def pbEffectAgainstTarget(user, target)
    showAnim = true
    if target.pbCanRaiseStatStage?(:ATTACK, user, self)
      if target.pbRaiseStatStage(:ATTACK, 1, user, showAnim)
        showAnim = false
      end
    end
    if target.pbCanRaiseStatStage?(:SPECIAL_ATTACK, user, self)
      target.pbRaiseStatStage(:SPECIAL_ATTACK, 1, user, showAnim)
    end
  end
end

#===============================================================================
# Increases the Defense of all Grass-type Pokémon on the field by 1 stage each.
# (Flower Shield)
#===============================================================================
class PokeBattle_Move_13F < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    @validTargets = []
    @battle.eachBattler do |b|
      next if !b.pbHasType?(:GRASS)
      next if b.semiInvulnerable?
      next if !b.pbCanRaiseStatStage?(:DEFENSE, user, self)
      @validTargets.push(b.index)
    end
    if @validTargets.length == 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbFailsAgainstTarget?(user, target)
    return false if @validTargets.include?(target.index)
    return true if !target.pbHasType?(:GRASS) || target.semiInvulnerable?
    return !target.pbCanRaiseStatStage?(:DEFENSE, user, self, true)
  end

  def pbEffectAgainstTarget(user, target)
    target.pbRaiseStatStage(:DEFENSE, 1, user)
  end
end

#===============================================================================
# Decreases the Attack, Special Attack and Speed of all poisoned targets by 1
# stage each. (Venom Drench)
#===============================================================================
class PokeBattle_Move_140 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    @validTargets = []
    targets.each do |b|
      next if !b || b.fainted?
      next if !b.poisoned?
      next if !b.pbCanLowerStatStage?(:ATTACK, user, self) &&
        !b.pbCanLowerStatStage?(:SPECIAL_ATTACK, user, self) &&
        !b.pbCanLowerStatStage?(:SPEED, user, self)
      @validTargets.push(b.index)
    end
    if @validTargets.length == 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    return if !@validTargets.include?(target.index)
    showAnim = true
    [:ATTACK, :SPECIAL_ATTACK, :SPEED].each do |s|
      next if !target.pbCanLowerStatStage?(s, user, self)
      if target.pbLowerStatStage(s, 1, user, showAnim)
        showAnim = false
      end
    end
  end
end

#===============================================================================
# Reverses all stat changes of the target. (Topsy-Turvy)
#===============================================================================
class PokeBattle_Move_141 < PokeBattle_Move
  def pbFailsAgainstTarget?(user, target)
    failed = true
    GameData::Stat.each_battle do |s|
      next if target.stages[s.id] == 0
      failed = false
      break
    end
    if failed
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    GameData::Stat.each_battle { |s| target.stages[s.id] *= -1 }
    @battle.pbDisplay(_INTL("{1}'s stats were reversed!", target.pbThis))
  end
end

#===============================================================================
# Gives target the Ghost type. (Trick-or-Treat)
#===============================================================================
class PokeBattle_Move_142 < PokeBattle_Move
  def pbFailsAgainstTarget?(user, target)
    if !GameData::Type.exists?(:GHOST) || target.pbHasType?(:GHOST) || !target.canChangeType?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::Type3] = :GHOST
    typeName = GameData::Type.get(:GHOST).name
    @battle.pbDisplay(_INTL("{1} transformed into the {2} type!", target.pbThis, typeName))
  end
end

#===============================================================================
# Gives target the Grass type. (Forest's Curse)
#===============================================================================
class PokeBattle_Move_143 < PokeBattle_Move
  def pbFailsAgainstTarget?(user, target)
    if !GameData::Type.exists?(:GRASS) || target.pbHasType?(:GRASS) || !target.canChangeType?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::Type3] = :GRASS
    typeName = GameData::Type.get(:GRASS).name
    @battle.pbDisplay(_INTL("{1} transformed into the {2} type!", target.pbThis, typeName))
  end
end

#===============================================================================
# Type effectiveness is multiplied by the Flying-type's effectiveness against
# the target. Does double damage and has perfect accuracy if the target is
# Minimized. (Flying Press)
#===============================================================================
class PokeBattle_Move_144 < PokeBattle_Move
  def tramplesMinimize?(param = 1)
    return true if param == 1 # Perfect accuracy
    return true if param == 2 # Double damage
    return super
  end

  def pbCalcTypeModSingle(moveType, defType, user, target)
    ret = super
    if GameData::Type.exists?(:FLYING)
      flyingEff = Effectiveness.calculate_one(:FLYING, defType)
      ret *= flyingEff.to_f / Effectiveness::NORMAL_EFFECTIVE_ONE
    end
    return ret
  end
end

#===============================================================================
# Target's moves become Electric-type for the rest of the round. (Electrify)
#===============================================================================
class PokeBattle_Move_145 < PokeBattle_Move
  def pbFailsAgainstTarget?(user, target)
    if target.effects[PBEffects::Electrify]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return true if pbMoveFailedTargetAlreadyMoved?(target)
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::Electrify] = true
    @battle.pbDisplay(_INTL("{1}'s moves have been electrified!", target.pbThis))
  end
end

#===============================================================================
# All Normal-type moves become Electric-type for the rest of the round.
# (Ion Deluge, Plasma Fists)
#===============================================================================
class PokeBattle_Move_146 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    return false if damagingMove?
    if @battle.field.effects[PBEffects::IonDeluge]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return true if pbMoveFailedLastInRound?(user)
    return false
  end

  def pbEffectGeneral(user)
    return if @battle.field.effects[PBEffects::IonDeluge]
    @battle.field.effects[PBEffects::IonDeluge] = true
    @battle.pbDisplay(_INTL("A deluge of ions showers the battlefield!"))
  end
end

#===============================================================================
# Always hits. Ends target's protections immediately. (Hyperspace Hole)
#===============================================================================
class PokeBattle_Move_147 < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbAccuracyCheck(user, target)
    return false if target.isCommander?
    return true
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::BanefulBunker] = false
    target.effects[PBEffects::KingsShield] = false
    target.effects[PBEffects::Protect] = false
    target.effects[PBEffects::SpikyShield] = false
    target.pbOwnSide.effects[PBEffects::CraftyShield] = false
    target.pbOwnSide.effects[PBEffects::MatBlock] = false
    target.pbOwnSide.effects[PBEffects::QuickGuard] = false
    target.pbOwnSide.effects[PBEffects::WideGuard] = false
    target.effects[PBEffects::BurningBulwark] = false
    target.effects[PBEffects::Obstruct]          = false
    target.effects[PBEffects::ShieldAndCounter] = false
  end
end

#===============================================================================
# Powders the foe. This round, if it uses a Fire move, it loses 1/4 of its max
# HP instead. (Powder)
#===============================================================================
class PokeBattle_Move_148 < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbFailsAgainstTarget?(user, target)
    if target.effects[PBEffects::Powder]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::Powder] = true
    @battle.pbDisplay(_INTL("{1} is covered in powder!", user.pbThis))
  end
end

#===============================================================================
# This round, the user's side is unaffected by damaging moves. (Mat Block)
#===============================================================================
class PokeBattle_Move_149 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if user.turnCount > 1
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return true if pbMoveFailedLastInRound?(user)
    return false
  end

  def pbEffectGeneral(user)
    user.pbOwnSide.effects[PBEffects::MatBlock] = true
    @battle.pbDisplay(_INTL("{1} intends to flip up a mat and block incoming attacks!", user.pbThis))
  end
end

#===============================================================================
# User's side is protected against status moves this round. (Crafty Shield)
#===============================================================================
class PokeBattle_Move_14A < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if user.pbOwnSide.effects[PBEffects::CraftyShield]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return true if pbMoveFailedLastInRound?(user)
    return false
  end

  def pbEffectGeneral(user)
    user.pbOwnSide.effects[PBEffects::CraftyShield] = true
    @battle.pbDisplay(_INTL("Crafty Shield protected {1}!", user.pbTeam(true)))
  end
end

#===============================================================================
# User is protected against damaging moves this round. Decreases the Attack of
# the user of a stopped contact move by 2 stages. (King's Shield)
#===============================================================================
class PokeBattle_Move_14B < PokeBattle_ProtectMove
  def initialize(battle, move)
    super
    @effect = PBEffects::KingsShield
  end
end

#===============================================================================
# User is protected against moves that target it this round. Damages the user of
# a stopped contact move by 1/8 of its max HP. (Spiky Shield)
#===============================================================================
class PokeBattle_Move_14C < PokeBattle_ProtectMove
  def initialize(battle, move)
    super
    @effect = PBEffects::SpikyShield
  end
end

#===============================================================================
# Two turn attack. Skips first turn, attacks second turn. (Phantom Force)
# Is invulnerable during use. Ends target's protections upon hit.
#===============================================================================
class PokeBattle_Move_14D < PokeBattle_Move_0CD
  # NOTE: This move is identical to function code 0CD (Shadow Force).
end

#===============================================================================
# Two turn attack. Skips first turn, and increases the user's Special Attack,
# Special Defense and Speed by 2 stages each in the second turn. (Geomancy)
#===============================================================================
class PokeBattle_Move_14E < PokeBattle_TwoTurnMove
  def pbMoveFailed?(user, targets)
    return false if user.effects[PBEffects::TwoTurnAttack] # Charging turn
    if !user.pbCanRaiseStatStage?(:SPECIAL_ATTACK, user, self) &&
      !user.pbCanRaiseStatStage?(:SPECIAL_DEFENSE, user, self) &&
      !user.pbCanRaiseStatStage?(:SPEED, user, self)
      @battle.pbDisplay(_INTL("{1}'s stats won't go any higher!", user.pbThis))
      return true
    end
    return false
  end

  def pbChargingTurnMessage(user, targets)
    @battle.pbDisplay(_INTL("{1} is absorbing power!", user.pbThis))
  end

  def pbEffectGeneral(user)
    return if !@damagingTurn
    showAnim = true
    [:SPECIAL_ATTACK, :SPECIAL_DEFENSE, :SPEED].each do |s|
      next if !user.pbCanRaiseStatStage?(s, user, self)
      if user.pbRaiseStatStage(s, 2, user, showAnim)
        showAnim = false
      end
    end
  end
end

#===============================================================================
# User gains 3/4 the HP it inflicts as damage. (Draining Kiss, Oblivion Wing)
#===============================================================================
class PokeBattle_Move_14F < PokeBattle_Move
  def healingMove?
    return true;
  end

  def pbEffectAgainstTarget(user, target)
    return if target.damageState.hpLost <= 0
    hpGain = (target.damageState.hpLost * 0.75).round
    user.pbRecoverHPFromDrain(hpGain, target)
  end
end

#===============================================================================
# If this move KO's the target, increases the user's Attack by 3 stages.
# (Fell Stinger)
#===============================================================================
class PokeBattle_Move_150 < PokeBattle_Move
  def pbEffectAfterAllHits(user, target)
    return if !target.damageState.fainted
    return if !user.pbCanRaiseStatStage?(:ATTACK, user, self)
    user.pbRaiseStatStage(:ATTACK, 3, user)
  end
end

#===============================================================================
# Decreases the target's Attack and Special Attack by 1 stage each. Then, user
# switches out. Ignores trapping moves. (Parting Shot)
#===============================================================================
class PokeBattle_Move_151 < PokeBattle_TargetMultiStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:ATTACK, 1, :SPECIAL_ATTACK, 1]
  end

  def pbEndOfMoveUsageEffect(user, targets, numHits, switchedBattlers)
    switcher = user
    targets.each do |b|
      next if switchedBattlers.include?(b.index)
      switcher = b if b.effects[PBEffects::MagicCoat] || b.effects[PBEffects::MagicBounce]
    end
    return if switcher.fainted? || numHits == 0
    return if !@battle.pbCanChooseNonActive?(switcher.index)
    @battle.pbDisplay(_INTL("{1} went back to {2}!", switcher.pbThis,
                            @battle.pbGetOwnerName(switcher.index)))
    @battle.pbPursuit(switcher.index)
    return if switcher.fainted?
    newPkmn = @battle.pbGetReplacementPokemonIndex(switcher.index) # Owner chooses
    return if newPkmn < 0
    @battle.pbRecallAndReplace(switcher.index, newPkmn)
    @battle.pbClearChoice(switcher.index) # Replacement Pokémon does nothing this round
    @battle.moldBreaker = false if switcher.index == user.index
    switchedBattlers.push(switcher.index)
    switcher.pbEffectsOnSwitchIn(true)
  end
end

#===============================================================================
# No Pokémon can switch out or flee until the end of the next round, as long as
# the user remains active. (Fairy Lock)
#===============================================================================
class PokeBattle_Move_152 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if @battle.field.effects[PBEffects::FairyLock] > 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    @battle.applyEffect(user, user.pbOwnSide, :FairyLock, 2)
    @battle.pbDisplay(_INTL("No one will be able to run away during the next turn!"))
  end
end

#===============================================================================
# Entry hazard. Lays stealth rocks on the opposing side. (Sticky Web)
#===============================================================================
class PokeBattle_Move_153 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if user.pbOpposingSide.effects[PBEffects::StickyWeb]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    user.pbOpposingSide.effects[PBEffects::StickyWeb] = true
    @battle.pbDisplay(_INTL("A sticky web has been laid out beneath {1}'s feet!",
                            user.pbOpposingTeam(true)))
  end
end

#===============================================================================
# For 5 rounds, creates an electric terrain which boosts Electric-type moves and
# prevents Pokémon from falling asleep. Affects non-airborne Pokémon only.
# (Electric Terrain)
#===============================================================================
class PokeBattle_Move_154 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if @battle.field.terrain == :Electric
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    @battle.pbStartTerrain(user, :Electric)
  end
end

#===============================================================================
# For 5 rounds, creates a grassy terrain which boosts Grass-type moves and heals
# Pokémon at the end of each round. Affects non-airborne Pokémon only.
# (Grassy Terrain)
#===============================================================================
class PokeBattle_Move_155 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if @battle.field.terrain == :Grassy
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    @battle.pbStartTerrain(user, :Grassy)
  end
end

#===============================================================================
# For 5 rounds, creates a misty terrain which weakens Dragon-type moves and
# protects Pokémon from status problems. Affects non-airborne Pokémon only.
# (Misty Terrain)
#===============================================================================
class PokeBattle_Move_156 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if @battle.field.terrain == :Misty
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    @battle.pbStartTerrain(user, :Misty)
  end
end

#===============================================================================
# Doubles the prize money the player gets after winning the battle. (Happy Hour)
#===============================================================================
class PokeBattle_Move_157 < PokeBattle_Move
  def pbEffectGeneral(user)
    @battle.field.effects[PBEffects::HappyHour] = true if !user.opposes?
    @battle.pbDisplay(_INTL("Everyone is caught up in the happy atmosphere!"))
  end
end

#===============================================================================
# Fails unless user has consumed a berry at some point. (Belch)
#===============================================================================
class PokeBattle_Move_158 < PokeBattle_Move
  def pbCanChooseMove?(user, commandPhase, showMessages)
    if !user.belched?
      if showMessages
        msg = _INTL("{1} hasn't eaten any held berry, so it can't possibly belch!", user.pbThis)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    return true
  end

  def pbMoveFailed?(user, targets)
    if !user.belched?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end
end

#===============================================================================
# Poisons the target and decreases its Speed by 1 stage. (Toxic Thread)
#===============================================================================
class PokeBattle_Move_159 < PokeBattle_Move
  def pbFailsAgainstTarget?(user, target)
    if !target.pbCanPoison?(user, false, self) &&
      !target.pbCanLowerStatStage?(:SPEED, user, self)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.pbPoison(user) if target.pbCanPoison?(user, false, self)
    if target.pbCanLowerStatStage?(:SPEED, user, self)
      target.pbLowerStatStage(:SPEED, 2, user)
    end
  end
end

#===============================================================================
# Cures the target's burn. (Sparkling Aria)
#===============================================================================
class PokeBattle_Move_15A < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    return if target.fainted? || target.damageState.substitute
    return if target.status != :BURN
    target.pbCureStatus
  end
end

#===============================================================================
# Cures the target's permanent status problems. Heals user by 1/2 of its max HP.
# (Purify)
#===============================================================================
class PokeBattle_Move_15B < PokeBattle_HealingMove
  def pbFailsAgainstTarget?(user, target)
    if target.status == :NONE
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbHealAmount(user)
    return (user.totalhp / 2.0).round
  end

  def pbEffectAgainstTarget(user, target)
    target.pbCureStatus
    super
  end
end

#===============================================================================
# Increases the user's and its ally's Attack and Special Attack by 1 stage each,
# if they have Plus or Minus. (Gear Up)
#===============================================================================
# NOTE: In Gen 5, this move should have a target of UserSide, while in Gen 6+ it
#       should have a target of UserAndAllies. This is because, in Gen 5, this
#       move shouldn't call def pbSuccessCheckAgainstTarget for each Pokémon
#       currently in battle that will be affected by this move (i.e. allies
#       aren't protected by their substitute/ability/etc., but they are in Gen
#       6+). We achieve this by not targeting any battlers in Gen 5, since
#       pbSuccessCheckAgainstTarget is only called for targeted battlers.
class PokeBattle_Move_15C < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbMoveFailed?(user, targets)
    @validTargets = []
    @battle.eachSameSideBattler(user) do |b|
      next if !b.hasActiveAbility?([:MINUS, :PLUS])
      next if !b.pbCanRaiseStatStage?(:ATTACK, user, self) &&
        !b.pbCanRaiseStatStage?(:SPECIAL_ATTACK, user, self)
      @validTargets.push(b)
    end
    if @validTargets.length == 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbFailsAgainstTarget?(user, target)
    return false if @validTargets.any? { |b| b.index == target.index }
    return true if !target.hasActiveAbility?([:MINUS, :PLUS])
    @battle.pbDisplay(_INTL("{1}'s stats can't be raised further!", target.pbThis))
    return true
  end

  def pbEffectAgainstTarget(user, target)
    showAnim = true
    if target.pbCanRaiseStatStage?(:ATTACK, user, self)
      if target.pbRaiseStatStage(:ATTACK, 1, user, showAnim)
        showAnim = false
      end
    end
    if target.pbCanRaiseStatStage?(:SPECIAL_ATTACK, user, self)
      target.pbRaiseStatStage(:SPECIAL_ATTACK, 1, user, showAnim)
    end
  end

  def pbEffectGeneral(user)
    return if pbTarget(user) != :UserSide
    @validTargets.each { |b| pbEffectAgainstTarget(user, b) }
  end
end

#===============================================================================
# User gains stat stages equal to each of the target's positive stat stages,
# and target's positive stat stages become 0, before damage calculation.
# (Spectral Thief)
#===============================================================================
class PokeBattle_Move_15D < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbCalcDamage(user, target, numTargets = 1)
    if target.hasRaisedStatStages?
      pbShowAnimation(@id, user, target, 1) # Stat stage-draining animation
      @battle.pbDisplay(_INTL("{1} stole the target's boosted stats!", user.pbThis))
      showAnim = true
      GameData::Stat.each_battle do |s|
        next if target.stages[s.id] <= 0
        if user.pbCanRaiseStatStage?(s.id, user, self)
          if user.pbRaiseStatStage(s.id, target.stages[s.id], user, showAnim)
            showAnim = false
          end
        end
        target.stages[s.id] = 0
      end
    end
    super
  end
end

#===============================================================================
# Until the end of the next round, the user's moves will always be critical hits.
# (Laser Focus)
#===============================================================================
class PokeBattle_Move_15E < PokeBattle_Move
  def pbEffectGeneral(user)
    user.effects[PBEffects::LaserFocus] = 2
    @battle.pbDisplay(_INTL("{1} concentrated intensely!", user.pbThis))
  end
end

#===============================================================================
# Decreases the user's Defense by 1 stage. (Clanging Scales)
#===============================================================================
class PokeBattle_Move_15F < PokeBattle_StatDownMove
  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 1]
  end
end

#===============================================================================
# Decreases the target's Attack by 1 stage. Heals user by an amount equal to the
# target's Attack stat (after applying stat stages, before this move decreases
# it). (Strength Sap)
#===============================================================================
class PokeBattle_Move_160 < PokeBattle_Move
  def healingMove?
    return true;
  end

  def pbFailsAgainstTarget?(user, target)
    # NOTE: The official games appear to just check whether the target's Attack
    #       stat stage is -6 and fail if so, but I've added the "fail if target
    #       has Contrary and is at +6" check too for symmetry. This move still
    #       works even if the stat stage cannot be changed due to an ability or
    #       other effect.
    if !@battle.moldBreaker && target.hasActiveAbility?([:CONTRARY, :CONTRARYPLUS]) &&
      target.statStageAtMax?(:ATTACK)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    elsif target.statStageAtMin?(:ATTACK)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    # Calculate target's effective attack value
    stageMul = [2, 2, 2, 2, 2, 2, 2, 3, 4, 5, 6, 7, 8]
    stageDiv = [8, 7, 6, 5, 4, 3, 2, 2, 2, 2, 2, 2, 2]
    atk = target.attack
    atkStage = target.stages[:ATTACK] + 6
    healAmt = (atk.to_f * stageMul[atkStage] / stageDiv[atkStage]).floor
    # Reduce target's Attack stat
    if target.pbCanLowerStatStage?(:ATTACK, user, self)
      target.pbLowerStatStage(:ATTACK, 1, user)
    end
    # Heal user
    if target.hasActiveAbility?([:LIQUIDOOZE, :LIQUIDDEATH])
      @battle.pbShowAbilitySplash(target)
      user.pbReduceHP(healAmt)
      @battle.pbDisplay(_INTL("{1} sucked up the liquid ooze!", user.pbThis))
      @battle.pbHideAbilitySplash(target)
      user.pbItemHPHealCheck
    elsif user.canHeal?
      healAmt = (healAmt * 1.3).floor if user.hasActiveItem?(:BIGROOT)
      user.pbRecoverHP(healAmt)
      @battle.pbDisplay(_INTL("{1}'s HP was restored.", user.pbThis))
    end
  end
end

#===============================================================================
# User and target swap their Speed stats (not their stat stages). (Speed Swap)
#===============================================================================
class PokeBattle_Move_161 < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbEffectAgainstTarget(user, target)
    user.speed, target.speed = target.speed, user.speed
    @battle.pbDisplay(_INTL("{1} switched Speed with its target!", user.pbThis))
  end
end

#===============================================================================
# User loses their Fire type. Fails if user is not Fire-type. (Burn Up)
#===============================================================================
class PokeBattle_Move_162 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if !user.pbHasType?(:FIRE)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAfterAllHits(user, target)
    if !user.effects[PBEffects::BurnUp]
      user.effects[PBEffects::BurnUp] = true
      @battle.pbDisplay(_INTL("{1} burned itself out!", user.pbThis))
    end
  end
end

#===============================================================================
# Ignores all abilities that alter this move's success or damage.
# (Moongeist Beam, Sunsteel Strike)
#===============================================================================
class PokeBattle_Move_163 < PokeBattle_Move
  def pbChangeUsageCounters(user, specialUsage)
    super
    @battle.moldBreaker = true if !specialUsage
  end
end

#===============================================================================
# Ignores all abilities that alter this move's success or damage. This move is
# physical if user's Attack is higher than its Special Attack (after applying
# stat stages), and special otherwise. (Photon Geyser)
#===============================================================================
class PokeBattle_Move_164 < PokeBattle_Move_163
  def initialize(battle, move)
    super
    @calcCategory = 1
  end

  def physicalMove?(thisType = nil)
    ; return (@calcCategory == 0);
  end

  def specialMove?(thisType = nil)
    ; return (@calcCategory == 1);
  end

  def pbOnStartUse(user, targets)
    echoln _INTL("type1={1}",user.type1)
    echoln _INTL("type2={1}",user.type2)

    # Calculate user's effective attacking value
    stageMul = [2, 2, 2, 2, 2, 2, 2, 3, 4, 5, 6, 7, 8]
    stageDiv = [8, 7, 6, 5, 4, 3, 2, 2, 2, 2, 2, 2, 2]
    atk = user.attack
    atkStage = user.stages[:ATTACK] + 6
    realAtk = (atk.to_f * stageMul[atkStage] / stageDiv[atkStage]).floor
    spAtk = user.spatk
    spAtkStage = user.stages[:SPECIAL_ATTACK] + 6
    realSpAtk = (spAtk.to_f * stageMul[spAtkStage] / stageDiv[spAtkStage]).floor
    # Determine move's category
    @calcCategory = (realAtk > realSpAtk) ? 0 : 1

    # if user.hasActiveItem?(:NECROZIUM) && (user.isFusionOf(:NECROZMA) && !user.pokemon.spriteform_body && !user.pokemon.spriteform_head)
    #   # user.type2 = :DRAGON if user.pokemon.hasBodyOf?(:NECROZMA)
    #   # user.attack*=1.3
    #   # user.spatk*=1.3
    #   # user.defense*=0.5
    #   # user.spdef*=0.5
    #   # user.speed*=1.5

    #   user.changeFormSpecies(:NECROZMA,:U_NECROZMA,"UltraBurst2")
    #   #user.changeForm(1,:NECROZMA)
    # end
  end
end

#change back at the end of battle
Events.onEndBattle += proc { |_sender,_e|
  $Trainer.party.each do |pokemon|
    # pokemon.changeFormSpecies(:U_NECROZMA,:NECROZMA) if pokemon.isFusionOf(:U_NECROZMA)
    if !pokemon.originalform.nil?
      level = pokemon.level
      pokemon.species = pokemon.originalform
      pokemon.ability = pokemon.originalability
      pokemon.level = level
      pokemon.tera = nil
      pokemon.unteraTypes = []
      pokemon.calc_stats
    end
    pokemon.dynamax = nil
    pokemon.moves.each_with_index do |move, i|
      case move.id
      when :GREATROULETTE, :GREATERROULETTE, :GREATESTROULETTE
        newmove = :ROULETTE
      when :ZEKROMKICK
        newmove = :FUSIONBOLT
      when :RESHIRAMBEAM
        newmove = :FUSIONFLARE
      when :NIHILGEYSER
        newmove = :PHOTONGEYSER
      when :NIHILGEYSERPLUS
        newmove = :PHOTONGEYSERPLUS
      else
        next
      end
      newmove = Pokemon::Move.new(newmove)
      pp = move.pp
      newmove.pp = pp
      pokemon.moves[i] = newmove
    end
  end
}

#===============================================================================
# Negates the target's ability while it remains on the field, if it has already
# performed its action this round. (Core Enforcer)
#===============================================================================
class PokeBattle_Move_165 < PokeBattle_Move
  def pbEffectAgainstTarget(user, target)
    return if target.damageState.substitute || target.effects[PBEffects::GastroAcid]
    return if target.unstoppableAbility?
    return if @battle.choices[target.index][0] != :UseItem &&
      !((@battle.choices[target.index][0] == :UseMove ||
        @battle.choices[target.index][0] == :Shift) && target.movedThisRound?)
    target.effects[PBEffects::GastroAcid] = true
    target.effects[PBEffects::Truant] = false
    @battle.pbDisplay(_INTL("{1}'s Ability was suppressed!", target.pbThis))
    target.pbOnAbilityChanged(target.ability)
  end
end

#===============================================================================
# Power is doubled if the user's last move failed. (Stomping Tantrum)
#===============================================================================
class PokeBattle_Move_166 < PokeBattle_Move
  def pbBaseDamage(baseDmg, user, target)
    baseDmg *= 2 if user.lastRoundMoveFailed
    return baseDmg
  end
end

#===============================================================================
# For 5 rounds, lowers power of attacks against the user's side. Fails if
# weather is not hail. (Aurora Veil)
#===============================================================================
class PokeBattle_Move_167 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if @battle.pbWeather != :Hail && @battle.pbWeather != :Snow
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    if user.pbOwnSide.effects[PBEffects::AuroraVeil] > 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    @battle.applyEffect(user, user.pbOwnSide, :AuroraVeil, 5)
  end
end

#===============================================================================
# User is protected against moves with the "B" flag this round. If a Pokémon
# makes contact with the user while this effect applies, that Pokémon is
# poisoned. (Baneful Bunker)
#===============================================================================
class PokeBattle_Move_168 < PokeBattle_ProtectMove
  def initialize(battle, move)
    super
    @effect = PBEffects::BanefulBunker
  end
end

#===============================================================================
# This move's type is the same as the user's first type. (Revelation Dance)
#===============================================================================
class PokeBattle_Move_169 < PokeBattle_Move
  def pbBaseType(user)
    userTypes = user.pbTypes(true)
    return userTypes[0]
  end
end

#===============================================================================
# This round, target becomes the target of attacks that have single targets.
# (Spotlight)
#===============================================================================
class PokeBattle_Move_16A < PokeBattle_Move
  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::Spotlight] = 1
    target.eachAlly do |b|
      next if b.effects[PBEffects::Spotlight] < target.effects[PBEffects::Spotlight]
      target.effects[PBEffects::Spotlight] = b.effects[PBEffects::Spotlight] + 1
    end
    @battle.pbDisplay(_INTL("{1} became the center of attention!", target.pbThis))
  end
end

#===============================================================================
# The target uses its most recent move again. (Instruct)
#===============================================================================
class PokeBattle_Move_16B < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def initialize(battle, move)
    super
    @moveBlacklist = [
      "0D4", # Bide
      "14B", # King's Shield
      "16B", # Instruct (this move)
      # Struggle
      "002", # Struggle
      # Moves that affect the moveset
      "05C", # Mimic
      "05D", # Sketch
      "069", # Transform
      # Moves that call other moves
      "0AE", # Mirror Move
      "0AF", # Copycat
      "0B0", # Me First
      "0B3", # Nature Power
      "0B4", # Sleep Talk
      "0B5", # Assist
      "0B6", # Metronome
      # Moves that require a recharge turn
      "0C2", # Hyper Beam
      # Two-turn attacks
      "0C3", # Razor Wind
      "0C4", # Solar Beam, Solar Blade
      "0C5", # Freeze Shock
      "0C6", # Ice Burn
      "0C7", # Sky Attack
      "0C8", # Skull Bash
      "0C9", # Fly
      "0CA", # Dig
      "0CB", # Dive
      "0CC", # Bounce
      "0CD", # Shadow Force
      "0CE", # Sky Drop
      "12E", # Shadow Half
      "14D", # Phantom Force
      "14E", # Geomancy
      # Moves that start focussing at the start of the round
      "115", # Focus Punch
      "171", # Shell Trap
      "172" # Beak Blast
    ]
  end

  def pbFailsAgainstTarget?(user, target)
    if target.isDynamaxed?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    if !target.lastRegularMoveUsed || !target.pbHasMove?(target.lastRegularMoveUsed)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    if target.usingMultiTurnAttack?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    targetMove = @battle.choices[target.index][2]
    if targetMove && (targetMove.function == "115" || # Focus Punch
      targetMove.function == "171" || # Shell Trap
      targetMove.function == "172") # Beak Blast
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    if @moveBlacklist.include?(GameData::Move.get(target.lastRegularMoveUsed).function_code)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    idxMove = -1
    target.eachMoveWithIndex do |m, i|
      idxMove = i if m.id == target.lastRegularMoveUsed
    end
    if target.moves[idxMove].pp == 0 && target.moves[idxMove].total_pp > 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::Instruct] = true
  end
end

#===============================================================================
# Target cannot use sound-based moves for 2 more rounds. (Throat Chop)
#===============================================================================
class PokeBattle_Move_16C < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    return if target.fainted? || target.damageState.substitute
    @battle.pbDisplay(_INTL("The effects of {1} prevent {2} from using certain moves!",
                            @name, target.pbThis(true))) if target.effects[PBEffects::ThroatChop] == 0
    target.effects[PBEffects::ThroatChop] = 3
  end
end

#===============================================================================
# Heals user by 1/2 of its max HP, or 2/3 of its max HP in a sandstorm. (Shore Up)
#===============================================================================
class PokeBattle_Move_16D < PokeBattle_HealingMove
  def pbHealAmount(user)
    return (user.totalhp * 2 / 3.0).round if [:Sandstorm, :IntenseSand].include?(@battle.pbWeather)
    return (user.totalhp / 2.0).round
  end
end

#===============================================================================
# Heals target by 1/2 of its max HP, or 2/3 of its max HP in Grassy Terrain.
# (Floral Healing)
#===============================================================================
class PokeBattle_Move_16E < PokeBattle_Move
  def healingMove?
    return true;
  end

  def pbFailsAgainstTarget?(user, target)
    if target.hp == target.adjustedTotalhp
      @battle.pbDisplay(_INTL("{1}'s HP is full!", target.pbThis))
      return true
    elsif !target.canHeal?
      @battle.pbDisplay(_INTL("{1} is unaffected!", target.pbThis))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    hpGain = (target.totalhp / 2.0).round
    hpGain = (target.totalhp * 2 / 3.0).round if @battle.field.terrain == :Grassy
    target.pbRecoverHP(hpGain)
    @battle.pbDisplay(_INTL("{1}'s HP was restored.", target.pbThis))
  end
end

#===============================================================================
# Damages target if target is a foe, or heals target by 1/2 of its max HP if
# target is an ally. (Pollen Puff)
#===============================================================================
class PokeBattle_Move_16F < PokeBattle_Move
  def pbTarget(user)
    return GameData::Target.get(:NearFoe) if user.effects[PBEffects::HealBlock] > 0
    return super
  end

  def pbOnStartUse(user, targets)
    @healing = false
    @healing = !user.opposes?(targets[0]) if targets.length > 0
  end

  def pbFailsAgainstTarget?(user, target)
    return false if !@healing
    if (target.effects[PBEffects::Substitute] > 0 || target.effects[PBEffects::RedstoneCube] > 0) && !ignoresSubstitute?(user)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    if !target.canHeal?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbDamagingMove?
    return false if @healing
    return super
  end

  def pbEffectAgainstTarget(user, target)
    return if !@healing
    target.pbRecoverHP(target.totalhp / 2)
    @battle.pbDisplay(_INTL("{1}'s HP was restored.", target.pbThis))
  end

  def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    hitNum = 1 if @healing # Healing anim
    super
  end
end

#===============================================================================
# Damages user by 1/2 of its max HP, even if this move misses. (Mind Blown)
#===============================================================================
class PokeBattle_Move_170 < PokeBattle_Move
  def worksWithNoTargets?
    return true;
  end

  def pbSelfKO(user)
    return if !user.takesIndirectDamage?
    user.pbReduceHP((user.totalhp / 2.0).round, false)
    user.pbItemHPHealCheck
  end
end

#===============================================================================
# Fails if user has not been hit by an opponent's physical move this round.
# (Shell Trap)
#===============================================================================
class PokeBattle_Move_171 < PokeBattle_Move
  def pbDisplayChargeMessage(user)
    user.effects[PBEffects::ShellTrap] = true
    @battle.pbCommonAnimation("ShellTrap", user)
    @battle.pbDisplay(_INTL("{1} set a shell trap!", user.pbThis))
  end

  def pbDisplayUseMessage(user)
    super if user.tookPhysicalHit
  end

  def pbMoveFailed?(user, targets)
    if !user.effects[PBEffects::ShellTrap]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    if !user.tookPhysicalHit
      @battle.pbDisplay(_INTL("{1}'s shell trap didn't work!", user.pbThis))
      return true
    end
    return false
  end
end

#===============================================================================
# If a Pokémon makes contact with the user before it uses this move, the
# attacker is burned. (Beak Blast)
#===============================================================================
class PokeBattle_Move_172 < PokeBattle_Move
  def pbDisplayChargeMessage(user)
    user.effects[PBEffects::BeakBlast] = true
    @battle.pbCommonAnimation("BeakBlast", user)
    @battle.pbDisplay(_INTL("{1} started heating up its beak!", user.pbThis))
  end
end

#===============================================================================
# For 5 rounds, creates a psychic terrain which boosts Psychic-type moves and
# prevents Pokémon from being hit by >0 priority moves. Affects non-airborne
# Pokémon only. (Psychic Terrain)
#===============================================================================
class PokeBattle_Move_173 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if @battle.field.terrain == :Psychic
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    @battle.pbStartTerrain(user, :Psychic)
  end
end

#===============================================================================
# Fails if this isn't the user's first turn. (First Impression)
#===============================================================================
class PokeBattle_Move_174 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if user.turnCount > 1
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end
end

#===============================================================================
# Hits twice. Causes the target to flinch. Does double damage and has perfect
# accuracy if the target is Minimized. (Double Iron Bash)
#===============================================================================
class PokeBattle_Move_175 < PokeBattle_FlinchMove
  def multiHitMove?
    return true;
  end

  def pbNumHits(user, targets)
    ; return 2;
  end

  def tramplesMinimize?(param = 1)
    ; return true;
  end
end

# NOTE: If you're inventing new move effects, use function code 176 and onwards.
#       Actually, you might as well use high numbers like 500+ (up to FFFF),
#       just to make sure later additions to Essentials don't clash with your
#       new effects.


class PokeBattle_Move_176 < PokeBattle_Move
  def multiHitMove?; return true; end

  def pbNumHits(user,targets)
    hitChances = [2,2,3,3,4,5]
    hitChances = [4,5] if user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
    r = @battle.pbRandom(hitChances.length, user, targets, false)
    r = hitChances.length-1 if user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM])
    return hitChances[r]
  end

  def pbEffectAfterAllHits(user,target)
    return if user.fainted? || target.damageState.unaffected
    if user.pbCanRaiseStatStage?(:SPEED,user,self)
      user.pbRaiseStatStage(:SPEED,1,user)
    end
    if user.pbCanLowerStatStage?(:DEFENSE,user,self)
      user.pbLowerStatStage(:DEFENSE,1,user)
    end
  end
end

class PokeBattle_Move_177 < PokeBattle_Move
  def pbBaseType(user)
    if user.isTerastallized?
      return pbHiddenPower(user,user.pokemon.hiddenPowerType)[0]
    end
    return super
  end

  def pbCalcTypeMod(moveType,user,target,tera=nil)
    return Effectiveness::SUPER_EFFECTIVE_ONE if user.pokemon.unteraTypes.include?(:STELLAR) && target.isTerastallized?
    return super
  end

  def pbBaseDamage(baseDmg,user,target)
    if user.pokemon.unteraTypes != []
      if user.pokemon.unteraTypes.include?(:STELLAR)
        baseDmg = 100
      end
    end
    return baseDmg
  end

  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end

  def pbAdditionalEffect(user,target)
    if user.pokemon.unteraTypes != []
      if user.pokemon.unteraTypes.include?(:STELLAR)
        user.pbLowerStatStage(:SPECIAL_ATTACK,1,user,true)
        user.pbLowerStatStage(:ATTACK,1,user,true)
      end
    end
  end
end

class PokeBattle_Move_178 < PokeBattle_Move
  def pbGetAttackStats(user, target)
    return user.defense, user.stages[:DEFENSE] + 6
  end
end

class PokeBattle_Move_179 < PokeBattle_WeatherMove
  def initialize(battle, move)
    super
    @weatherType = :Snow
  end
end

class PokeBattle_Move_180 < PokeBattle_Move
end


class PokeBattle_Move_181 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    hpLoss = [user.totalhp / 3, 1].max
    if user.hp <= hpLoss
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return true if !user.pbCanRaiseStatStage?(:ATTACK, user, self, true) &&
    !user.pbCanRaiseStatStage?(:DEFENSE, user, self, true) &&
    !user.pbCanRaiseStatStage?(:SPECIAL_ATTACK, user, self, true) &&
    !user.pbCanRaiseStatStage?(:SPECIAL_DEFENSE, user, self, true) &&
    !user.pbCanRaiseStatStage?(:SPEED, user, self, true)
    return false
  end

  def pbEffectGeneral(user)
    hpLoss = [user.totalhp / 3, 1].max
    user.pbReduceHP(hpLoss, false)
    user.pbRaiseStatStage(:ATTACK,1,user)
    user.pbRaiseStatStage(:DEFENSE,1,user)
    user.pbRaiseStatStage(:SPECIAL_ATTACK,1,user)
    user.pbRaiseStatStage(:SPECIAL_DEFENSE,1,user)
    user.pbRaiseStatStage(:SPEED,1,user)
    user.pbItemHPHealCheck
  end
end

class PokeBattle_Move_182 < PokeBattle_Move
  def healingMove?;       return true; end
  def pbHealAmount(target)
    return (target.totalhp/4.0).round
  end
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbMoveFailed?(user, targets)
    @validTargets = []
    @battle.eachSameSideBattler(user) do |b|
      next if b.hp==b.adjustedTotalhp
      @validTargets.push(b)
    end
    if @validTargets.length == 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbFailsAgainstTarget?(user, target)
    return false if @validTargets.any? { |b| b.index == target.index }
    @battle.pbDisplay(_INTL("{1}'s HP is full!",target.pbThis))
    return true
  end

  def pbEffectAgainstTarget(user, target)
    amt = pbHealAmount(target)
    target.pbRecoverHP(amt)
    @battle.pbDisplay(_INTL("{1}'s HP was restored.",target.pbThis))
  end

  def pbEffectGeneral(user)
    return if pbTarget(user) != :UserSide
    @validTargets.each { |b| pbEffectAgainstTarget(user, b) }
  end
end

class PokeBattle_Move_183 < PokeBattle_Move
  def pbEffectGeneral(user)
    if $PokemonGlobal.battledepth == nil
      $PokemonGlobal.battledepth = 0
    end
    $PokemonGlobal.battledepth += 1
    $PokemonGlobal.nextBattleBack = "Lava"
    $PokemonGlobal.nextBattleBGM = nil
    if !user.pbOwnedByPlayer?
      if hasEmera?(:EMPTYGUN)
        Undertale()
      else
        if $PokemonGlobal.towervalues.nil?
          pbTrainerBattle(:Skeleton_Dev, "Shadross", nil, false, 1)
        else
          pbTrainerBattle(:Skeleton_Dev, "Shadross", nil, false, 1, false, 1, nil, :DarkSkeleton_Dev)
        end
      end
    else
      pbWildBattle(:SKELETON, user.level, 1, false, false, true)
    end
    $Trainer.party.each do |pkmn|
      pkmn.hp = $PokemonGlobal.battlehplist[pkmn] 
    end
    @battle.eachBattler do |b|
      next unless $Trainer.party.include?(b.pokemon)
      b.hp = b.pokemon.hp
      b.pbFaint if b.fainted?
    end
  end
end

class PokeBattle_Move_184 < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    return if target.effects[PBEffects::LeechSeed]>=0
    return if target.pbHasType?(:GRASS)
    return if target.effects[PBEffects::Substitute]>0 || target.effects[PBEffects::RedstoneCube]>0
    target.effects[PBEffects::LeechSeed] = user.index
    @battle.pbDisplay(_INTL("{1} was seeded!",target.pbThis))
  end
end

class PokeBattle_Move_185 < PokeBattle_Move
  def pbAccuracyCheck(user,target)
    return false if target.isCommander?
    return true
  end
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 2;    end
end

class PokeBattle_Move_186 < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    return if target.effects[PBEffects::HealBlock]>0
    return if pbMoveFailedAromaVeil?(user,target)
    target.effects[PBEffects::HealBlock] = 2
    @battle.pbDisplay(_INTL("{1} was prevented from healing!",target.pbThis))
    target.pbItemStatusCureCheck
  end
end

class PokeBattle_Move_187 < PokeBattle_Move
  def pbAdditionalEffect(user,target)
    @battle.eachBattler { |b| b.pbResetStatStages }
    @battle.pbDisplay(_INTL("All stat changes were eliminated!"))
    return if target.damageState.substitute
    target.pbFreeze(user) if target.pbCanFreeze?(user,false,self)
  end
end

class PokeBattle_Move_188 < PokeBattle_Move
  def pbAccuracyCheck(user,target)
    return false if target.isCommander?
    return true
  end
  
  def pbBaseDamage(baseDmg,user,target)
    return baseDmg if !user.isDynamaxed?
    highestpower = baseDmg
    user.pokemon.moves.each_with_index do |move,i|
      next if user.moves[i].id != self.id
      next if !((move.base_damage + 150 / 2) > (highestpower))
      highestpower = (move.base_damage + 150) / 2
    end
    return highestpower + 10 - (highestpower % 10)
  end

  def pbEffectGeneral(user)
    case @type
    when :NORMAL
      @battle.eachOtherSideBattler(user) do |b|
        b.pbLowerStatStage(:SPEED,1,user)
      end
    when :FIGHTING
      @battle.eachSameSideBattler(user) do |b|
        b.pbRaiseStatStage(:ATTACK,1,user)
      end
    when :FLYING
      @battle.eachSameSideBattler(user) do |b|
        b.pbRaiseStatStage(:SPEED,1,user)
      end
    when :POISON
      @battle.eachSameSideBattler(user) do |b|
        b.pbRaiseStatStage(:SPECIAL_ATTACK,1,user)
      end
    when :GROUND
      @battle.eachSameSideBattler(user) do |b|
        b.pbRaiseStatStage(:SPECIAL_DEFENSE,1,user)
      end
    when :ROCK
      @battle.pbStartWeather(user,:Sandstorm,true,false)
    when :BUG
      @battle.eachOtherSideBattler(user) do |b|
        b.pbLowerStatStage(:SPECIAL_ATTACK,1,user)
      end
    when :GHOST
      @battle.eachOtherSideBattler(user) do |b|
        b.pbLowerStatStage(:DEFENSE,1,user)
      end
    when :STEEL
      @battle.eachSameSideBattler(user) do |b|
        b.pbRaiseStatStage(:DEFENSE,1,user)
      end
    when :FIRE
      @battle.pbStartWeather(user,:Sun,true,false)
    when :WATER
      @battle.pbStartWeather(user,:Rain,true,false)
    when :GRASS
      @battle.pbStartTerrain(user, :Grass)
    when :ELECTRIC
      @battle.pbStartTerrain(user, :Electric)
    when :PSYCHIC
      @battle.pbStartTerrain(user, :Psychic)
    when :ICE
      @battle.pbStartWeather(user,:Hail,true,false)
    when :DRAGON
      @battle.eachOtherSideBattler(user) do |b|
        b.pbLowerStatStage(:ATTACK,1,user)
      end
    when :DARK
      @battle.eachOtherSideBattler(user) do |b|
        b.pbLowerStatStage(:SPECIAL_DEFENSE,1,user)
      end
    when :FAIRY
      @battle.pbStartTerrain(user, :Misty)
    when :SOUND
      @battle.eachOtherSideBattler(user) do |b|
        b.pbLowerStatStage(:EVASION,1,user)
      end
      if user.pbOpposingSide.effects[PBEffects::AuroraVeil] > 0
        user.pbOpposingSide.effects[PBEffects::AuroraVeil] = 0
        @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", user.pbOpposingTeam))
      end
      if user.pbOpposingSide.effects[PBEffects::LightScreen] > 0
        user.pbOpposingSide.effects[PBEffects::LightScreen] = 0
        @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", user.pbOpposingTeam))
      end
      if user.pbOpposingSide.effects[PBEffects::Reflect] > 0
        user.pbOpposingSide.effects[PBEffects::Reflect] = 0
        @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", user.pbOpposingTeam))
      end
      if user.pbOpposingSide.effects[PBEffects::Mist] > 0
        user.pbOpposingSide.effects[PBEffects::Mist] = 0
        @battle.pbDisplay(_INTL("{1}'s Mist faded!", user.pbOpposingTeam))
      end
      if user.pbOpposingSide.effects[PBEffects::Safeguard] > 0
        user.pbOpposingSide.effects[PBEffects::Safeguard] = 0
        @battle.pbDisplay(_INTL("{1} is no longer protected by Safeguard!!", user.pbOpposingTeam))
      end
      if user.pbOpposingSide.effects[PBEffects::StealthRock] ||
          user.pbOwnSide.effects[PBEffects::StealthRock]
        user.pbOpposingSide.effects[PBEffects::StealthRock] = false
        user.pbOwnSide.effects[PBEffects::StealthRock] = false
        @battle.pbDisplay(_INTL("{1} blew away stealth rocks!", user.pbThis))
      end
      if user.pbOpposingSide.effects[PBEffects::Spikes] > 0 ||
          user.pbOwnSide.effects[PBEffects::Spikes] > 0
        user.pbOpposingSide.effects[PBEffects::Spikes] = 0
        user.pbOwnSide.effects[PBEffects::Spikes] = 0
        @battle.pbDisplay(_INTL("{1} blew away spikes!", user.pbThis))
      end
      if user.pbOpposingSide.effects[PBEffects::ToxicSpikes] > 0 ||
          user.pbOwnSide.effects[PBEffects::ToxicSpikes] > 0
        user.pbOpposingSide.effects[PBEffects::ToxicSpikes] = 0
        user.pbOwnSide.effects[PBEffects::ToxicSpikes] = 0
        @battle.pbDisplay(_INTL("{1} blew away poison spikes!", user.pbThis))
      end
      if user.pbOpposingSide.effects[PBEffects::FlameSpikes] > 0 ||
          user.pbOwnSide.effects[PBEffects::FlameSpikes] > 0
        user.pbOpposingSide.effects[PBEffects::FlameSpikes] = 0
        user.pbOwnSide.effects[PBEffects::FlameSpikes] = 0
        @battle.pbDisplay(_INTL("{1} blew away flame spikes!", user.pbThis))
      end
      if user.pbOpposingSide.effects[PBEffects::FrostSpikes] > 0 ||
          user.pbOwnSide.effects[PBEffects::FrostSpikes] > 0
        user.pbOpposingSide.effects[PBEffects::FrostSpikes] = 0
        user.pbOwnSide.effects[PBEffects::FrostSpikes] = 0
        @battle.pbDisplay(_INTL("{1} blew away frost spikes!", user.pbThis))
      end
      if user.pbOpposingSide.effects[PBEffects::ChargeStones] ||
          user.pbOwnSide.effects[PBEffects::ChargeStones]
        user.pbOpposingSide.effects[PBEffects::ChargeStones] = false
        user.pbOwnSide.effects[PBEffects::ChargeStones] = false
        @battle.pbDisplay(_INTL("{1} blew away charge stones!", user.pbThis))
      end
      if user.pbOpposingSide.effects[PBEffects::StickyWeb] ||
          user.pbOwnSide.effects[PBEffects::StickyWeb]
        user.pbOpposingSide.effects[PBEffects::StickyWeb] = false
        user.pbOwnSide.effects[PBEffects::StickyWeb] = false
        @battle.pbDisplay(_INTL("{1} blew away sticky webs!", user.pbThis))
      end
    if @battle.field.terrain != :None
      case @battle.field.terrain
      when :Electric
        @battle.pbDisplay(_INTL("The electricity disappeared from the battlefield."))
      when :Grassy
        @battle.pbDisplay(_INTL("The grass disappeared from the battlefield."))
      when :Misty
        @battle.pbDisplay(_INTL("The mist disappeared from the battlefield."))
      when :Psychic
        @battle.pbDisplay(_INTL("The weirdness disappeared from the battlefield."))
      end
      @battle.field.terrain = :None
    end
    when :GUN
      if user.pbOpposingSide.effects[PBEffects::Spikes] < 3
        user.pbOpposingSide.effects[PBEffects::Spikes] += 1
        @battle.pbDisplay(_INTL("Spikes were scattered all around {1}'s feet!",
                                user.pbOpposingTeam(true)))
      end
    when :QMARKS
      @battle.eachOtherSideBattler(user) do |b|
        b.pbResetStatStages
      end
      @battle.pbDisplay(_INTL("{1}'s stat changes were eliminated!", user.pbOpposingTeam))
    end
  end
end

class PokeBattle_Move_189 < PokeBattle_Move
  def pbAdditionalEffect(user,target)
    return if user.pbOwnSide.effects[PBEffects::LightScreen] > 0
    @battle.applyEffect(user, user.pbOwnSide, :LightScreen, 5)
  end
end

class PokeBattle_Move_190 < PokeBattle_Move
  def pbAdditionalEffect(user,target)
    return if user.pbOwnSide.effects[PBEffects::Reflect] > 0
    @battle.applyEffect(user, user.pbOwnSide, :Reflect, 5)
  end
end

class PokeBattle_Move_191 < PokeBattle_Move
  def pbAdditionalEffect(user,target)
    # Cure all Pokémon in battle on the user's side. For the benefit of the Gen
    # 5 version of this move, to make Pokémon out in battle get cured first.
    @battle.eachSameSideBattler(user) do |b|
      next if b.status == :NONE
      pbAromatherapyHeal(b.pokemon, b)
    end
    # Cure all Pokémon in the user's and partner trainer's party.
    # NOTE: This intentionally affects the partner trainer's inactive Pokémon
    #       too.
    @battle.pbParty(user.index).each_with_index do |pkmn, i|
      next if !pkmn || !pkmn.able? || pkmn.status == :NONE
      next if @battle.pbFindBattler(i, user) # Skip Pokémon in battle
      pbAromatherapyHeal(pkmn)
    end
  end
  
  def pbAromatherapyHeal(pkmn, battler = nil)
    oldStatus = (battler) ? battler.status : pkmn.status
    curedName = (battler) ? battler.pbThis : pkmn.name
    if battler
      battler.pbCureStatus(false)
    else
      pkmn.status = :NONE
      pkmn.statusCount = 0
    end
    case oldStatus
    when :SLEEP
      @battle.pbDisplay(_INTL("{1} was woken from its drowsiness.", curedName))
    when :POISON
      @battle.pbDisplay(_INTL("{1} was cured of its poisoning.", curedName))
    when :BURN
      @battle.pbDisplay(_INTL("{1}'s burn was healed.", curedName))
    when :PARALYSIS
      @battle.pbDisplay(_INTL("{1} was cured of paralysis.", curedName))
    when :FROZEN
      @battle.pbDisplay(_INTL("{1}'s frostbite was healed.", curedName))
    when :HYPERREVERSE
      @battle.pbDisplay(_INTL("{1} came to its senses.", curedName))
    when :WITHER
      @battle.pbDisplay(_INTL("{1} was cured of its withering.", curedName))
    end
  end
end

class PokeBattle_Move_192 < PokeBattle_Move
  def pbAccuracyCheck(user,target)
    return false if target.isCommander?
    return true
  end
  def pbBaseDamage(baseDmg,user,target)
    return [(user.happiness*2/5).floor,1].max
  end
end


class PokeBattle_Move_193 < PokeBattle_Move
  def pbFailsAgainstTarget?(user,target)
    if !target.item
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    @battle.pbDisplay(_INTL("{1} is about to be attacked by its {2}!", target.pbThis, target.itemName))
    return false
  end
end

class PokeBattle_Move_194 < PokeBattle_TwoTurnMove
  def pbChargingTurnMessage(user,targets)
    @battle.pbDisplay(_INTL("{1} is overflowing with space power!",user.pbThis))
  end

  def pbChargingTurnEffect(user,target)
    if user.pbCanRaiseStatStage?(:SPECIAL_ATTACK,user,self)
      user.pbRaiseStatStage(:SPECIAL_ATTACK,1,user)
    end
  end
end

class PokeBattle_Move_195 < PokeBattle_Move
  def pbBaseDamage(baseDmg, user, target)
    baseDmg *= 2 if @battle.field.terrain == :Electric && target.affectedByTerrain?
    return baseDmg
  end
end

class PokeBattle_Move_196 < PokeBattle_Move
  def pbMoveFailed?(user,targets)
    @battle.pbDisplay(_INTL("{1} is preparing to tell a chillingly bad joke!", user.pbThis))
    if !@battle.pbCanChooseNonActive?(user.index) && @battle.pbWeather == :Snow
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEndOfMoveUsageEffect(user,targets,numHits,switchedBattlers)
    @battle.pbStartWeather(user,:Snow,true,false)
    return if user.fainted? || numHits==0
    return if !@battle.pbCanChooseNonActive?(user.index)
    @battle.pbPursuit(user.index)
    return if user.fainted?
    newPkmn = @battle.pbGetReplacementPokemonIndex(user.index)   # Owner chooses
    return if newPkmn<0
    @battle.pbRecallAndReplace(user.index, newPkmn, false, false)
    @battle.pbClearChoice(user.index)   # Replacement Pokémon does nothing this round
    @battle.moldBreaker = false
    switchedBattlers.push(user.index)
    user.pbEffectsOnSwitchIn(true)
  end
end

class PokeBattle_Move_197 < PokeBattle_Move
  def pbMoveFailed?(user,targets)
    faintedlist = []
    party = @battle.pbParty(user.index)
    party.each do |pkmn|
      next if !pkmn || !pkmn.fainted?
      faintedlist.append(pkmn)
    end
    if faintedlist.length == 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    faintedlist = []
    party = @battle.pbParty(user.index)
    party.each do |pkmn|
      next if !pkmn || !pkmn.fainted?
      if pkmn.species == :CREEPER
        faintedlist = [pkmn]
        break
      end
      faintedlist.append(pkmn)
    end
    battler = faintedlist[rand(faintedlist.length())]
    battler.hp = (battler.totalhp / 2).floor
    battler.hp = 1 if battler.hp <= 0
    @battle.scene.pbRefresh
    @battle.scene.pbDisplay(_INTL("{1}'s HP was restored.", battler.name))
    @battle.battlers.each do |b|
      next unless b.pokemon == battler
      next unless b.index
      newPkmn = @battle.pbGetReplacementPokemonIndex(b.index)
      next if newPkmn<0
      @battle.pbRecallAndReplace(b.index, newPkmn)
    end
  end
end

class PokeBattle_Move_198 < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    return if target.effects[PBEffects::SaltCure]
    return if target.fainted? || target.damageState.substitute
    target.effects[PBEffects::SaltCure] = true
    @battle.pbDisplay(_INTL("{1} was salt cured!",target.pbThis))
  end
end

class PokeBattle_Move_199 < PokeBattle_Move
  def pbFailsAgainstTarget?(user, target)
    return true if !target.pbCanRaiseStatStage?(:SPECIAL_ATTACK, user, self, true) && !target.pbCanRaiseStatStage?(:ATTACK, user, self, true)
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.pbRaiseStatStage(:SPECIAL_ATTACK, 2, user)
    target.pbRaiseStatStage(:ATTACK, 2, user)
  end
end

class PokeBattle_Move_200 < PokeBattle_Move
  def pbTarget(user)
    return GameData::Target.get(:AllNearFoes) if @battle.field.terrain == :Psychic
    return super
  end

  def pbBaseDamage(baseDmg,user,target)
    if @battle.field.terrain == :Psychic
      baseDmg *= 1.5
    end
    return baseDmg
  end
end

class PokeBattle_Move_201 < PokeBattle_BurnMove
  def pbGetDefenseStats(user, target)
    return target.spdef, target.stages[:SPECIAL_DEFENSE] + 6
  end

  def pbEffectWhenDealingDamage(user, target)
    hitAlly = []
    target.eachAlly do |b|
      next if !b.near?(target.index)
      next if !b.takesIndirectDamage?
      hitAlly.push([b.index, b.hp])
      b.pbReduceHP(b.totalhp / 16, false)
    end
    if hitAlly.length == 2
      @battle.pbDisplay(_INTL("The bursting flame hit {1} and {2}!",
                              @battle.battlers[hitAlly[0][0]].pbThis(true),
                              @battle.battlers[hitAlly[1][0]].pbThis(true)))
    elsif hitAlly.length > 0
      hitAlly.each do |b|
        @battle.pbDisplay(_INTL("The bursting flame hit {1}!",
                                @battle.battlers[b[0]].pbThis(true)))
      end
    end
    switchedAlly = []
    hitAlly.each do |b|
      @battle.battlers[b[0]].pbItemHPHealCheck
      if @battle.battlers[b[0]].pbAbilitiesOnDamageTaken(b[1])
        switchedAlly.push(@battle.battlers[b[0]])
      end
    end
    switchedAlly.each { |b| b.pbEffectsOnSwitchIn(true) }
  end
end

class PokeBattle_Move_202 < PokeBattle_Move
  def pbCalcAccuracyMultipliers(user,target,multipliers)
    super
    modifiers[:evasion_stage] = 0
  end

  def pbGetDefenseStats(user,target)
    ret1, _ret2 = super
    return ret1, 6   # Def/SpDef stat stage
  end

  def pbFailsAgainstTarget?(user,target)
    if target.raid
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
  end

  def pbEffectAfterAllHits(user,target)
    return if target.fainted?
    return if target.damageState.unaffected
    if !(target.inTwoTurnAttack?("0CE") || target.effects[PBEffects::SkyDrop] >= 0) # Sky Drop
      if !(!target.airborne? && !target.inTwoTurnAttack?("0C9", "0CC")) # Fly/Bounce
        target.effects[PBEffects::SmackDown] = true
        if target.inTwoTurnAttack?("0C9", "0CC") # Fly/Bounce. NOTE: Not Sky Drop.
          target.effects[PBEffects::TwoTurnAttack] = nil
          @battle.pbClearChoice(target.index) if !target.movedThisRound?
        end
        target.effects[PBEffects::MagnetRise] = 0
        target.effects[PBEffects::Telekinesis] = 0
        @battle.pbDisplay(_INTL("{1} fell straight down!", target.pbThis))
      end
    end
    return if @battle.wildBattle? && user.opposes?   # Wild Pokémon can't knock off
    return if user.fainted?
    return if target.damageState.unaffected
    return if !target.item || target.unlosableItem?(target.item)
    return if target.hasActiveAbility?([:STICKYHOLD, :EONBOOST]) && !@battle.moldBreaker
    itemName = target.itemName
    target.pbRemoveItem(false)
    @battle.pbDisplay(_INTL("{1} dropped its {2}!",target.pbThis,itemName))
    return if !target.pbCanConfuse?(user,false,self)
    target.pbConfuse
  end
end

class PokeBattle_Move_203 < PokeBattle_ParalysisMove
  def pbEffectGeneral(user)
    @battle.eachSameSideBattler(user) do |b|
      next if !b.canHeal?
      next if b == user
      b.pbRecoverHP(b.totalhp / 2)
    end
  end
end

class PokeBattle_Move_204 < PokeBattle_BurnMove
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 2;    end
end


class PokeBattle_Move_205 < PokeBattle_TwoTurnMove
  def pbChargingTurnMessage(user,targets)
    @battle.pbDisplay(_INTL("{1} is charging spiritual energies!",user.pbThis))
  end

  def healingMove?;       return true; end
  def pbHealAmount(user)
    return (user.totalhp/2.0).round
  end
  def initialize(battle, move)
    super
    @statUp = [:ATTACK, 1, :SPEED, 1, :SPECIAL_ATTACK, 1]
  end

  def pbEffectGeneral(user)
    if user.hp != user.adjustedTotalhp
      amt = pbHealAmount(user)
      user.pbRecoverHP(amt)
      @battle.pbDisplay(_INTL("{1}'s HP was restored.",user.pbThis))
    end
    showAnim = true
    for i in 0...@statUp.length/2
      next if !user.pbCanRaiseStatStage?(@statUp[i*2],user,self)
      if user.pbRaiseStatStage(@statUp[i*2],@statUp[i*2+1],user,showAnim)
        showAnim = false
      end
    end
  end
end

class PokeBattle_Move_206 < PokeBattle_Move
  def ignoresSubstitute?(user); return true; end

  def pbEffectAgainstTarget(user,target)
    target.effects[PBEffects::Taunt] = 4
    @battle.pbDisplay(_INTL("{1} fell for the taunt!",target.pbThis))
    target.pbItemStatusCureCheck
    target.pbResetStatStages
    @battle.pbDisplay(_INTL("{1}'s stat changes were eliminated!",target.pbThis))
    user.effects[PBEffects::FocusEnergy] += 1
    @battle.pbDisplay(_INTL("{1} is getting pumped!", user.pbThis))
    return if @battle.wildBattle? && user.opposes?   # Wild Pokémon can't knock off
    return if user.fainted?
    return if !target.item || target.unlosableItem?(target.item)
    return if target.hasActiveAbility?([:STICKYHOLD, :EONBOOST]) && !@battle.moldBreaker
    itemName = target.itemName
    target.pbRemoveItem(false)
    @battle.pbDisplay(_INTL("{1} dropped its {2}!",target.pbThis,itemName))
  end

  def pbFailsAgainstTarget?(user,target)
    if target.raid
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
  end
end

class PokeBattle_Move_207 < PokeBattle_Move
  def pbAccuracyCheck(user,target)
    return false if target.isCommander?
    return true
  end

  def pbInitialEffect(user,targets,hitNum)
    @battle.pbDisplay(_INTL("{1} surrounded itself with its Z-Power!",user.pbThis))
    user.zmove -= 1
  end
end

class PokeBattle_Move_208 < PokeBattle_Move_05E
  def pbInitialEffect(user,targets,hitNum)
    @battle.pbDisplay(_INTL("{1} surrounded itself with its Z-Power!",user.pbThis))
    user.pbRaiseStatStage(:ATTACK,1,user)
    user.pbRaiseStatStage(:DEFENSE,1,user)
    user.pbRaiseStatStage(:SPECIAL_ATTACK,1,user)
    user.pbRaiseStatStage(:SPECIAL_DEFENSE,1,user)
    user.pbRaiseStatStage(:SPEED,1,user)
    user.zmove -= 1
  end
end

class PokeBattle_Move_209 < PokeBattle_Move_207
  def pbAdditionalEffect(user, target)
    user.pbRaiseStatStage(:ATTACK,1,user)
    user.pbRaiseStatStage(:DEFENSE,1,user)
    user.pbRaiseStatStage(:SPECIAL_ATTACK,1,user)
    user.pbRaiseStatStage(:SPECIAL_DEFENSE,1,user)
    user.pbRaiseStatStage(:SPEED,1,user)
  end
end

class PokeBattle_Move_210 < PokeBattle_Move_207
  def pbInitialEffect(user,targets,hitNum)
    super
    user.effects[PBEffects::FocusEnergy] = 2
    @battle.pbDisplay(_INTL("{1} is getting pumped!", user.pbThis))
  end

  def usableWhenAsleep?; return true; end
  def callsAnotherMove?; return true; end

  def initialize(battle,move)
    super
    @moveBlacklist = [
       "0D1",   # Uproar
       "0D4",   # Bide
       # Struggle, Chatter, Belch
       "002",   # Struggle                            # Not listed on Bulbapedia
       "014",   # Chatter                             # Not listed on Bulbapedia
       "158",   # Belch
       # Moves that affect the moveset (except Transform)
       "05C",   # Mimic
       "05D",   # Sketch
       # Moves that call other moves
       "0AE",   # Mirror Move
       "0AF",   # Copycat
       "0B0",   # Me First
       "0B3",   # Nature Power                        # Not listed on Bulbapedia
       "0B4",   # Sleep Talk
       "0B5",   # Assist
       "0B6",   # Metronome
       # Two-turn attacks
       "0C3",   # Razor Wind
       "0C4",   # Solar Beam, Solar Blade
       "0C5",   # Freeze Shock
       "0C6",   # Ice Burn
       "0C7",   # Sky Attack
       "0C8",   # Skull Bash
       "0C9",   # Fly
       "0CA",   # Dig
       "0CB",   # Dive
       "0CC",   # Bounce
       "0CD",   # Shadow Force
       "0CE",   # Sky Drop
       "12E",   # Shadow Half
       "14D",   # Phantom Force
       "14E",   # Geomancy
       # Moves that start focussing at the start of the round
       "115",   # Focus Punch
       "171",   # Shell Trap
       "172",    # Beak Blast
       "210"    # Z Sleep Talk
    ]
  end

  def pbMoveFailed?(user,targets)
    @sleepTalkMoves = []
    user.eachMoveWithIndex do |m,i|
      next if @moveBlacklist.include?(m.function)
      next if !@battle.pbCanChooseMove?(user.index,i,false,true)
      @sleepTalkMoves.push(i)
    end
    if !user.asleep? || @sleepTalkMoves.length==0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    choice = @sleepTalkMoves[@battle.pbRandom(@sleepTalkMoves.length)]
    move = user.moves[choice]
    zmove = @battle.pbZMove(move)
    move = zmove if zmove
    user.pbUseMoveSimple(zmove.id,user.pbDirectOpposing.index)
  end
end

class PokeBattle_Move_211 < PokeBattle_Move_207
  def pbEffectGeneral(user)
    user.pbRaiseStatStage(:ATTACK,2,user)
    user.pbRaiseStatStage(:DEFENSE,2,user)
    user.pbRaiseStatStage(:SPECIAL_ATTACK,2,user)
    user.pbRaiseStatStage(:SPECIAL_DEFENSE,2,user)
    user.pbRaiseStatStage(:SPEED,2,user)
  end
end

class PokeBattle_Move_212 < PokeBattle_Move_188
  def healingMove?;       return true; end
  def pbHealAmount(target)
    return (target.totalhp/6.0).round
  end

  def pbEffectGeneral(user)
    @battle.eachSameSideBattler(user) do |b|
      next if b.hp==b.adjustedTotalhp
      amt = pbHealAmount(b)
      b.pbRecoverHP(amt)
      @battle.pbDisplay(_INTL("{1}'s HP was restored.",b.pbThis))
    end
    @battle.eachOtherSideBattler(user) do |b|
      return if !b.pbCanConfuse?(user,false,self)
      b.pbConfuse
    end
  end
end

class PokeBattle_Move_213 < PokeBattle_Move
  def multiHitMove?; return true; end
  def ignoresReflect?
    return true;
  end

  def pbNumHits(user,targets)
    hitamount = 1
    speciesname = user.species.to_s
    while speciesname.length > 1
      if speciesname[0,2] == "DU"
        hitamount += 1
        speciesname[0,2] = ""
        next
      end
      break
    end
    hitamount = 4 if hitamount == 1
    return hitamount
  end

  def pbEffectGeneral(user)
    if user.pbOpposingSide.effects[PBEffects::LightScreen] > 0
      user.pbOpposingSide.effects[PBEffects::LightScreen] = 0
      @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::Reflect] > 0
      user.pbOpposingSide.effects[PBEffects::Reflect] = 0
      @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::AuroraVeil] > 0
      user.pbOpposingSide.effects[PBEffects::AuroraVeil] = 0
      @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", user.pbOpposingTeam))
    end
  end
end

class PokeBattle_Move_214 < PokeBattle_Move_207
  def pbEffectGeneral(user)
    @battle.pbStartTerrain(user, :Psychic)
  end
end

class PokeBattle_Move_215 < PokeBattle_Move
end

class PokeBattle_Move_216 < PokeBattle_Move
  def flinchingMove?
    return true;
  end

  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    chance = pbAdditionalEffectChance(user, target, 50)
    chance2 = pbAdditionalEffectChance(user, target, 30)
    return if chance == 0 && chance2 == 0
    if @battle.pbRandom(100, user, target) < chance
      target.pbLowerStatStage(:DEFENSE,1,user) if target.pbCanLowerStatStage?(:DEFENSE,user,self)
    end
    target.pbFlinch(user) if @battle.pbRandom(100, user, target) < chance2
  end
end

class PokeBattle_Move_217 < PokeBattle_Move
  def pbAdditionalEffect(user,target)
    return if target.damageState.substitute
    raisedstat = false
    GameData::Stat.each_battle { |s| raisedstat = true if target.stages[s.id] > 0 }
    return if !raisedstat
    target.pbConfuse(user) if target.pbCanConfuse?(user,false,self)
  end
end

class PokeBattle_Move_218 < PokeBattle_Move
  def pbAdditionalEffect(user,target)
    return if target.damageState.substitute
    raisedstat = false
    GameData::Stat.each_battle { |s| raisedstat = true if target.stages[s.id] > 0 }
    return if !raisedstat
    target.pbBurn(user) if target.pbCanBurn?(user,false,self)
  end
end

class PokeBattle_Move_219 < PokeBattle_Move
  def pbBaseDamage(baseDmg, user, target)
    loweredstat = false
    GameData::Stat.each_battle { |s| loweredstat = true if user.stages[s.id] < 0 }
    return baseDmg if !loweredstat
    return baseDmg * 2
  end
end

class PokeBattle_Move_220 < PokeBattle_Move
  def pbBaseDamage(baseDmg, user, target)
    return baseDmg * user.pokemon.battlevariables[:ragefist] if user.pokemon.battlevariables[:ragefist]
    return baseDmg
  end
end

class PokeBattle_Move_221 < PokeBattle_TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 1]
  end

  def recoilMove?
    return true;
  end

  def pbCrashDamage(user)
    return if !user.takesIndirectDamage?
    @battle.pbDisplay(_INTL("{1} kept going and crashed!", user.pbThis))
    @battle.scene.pbDamageAnimation(user)
    user.pbReduceHP(user.totalhp / 2, false)
    user.pbItemHPHealCheck
    user.pbFaint if user.fainted?
  end
end

class PokeBattle_Move_222 < PokeBattle_Move
  def pbBaseDamage(baseDmg, user, target)
    return baseDmg * 4 / 3.0 if pbCalcTypeMod(pbCalcType(user),user,target) > Effectiveness::NORMAL_EFFECTIVE
    return baseDmg
  end
end

class PokeBattle_Move_223 < PokeBattle_Move
  def callsAnotherMove?; return true; end

  def initialize(battle,move)
    super
    @moveBlacklist = [
       "011",   # Snore
       "11D",   # After You
       "11E",   # Quash
       "16C",   # Instruct
       # Struggle, Chatter, Belch
       "002",   # Struggle
       "014",   # Chatter
       "158",   # Belch
       # Moves that affect the moveset
       "05C",   # Mimic
       "05D",   # Sketch
       "069",   # Transform
       # Counter moves
       "071",   # Counter
       "072",   # Mirror Coat
       "073",   # Metal Burst                         # Not listed on Bulbapedia
       # Helping Hand, Feint (always blacklisted together, don't know why)
       "09C",   # Helping Hand
       "0AD",   # Feint
       # Protection moves
       "0AA",   # Detect, Protect
       "0AB",   # Quick Guard
       "0AC",   # Wide Guard
       "0E8",   # Endure
       "149",   # Mat Block
       "14A",   # Crafty Shield
       "14B",   # King's Shield
       "14C",   # Spiky Shield
       "14D",
       "14E",
       "168",   # Baneful Bunker
       # Moves that call other moves
       "0AE",   # Mirror Move
       "0AF",   # Copycat
       "0B0",   # Me First
       "0B3",   # Nature Power
       "0B4",   # Sleep Talk
       "0B5",   # Assist
       # Move-redirecting and stealing moves
       "0B1",   # Magic Coat                          # Not listed on Bulbapedia
       "0B2",   # Snatch
       "117",   # Follow Me, Rage Powder
       "16A",   # Spotlight
       # Set up effects that trigger upon KO
       "0E6",   # Grudge                              # Not listed on Bulbapedia
       "0E7",   # Destiny Bond
       # Held item-moving moves
       "0F1",   # Covet, Thief
       "0F2",   # Switcheroo, Trick
       "0F3",   # Bestow
       # Moves that start focussing at the start of the round
       "115",   # Focus Punch
       "171",   # Shell Trap
       "172",   # Beak Blast
       # Event moves that do nothing
       "133",   # Hold Hands
       "134",    # Celebrate
       "0C2",
       "0C3",
       "0C4",
       "0C5",
       "0C6",
       "0C7",
       "0C8",
       "0C9",
       "0CA",
       "0CB",
       "0CC",
       "0CD",
       "0CE",
       "0D1",
       "0D2",
       "0D3",
       "0D4",
       "194",
       "205",
       "263",
       "270",
       "309",
       "351"
    ]
    @moveBlacklistSignatures = [
       :FAKEMOVE          #not a real move
    ]
  end

  def pbEffectGeneral(user)
    metronomeMoveList = []
    metronomecount = 1
    metronomecount = 2 if @id == :GREATERMETRONOME
    metronomecount = 3 if @id == :GREATESTMETRONOME
    metronomecount += 1 if user.hasActiveEmera?(:NOTEBLOCK)
    metronomecount += 1 if user.hasActiveItem?(:METRONAGA)
    move_keys = GameData::Move::DATA.keys
    # NOTE: You could be really unlucky and roll blacklisted moves 1000 times in
    #       a row. This is too unlikely to care about, though.
    10000.times do
      move_id = move_keys[@battle.pbRandom(move_keys.length)]
      move_data = GameData::Move.get(move_id)
      next if @moveBlacklist.include?(move_data.function_code)
      next if @moveBlacklistSignatures.include?(move_data.id)
      metronomeMoveList.push(move_id)
      break if metronomeMoveList.length >= metronomecount
    end
    metronomeMoveList.each do |move|
      next if user.fainted?
      user.pbUseMoveSimple(move)
    end
  end
end

class PokeBattle_Move_224 < PokeBattle_FreezeMove
  def pbBaseDamage(baseDmg, user, target)
    if target.pbHasAnyStatus? &&
      ((target.effects[PBEffects::Substitute] == 0 && target.effects[PBEffects::RedstoneCube] == 0) || ignoresSubstitute?(user))
      baseDmg *= 2
    end
    return baseDmg
  end
end

class PokeBattle_Move_225 < PokeBattle_Move
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets)
    return 4 + @battle.pbRandom(7, user, targets, false) if user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
    return 10
  end

  def successCheckPerHit?
    return @accCheckPerHit
  end

  def pbOnStartUse(user,targets)
    @accCheckPerHit = !user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM]) || !user.hasActiveItem?([:LOADEDDICE, :LOADEDDICESET, :DRAGONSCALE])
  end
end

class PokeBattle_Move_226 < PokeBattle_Move
  def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    bgm = $game_system.playing_bgm
    pbBGMStop(1)
    pbBGMPlay("UltimateJudgement")
    $PokemonGlobal.speedupdisabled = true
    delay = (Graphics.frame_rate*60*0.905).to_i
    animation = IconSprite.new(user.battle.scene.viewport)
    animation.setBitmap("Graphics/Animations/gifs/UltimateJudgement000")
    animation.z = 10000
    pbWait(delay)
    animation.dispose
    animation = IconSprite.new(user.battle.scene.viewport)
    animation.setBitmap("Graphics/Animations/gifs/UltimateJudgement001")
    animation.z = 10001
    pbWait(delay)
    animation.dispose
    animation = IconSprite.new(user.battle.scene.viewport)
    animation.setBitmap("Graphics/Animations/gifs/UltimateJudgement002")
    animation.z = 10002
    pbWait(delay)
    animation.dispose
    $PokemonGlobal.speedupdisabled = false
    pbBGMPlay(bgm)
  end
end

class PokeBattle_Move_228 < PokeBattle_TargetMultiStatDownMove
  def tramplesMinimize?(param = 1)
    return true if param == 1 # Perfect accuracy
    return true if param == 2 # Double damage
    return super
  end

  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 1, :SPEED, 1]
  end
end

class PokeBattle_Move_229 < PokeBattle_SleepMove
  def pbCritialOverride(user,target)
    return 1 if target.asleep?
    return super
  end

  def pbEffectAfterAllHits(user, target)
    return if !target.damageState.fainted
    return if user.pbOpposingSide.effects[PBEffects::StealthRock] == true
    user.pbOpposingSide.effects[PBEffects::StealthRock] = true
    @battle.pbDisplay(_INTL("Pointed stones float in the air around {1}!",
                            user.pbOpposingTeam(true)))
  end
end

class PokeBattle_Move_230 < PokeBattle_Move
  def pbBaseDamage(baseDmg,user,target)
    baseDmg *= 2 if @battle.field.terrain != :None
    return baseDmg
  end

  def pbBaseType(user)
    ret = super
    case @battle.field.terrain
    when :Electric
      ret = :ELECTRIC if GameData::Type.exists?(:ELECTRIC)
    when :Psychic
      ret = :PSYCHIC if GameData::Type.exists?(:PSYCHIC)
    when :Grassy
      ret = :GRASS if GameData::Type.exists?(:GRASS)
    when :Misty
      ret = :FAIRY if GameData::Type.exists?(:FAIRY)
    end
    return ret
  end
end

class PokeBattle_Move_231 < PokeBattle_Move
  def pbBaseType(user)
    return :WATER if user.hasActiveItem?(:WELLSPRINGMASK)
    return :FIRE if user.hasActiveItem?(:HEARTHFLAMEMASK)
    return :ROCK if user.hasActiveItem?(:CORNERSTONEMASK)
    return super
  end
end

class PokeBattle_Move_232 < PokeBattle_Move
  def pbEffectAfterAllHits(user, target)
    if @battle.field.terrain != :None
      case @battle.field.terrain
      when :Electric
        @battle.pbDisplay(_INTL("The electricity disappeared from the battlefield."))
      when :Grassy
        @battle.pbDisplay(_INTL("The grass disappeared from the battlefield."))
      when :Misty
        @battle.pbDisplay(_INTL("The mist disappeared from the battlefield."))
      when :Psychic
        @battle.pbDisplay(_INTL("The weirdness disappeared from the battlefield."))
      end
      @battle.field.terrain = :None
    end
  end
end

class PokeBattle_Move_233 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if @battle.field.terrain == :None
      return true
    end
    return false
  end

  def pbEffectAfterAllHits(user, target)
    if @battle.field.terrain != :None
      case @battle.field.terrain
      when :Electric
        @battle.pbDisplay(_INTL("The electricity disappeared from the battlefield."))
      when :Grassy
        @battle.pbDisplay(_INTL("The grass disappeared from the battlefield."))
      when :Misty
        @battle.pbDisplay(_INTL("The mist disappeared from the battlefield."))
      when :Psychic
        @battle.pbDisplay(_INTL("The weirdness disappeared from the battlefield."))
      end
      @battle.field.terrain = :None
    end
  end
end

class PokeBattle_Move_234 < PokeBattle_ProtectMove
  def initialize(battle, move)
    super
    @effect = PBEffects::BurningBulwark
  end
end

class PokeBattle_Move_235 < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    case @battle.pbRandom(3)
    when 0 then
      target.pbBurn(user) if target.pbCanBurn?(user, false, self)
    when 1 then
      target.pbFreeze(user) if target.pbCanFreeze?(user, false, self)
    when 2 then
      target.pbParalyze(user) if target.pbCanParalyze?(user, false, self)
    end
  end

  def pbEndOfMoveUsageEffect(user,targets,numHits,switchedBattlers)
    return if user.fainted? || numHits==0
    targetSwitched = true
    targets.each do |b|
      targetSwitched = false if !switchedBattlers.include?(b.index)
    end
    return if targetSwitched
    return if !@battle.pbCanChooseNonActive?(user.index)
    @battle.pbDisplay(_INTL("{1} went back to {2}!",user.pbThis,
       @battle.pbGetOwnerName(user.index)))
    @battle.pbPursuit(user.index)
    return if user.fainted?
    newPkmn = @battle.pbGetReplacementPokemonIndex(user.index)   # Owner chooses
    return if newPkmn<0
    @battle.pbRecallAndReplace(user.index,newPkmn)
    @battle.pbClearChoice(user.index)   # Replacement Pokémon does nothing this round
    @battle.moldBreaker = false
    switchedBattlers.push(user.index)
    user.pbEffectsOnSwitchIn(true)
  end
end

class PokeBattle_Move_236 < PokeBattle_Move
  def pbBaseDamage(baseDmg, user, target)
    baseDmg *= 2 if !target.movedThisRound?
    return baseDmg
  end
end

class PokeBattle_Move_237 < PokeBattle_Move_09F
  def pbEffectAgainstTarget(user,target)
    return if target.damageState.hpLost<=0
    return if !user.hasActiveItem?(:DOUSEDRIVE)
    hpGain = (target.damageState.hpLost/2.0).round
    user.pbRecoverHPFromDrain(hpGain,target)
  end

  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    target.pbBurn(user) if user.hasActiveItem?(:BURNDRIVE) && target.pbCanBurn?(user, false, self)
    target.pbFreeze(user) if user.hasActiveItem?(:CHILLDRIVE) && target.pbCanFreeze?(user, false, self)
    target.pbParalyze(user) if user.hasActiveItem?(:SHOCKDRIVE) && target.pbCanParalyze?(user, false, self)
  end

  def pbEffectAfterAllHits(user, target)
    if user.hasActiveItem?(:DOUSEDRIVE) && !user.effects[PBEffects::AquaRing]
      @battle.applyEffect(user, user, :AquaRing)
    end
  end
end

class PokeBattle_Move_238 < PokeBattle_Move_0BD
  def hitsFlyingTargets?
    return true;
  end

  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::NORMAL_EFFECTIVE_ONE if moveType == :GROUND && defType == :FLYING && !target.isFusionOf(:FANROTOM)
    return super
  end

  def pbEffectAfterAllHits(user, target)
    return if target.fainted?
    return if target.damageState.unaffected || target.damageState.substitute
    return if target.inTwoTurnAttack?("0CE") || target.effects[PBEffects::SkyDrop] >= 0 # Sky Drop
    return if !target.airborne? && !target.inTwoTurnAttack?("0C9", "0CC") # Fly/Bounce
    target.effects[PBEffects::SmackDown] = true
    if target.inTwoTurnAttack?("0C9", "0CC") # Fly/Bounce. NOTE: Not Sky Drop.
      target.effects[PBEffects::TwoTurnAttack] = nil
      @battle.pbClearChoice(target.index) if !target.movedThisRound?
    end
    target.effects[PBEffects::MagnetRise] = 0
    target.effects[PBEffects::Telekinesis] = 0
    @battle.pbDisplay(_INTL("{1} fell straight down!", target.pbThis))
  end
end

class PokeBattle_Move_239 < PokeBattle_Move
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 2;    end

  def pbAdditionalEffect(user,target)
    case rand(2)
    when 0 then
      if user.pbCanRaiseStatStage?(:DEFENSE,user,self)
        user.pbRaiseStatStage(:DEFENSE,1,user)
      end
    when 1 then
      if user.pbCanRaiseStatStage?(:SPECIAL_DEFENSE,user,self)
        user.pbRaiseStatStage(:SPECIAL_DEFENSE,1,user)
      end
    end
  end
end

class PokeBattle_Move_240 < PokeBattle_Move_043
  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::SUPER_EFFECTIVE_ONE if defType == :GROUND
    return super
  end

  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end
end

class PokeBattle_Move_241 < PokeBattle_Move
  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end
end

class PokeBattle_Move_242 < PokeBattle_Move
  def pbGetAttackStats(user, target)
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end

  def pbAdditionalEffect(user,target)
    if !target.unstoppableAbility?
      @battle.pbShowAbilitySplash(target, true, false)
      oldAbil = target.ability
      target.ability = :GALVANIZE
      @battle.pbReplaceAbilitySplash(target)
      @battle.pbDisplay(_INTL("{1} acquired {2}!", target.pbThis, target.abilityName))
      @battle.pbHideAbilitySplash(target)
      target.pbOnAbilityChanged(oldAbil)
    end
  end
end

class PokeBattle_Move_243 < PokeBattle_Move_046
  def pbEffectGeneral(user)
    @battle.pbStartTerrain(user, :Psychic)
  end
end

class PokeBattle_Move_244 < PokeBattle_Move_214
  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::NORMAL_EFFECTIVE_ONE if defType == :DARK
    return super
  end
end

class PokeBattle_Move_245 < PokeBattle_Move_136
  def pbInitialEffect(user,targets,hitNum)
    if user.pokemon.species == :DIANCIE
      user.pokemon.setOriginalForm
      user.battle.pbMegaEvolve(user.index, true)
    end
  end
end

class PokeBattle_Move_246 < PokeBattle_ParalysisMove
  def pbFailsAgainstTarget?(user, target)
    if @battle.choices[target.index][0] != :UseMove
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    oppMove = @battle.choices[target.index][2]
    if !oppMove ||
      (oppMove.function != "0B0" && # Me First
        (target.movedThisRound? || oppMove.statusMove?))
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end
end

class PokeBattle_Move_247 < PokeBattle_Move_234
  def healingMove?;       return true; end

  def pbEffectGeneral(user)
    super
    amt = pbHealAmount(user)
    user.pbRecoverHP(amt)
    @battle.pbDisplay(_INTL("{1}'s HP was restored.",user.pbThis))
  end

  def pbHealAmount(user)
    return (user.totalhp / 16.0).round
  end
end

class PokeBattle_Move_248 < PokeBattle_FreezeMove
  def pbGetAttackStats(user, target)
    return user.spdef, user.stages[:SPECIAL_DEFENSE] + 6
  end
end

class PokeBattle_Move_249 < PokeBattle_MultiStatUpMove
  def initialize(battle, move)
    super
    @statUp = [:ATTACK, 1, :DEFENSE, 1, :SPEED, 1]
  end

  def pbEffectAfterAllHits(user, target)
    return if user.fainted? || target.damageState.unaffected
    if user.effects[PBEffects::Trapping] > 0
      trapMove = GameData::Move.get(user.effects[PBEffects::TrappingMove]).name
      trapUser = @battle.battlers[user.effects[PBEffects::TrappingUser]]
      @battle.pbDisplay(_INTL("{1} got free of {2}'s {3}!", user.pbThis, trapUser.pbThis(true), trapMove))
      user.effects[PBEffects::Trapping] = 0
      user.effects[PBEffects::TrappingMove] = nil
      user.effects[PBEffects::TrappingUser] = -1
    end
    if user.effects[PBEffects::LeechSeed] >= 0
      user.effects[PBEffects::LeechSeed] = -1
      @battle.pbDisplay(_INTL("{1} shed Leech Seed!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::StealthRock]
      user.pbOwnSide.effects[PBEffects::StealthRock] = false
      @battle.pbDisplay(_INTL("{1} blew away stealth rocks!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::Spikes] > 0
      user.pbOwnSide.effects[PBEffects::Spikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::ToxicSpikes] > 0
      user.pbOwnSide.effects[PBEffects::ToxicSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away poison spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::FlameSpikes] > 0
      user.pbOwnSide.effects[PBEffects::FlameSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away flame spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::FrostSpikes] > 0
      user.pbOwnSide.effects[PBEffects::FrostSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away frost spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::ChargeStones]
      user.pbOwnSide.effects[PBEffects::ChargeStones] = false
      @battle.pbDisplay(_INTL("{1} blew away charge stones!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::StickyWeb]
      user.pbOwnSide.effects[PBEffects::StickyWeb] = false
      @battle.pbDisplay(_INTL("{1} blew away sticky webs!", user.pbThis))
    end
  end
end

class PokeBattle_Move_250 < PokeBattle_SleepMove
  def pbBaseType(user)
    ret = super
    case @battle.field.terrain
    when :Misty
      ret = :FAIRY if GameData::Type.exists?(:FAIRY)
    end
    return ret
  end
end

class PokeBattle_Move_251 < PokeBattle_TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:SPECIAL_ATTACK, 1]
  end

  def pbAdditionalEffect(user,target)
    super
    return if target.damageState.substitute
    return unless @battle.pbRandom(100, user, target) < pbAdditionalEffectChance(user,target,20)
    target.pbBurn(user) if target.pbCanBurn?(user,false,self)
  end

  def ignoresReflect?
    return true;
  end

  def pbEffectGeneral(user)
    if user.pbOpposingSide.effects[PBEffects::LightScreen] > 0
      user.pbOpposingSide.effects[PBEffects::LightScreen] = 0
      @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::Reflect] > 0
      user.pbOpposingSide.effects[PBEffects::Reflect] = 0
      @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::AuroraVeil] > 0
      user.pbOpposingSide.effects[PBEffects::AuroraVeil] = 0
      @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", user.pbOpposingTeam))
    end
  end
end

class PokeBattle_Move_252 < PokeBattle_Move
  def pbAccuracyCheck(user,target)
    return false if target.isCommander?
    return true
  end

  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end

  def unusableInGravity?
    return true;
  end

  def pbMoveFailed?(user, targets)
    if user.effects[PBEffects::Ingrain] ||
      user.effects[PBEffects::SmackDown]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    user.effects[PBEffects::MagnetRise] = 1000
    @battle.pbDisplay(_INTL("{1} levitated!", user.pbThis))
  end

  def pbAdditionalEffect(user,target)
    return if target.fainted? || target.damageState.substitute
    return if target.effects[PBEffects::MeanLook]>=0
    return if Settings::MORE_TYPE_EFFECTS && target.pbHasType?(:GHOST)
    return unless target.pbHasType?(:STEEL)
    target.effects[PBEffects::MeanLook] = user.index
    @battle.pbDisplay(_INTL("{1} can no longer escape!",target.pbThis))
  end
end

class PokeBattle_Move_253 < PokeBattle_Move
  def pbBaseDamage(baseDmg, user, target)
    baseDmg *= 1.5 if !user.pbHasType?(:PSYCHIC)
    return baseDmg
  end

  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end

  def pbGetDefenseStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    defensestage = target.stages[:DEFENSE] + 6
    defense = target.defense*stageMul[defensestage]/stageDiv[defensestage]
    spdefstage = target.stages[:SPECIAL_DEFENSE] + 6
    spdef = target.spdef*stageMul[spdefstage]/stageDiv[spdefstage]
    if defense > spdef
      return target.defense, target.stages[:DEFENSE] + 6
    end
    return target.spdef, target.stages[:SPECIAL_DEFENSE] + 6
  end
end

class PokeBattle_Move_254 < PokeBattle_RecoilMove
  def pbRecoilDamage(user,target)
    return (target.damageState.totalHPLost/3.0).round
  end

  def pbEffectGeneral(user)
    user.pbRaiseStatStage(:ATTACK,1,user)
    user.pbRaiseStatStage(:DEFENSE,1,user)
    user.pbRaiseStatStage(:SPECIAL_ATTACK,1,user)
    user.pbRaiseStatStage(:SPECIAL_DEFENSE,1,user)
    user.pbRaiseStatStage(:SPEED,1,user)
  end
end

class PokeBattle_Move_255 < PokeBattle_StatDownMove
  def initialize(battle, move)
    super
    @statDown = [:SPECIAL_ATTACK, 1]
  end
end

class PokeBattle_Move_256 < PokeBattle_BurnMove
  def pbGetAttackStats(user, target)
    return user.speed, user.stages[:SPEED] + 6
  end
end

class PokeBattle_Move_257 < PokeBattle_Move_047
  def pbGetAttackStats(user, target)
    return user.attack, user.stages[:ATTACK] + 6
  end

  def pbEffectGeneral(user)
    @battle.pbStartWeather(user,:Rain,true,false)
  end
end

class PokeBattle_Move_258 < PokeBattle_Move_03C
  def pbAdditionalEffect(user,target)
    return if target.damageState.substitute
    target.pbBurn(user) if target.pbCanBurn?(user,false,self)
  end
end

class PokeBattle_Move_259 < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    chance = pbAdditionalEffectChance(user, target, 100)
    chance2 = pbAdditionalEffectChance(user, target, 10)
    return if chance == 0 && chance2 == 0
    if @battle.pbRandom(100, user, target) < chance
      target.pbLowerStatStage(:ACCURACY,1,user) if target.pbCanLowerStatStage?(:ACCURACY,user,self)
    end
    if @battle.pbRandom(100, user, target) < chance2
      target.pbLowerStatStage(:SPECIAL_DEFENSE,1,user) if target.pbCanLowerStatStage?(:SPECIAL_DEFENSE,user,self)
    end
  end
end

class PokeBattle_Move_260 < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    return if user.pbOpposingSide.effects[PBEffects::StealthRock]
    user.pbOpposingSide.effects[PBEffects::StealthRock] = true
    @battle.pbDisplay(_INTL("Pointed stones float in the air around {1}!",
                            user.pbOpposingTeam(true)))
  end
end

class PokeBattle_Move_261 < PokeBattle_Move_14C
  def healingMove?;       return true; end

  def pbEffectGeneral(user)
    super
    amt = pbHealAmount(user)
    user.pbRecoverHP(amt)
    @battle.pbDisplay(_INTL("{1}'s HP was restored.",user.pbThis))
  end

  def pbOnStartUse(user,targets)
    case @battle.pbWeather
    when :Sun, :HarshSun
      @healAmount = (user.totalhp*2/3.0).round
    when :None, :StrongWinds
      @healAmount = (user.totalhp/2.0).round
    else
      @healAmount = (user.totalhp/4.0).round
    end
  end

  def pbHealAmount(user)
    return @healAmount
  end
end

class PokeBattle_Move_262 < PokeBattle_Move
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 3;    end
end

class PokeBattle_Move_263 < PokeBattle_Move_0D2
  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::NORMAL_EFFECTIVE_ONE if defType == :FAIRY
    return super
  end
end

class PokeBattle_Move_264 < PokeBattle_Move_043
  def ignoresReflect?
    return true;
  end

  def pbEffectGeneral(user)
    if user.pbOpposingSide.effects[PBEffects::LightScreen] > 0
      user.pbOpposingSide.effects[PBEffects::LightScreen] = 0
      @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::Reflect] > 0
      user.pbOpposingSide.effects[PBEffects::Reflect] = 0
      @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::AuroraVeil] > 0
      user.pbOpposingSide.effects[PBEffects::AuroraVeil] = 0
      @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", user.pbOpposingTeam))
    end
  end
end

class PokeBattle_Move_265 < PokeBattle_Move_0D5
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbMoveFailed?(user, targets)
    if !user.canChangeType?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbFailsAgainstTarget?(user, target)
    if user.pbTypes == target.pbTypes || target.pbTypes.length == 0 || !target.canChangeType?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    user.pbChangeTypes(target)
    @battle.pbDisplay(_INTL("{1} transformed into the {2}'s types!", user.pbThis, target.pbThis))
    target.pbChangeTypes(:FIRE)
    target.effects[PBEffects::BurnUp] = true
  end
end

class PokeBattle_Move_266 < PokeBattle_BurnMove
  def pbCritialOverride(user,target); return 1; end
end

class PokeBattle_Move_267 < PokeBattle_TargetMultiStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 1, :SPECIAL_DEFENSE, 1]
  end
end

class PokeBattle_Move_268 < PokeBattle_BurnMove
  def multiHitMove?
    return true;
  end

  def pbNumHits(user, targets)
    ; return 2;
  end
end

class PokeBattle_Move_269 < PokeBattle_Move
  def pbCritialOverride(user,target); return target.isMegad?; end
end

class PokeBattle_Move_270 < PokeBattle_Move
  def pbEffectGeneral(user)
    user.effects[PBEffects::HyperBeam] = 2
    user.currentMove = @id
    return if user.pbOpposingSide.effects[PBEffects::GmaxWildfire] > 0
    @battle.applyEffect(user, user.pbOpposingSide, :GmaxWildfire, 4)
    @battle.pbDisplay("The opposing Pokemon were surrounded by fire!")
  end
end

class PokeBattle_Move_271 < PokeBattle_BurnMove
  def pbEffectGeneral(user)
    @battle.pbStartWeather(user,:Sun,true,false)
  end
end

class PokeBattle_Move_272 < PokeBattle_Move
  def pbCritialOverride(user,target); return target.isTerastallized?; end
end

class PokeBattle_Move_273 < PokeBattle_Move
  def pbCritialOverride(user,target); return target.isDynamaxed?; end
end

class PokeBattle_Move_274 < PokeBattle_Move
  def pbCritialOverride(user,target); return target.pbHasType?(:DRAGON); end

  def pbEffectAfterAllHits(user, target)
    return if !target.damageState.fainted
    return if !target.pbHasType?(:DRAGON)
    return if !user.pbCanRaiseStatStage?(:SPEED, user, self)
    user.pbRaiseStatStage(:SPEED, 1, user)
  end
end

class PokeBattle_Move_275 < PokeBattle_Move
  def pbAdditionalEffect(user,target)
    target.pbResetStatStages
    @battle.pbDisplay(_INTL("{1}'s stat changes were eliminated!", target.pbThis))
    return if target.damageState.substitute
    return unless @battle.pbRandom(100, user, target) < pbAdditionalEffectChance(user, target, 20)
    target.pbBurn if target.pbCanBurn?(user,false,self)
  end
end

class PokeBattle_Move_276 < PokeBattle_Move
  def pbBaseDamage(baseDmg, user, target)
    baseDmg += 50 if target.isTerastallized?
    return baseDmg
  end

  def hitsFlyingTargets?
    return true;
  end

  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::NORMAL_EFFECTIVE_ONE if moveType == :GROUND && defType == :FLYING && !target.isFusionOf(:FANROTOM)
    return super
  end
end

class PokeBattle_Move_277 < PokeBattle_Move
  def pbBaseAccuracy(user, target)
    return 0 if @battle.pbWeather != :None
    return super
  end

  def pbAdditionalEffect(user,target)
    @battle.pbDisplay(_INTL("The Tailwind blew from behind {1}!", user.pbTeam(true)))
    @battle.applyEffect(user, user.pbOwnSide, :Tailwind, 4)
  end
end

class PokeBattle_Move_278 < PokeBattle_StatDownMove
  def initialize(battle, move)
    super
    @statDown = [:ATTACK, 2]
  end

  def pbCritialOverride(user,target); return target.pbHasType?(:DRAGON); end

  def ignoresReflect?
    return true;
  end

  def pbEffectGeneral(user)
    if user.pbOpposingSide.effects[PBEffects::LightScreen] > 0
      user.pbOpposingSide.effects[PBEffects::LightScreen] = 0
      @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::Reflect] > 0
      user.pbOpposingSide.effects[PBEffects::Reflect] = 0
      @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::AuroraVeil] > 0
      user.pbOpposingSide.effects[PBEffects::AuroraVeil] = 0
      @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", user.pbOpposingTeam))
    end
  end
end

class PokeBattle_Move_279 < PokeBattle_Move
  def pbCritialOverride(user,target); return target.pbHasType?(:DRAGON); end

  def pbEffectAfterAllHits(user, target)
    return if !target.damageState.fainted
    return if !target.pbHasType?(:DRAGON)
    user.pbRaiseStatStage(:ATTACK, 1, user)
    user.pbRaiseStatStage(:DEFENSE, 1, user)
    user.pbRaiseStatStage(:SPECIAL_ATTACK, 1, user)
    user.pbRaiseStatStage(:SPECIAL_DEFENSE, 1, user)
    user.pbRaiseStatStage(:SPEED, 1, user)
  end
end

class PokeBattle_Move_280 < PokeBattle_Move
  def pbCritialOverride(user,target); return target.pbHasType?(:DRAGON); end
end

class PokeBattle_Move_281 < PokeBattle_TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 1]
  end

  def multiHitMove?; return true; end

  def pbNumHits(user,targets)
    hitChances = [2,2,3,3,4,5]
    hitChances = [4,5] if user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
    r = @battle.pbRandom(hitChances.length, user, targets, false)
    r = hitChances.length-1 if user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM])
    return hitChances[r]
  end
end

class PokeBattle_Move_282 < PokeBattle_Move
  def pbCritialOverride(user,target); return 1; end

  def pbEffectAfterAllHits(user, target)
    return if !target.damageState.fainted
    return if !user.pbCanRaiseStatStage?(:ATTACK, user, self)
    user.pbRaiseStatStage(:ATTACK, 1, user)
  end

  def pbCrashDamage(user)
    return if !user.pbCanLowerStatStage?(:DEFENSE, user, self)
    user.pbLowerStatStage(:DEFENSE, 1, user)
  end
end

class PokeBattle_Move_283 < PokeBattle_Move
  def pbAdditionalEffect(user,target)
    @battle.eachSameSideBattler(user) do |b|
      b.pbRaiseStatStage(:ATTACK,1,user)
    end
  end
end

class PokeBattle_Move_284 < PokeBattle_Move
  def flinchingMove?
    return true;
  end

  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    chance = pbAdditionalEffectChance(user, target, 20)
    chance2 = pbAdditionalEffectChance(user, target, 10)
    return if chance == 0 && chance2 == 0
    if @battle.pbRandom(100, user, target) < chance
      target.pbFreeze(user) if target.pbCanFreeze?(user, false, self)
    end
    target.pbFlinch(user) if @battle.pbRandom(100, user, target) < chance2
  end

  def ignoresReflect?
    return true;
  end

  def pbEffectGeneral(user)
    if user.pbOpposingSide.effects[PBEffects::LightScreen] > 0
      user.pbOpposingSide.effects[PBEffects::LightScreen] = 0
      @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::Reflect] > 0
      user.pbOpposingSide.effects[PBEffects::Reflect] = 0
      @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::AuroraVeil] > 0
      user.pbOpposingSide.effects[PBEffects::AuroraVeil] = 0
      @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", user.pbOpposingTeam))
    end
  end
end

class PokeBattle_Move_285 < PokeBattle_Move
  def initialize(battle, move)
    super
    @statUp = [:ATTACK, 1, :DEFENSE, 1, :SPECIAL_ATTACK, 1, :SPECIAL_DEFENSE, 1]
    @statDown = [:SPEED, 1]
  end

  def pbMoveFailed?(user, targets)
    failed = true
    for i in 0...@statUp.length / 2
      if user.pbCanRaiseStatStage?(@statUp[i * 2], user, self)
        failed = false; break
      end
    end
    for i in 0...@statDown.length / 2
      if user.pbCanLowerStatStage?(@statDown[i * 2], user, self)
        failed = false; break
      end
    end
    if failed
      @battle.pbDisplay(_INTL("{1}'s stats can't be changed further!", user.pbThis))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    showAnim = true
    for i in 0...@statDown.length / 2
      next if !user.pbCanLowerStatStage?(@statDown[i * 2], user, self)
      if user.pbLowerStatStage(@statDown[i * 2], @statDown[i * 2 + 1], user, showAnim)
        showAnim = false
      end
    end
    showAnim = true
    for i in 0...@statUp.length / 2
      next if !user.pbCanRaiseStatStage?(@statUp[i * 2], user, self)
      if user.pbRaiseStatStage(@statUp[i * 2], @statUp[i * 2 + 1], user, showAnim)
        showAnim = false
      end
    end
  end
end

class PokeBattle_Move_286 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if user.effects[PBEffects::Substitute] > 0 || user.effects[PBEffects::RedstoneCube] > 0
      @battle.pbDisplay(_INTL("{1} already has a substitute!", user.pbThis))
      return true
    end
    @subLife = user.totalhp / 4
    @subLife = 1 if @subLife < 1
    lifecost = user.totalhp / 3
    lifecost = 1 if lifecost < 1
    if user.hp <= lifecost
      @battle.pbDisplay(_INTL("But it does not have enough HP left to make a substitute!"))
      return true
    end
    return false
  end

  def pbOnStartUse(user, targets)
    lifecost = user.totalhp / 3
    lifecost = 1 if lifecost < 1
    user.pbReduceHP(lifecost, false, false)
    user.pbItemHPHealCheck
  end

  def pbEffectGeneral(user)
    user.effects[PBEffects::Trapping] = 0
    user.effects[PBEffects::TrappingMove] = nil
    user.effects[PBEffects::Substitute] = @subLife
    @battle.pbDisplay(_INTL("{1} put in a substitute!", user.pbThis))
    @battle.scene.pbChangePokemon(user,Pokemon.new(:PLACEHOLDER1, 1))
  end
end

class PokeBattle_Move_287 < PokeBattle_FreezeMove
  def pbEffectAfterAllHits(user, target)
    return if !target.damageState.fainted
    return if !user.pbCanRaiseStatStage?(:ATTACK, user, self)
    user.pbRaiseStatStage(:ATTACK, 1, user)
  end
end

class PokeBattle_Move_288 < PokeBattle_TargetMultiStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 1, :SPECIAL_DEFENSE, 1]
  end

  def pbEffectAfterAllHits(user, target)
    return if !target.damageState.fainted
    return if !user.pbCanRaiseStatStage?(:SPEED, user, self)
    user.pbRaiseStatStage(:SPEED, 1, user)
  end
end

class PokeBattle_Move_289 < PokeBattle_FreezeMove
  def pbEffectAgainstTarget(user,target)
    if @battle.wildBattle? && target.level<=user.level && @battle.canRun &&
       ((target.effects[PBEffects::Substitute]==0 || target.effects[PBEffects::RedstoneCube]==0) || ignoresSubstitute?(user))
      @battle.decision = 3
    end
  end

  def pbSwitchOutTargetsEffect(user,targets,numHits,switchedBattlers)
    return if @battle.wildBattle?
    return if user.fainted? || numHits==0
    roarSwitched = []
    targets.each do |b|
      next if b.isDynamaxed?
      next if b.fainted? || b.damageState.unaffected || b.damageState.substitute
      next if switchedBattlers.include?(b.index)
      next if b.effects[PBEffects::Ingrain]
      next if b.hasActiveAbility?(:SUCTIONCUPS) && !@battle.moldBreaker
      newPkmn = @battle.pbGetReplacementPokemonIndex(b.index,true)   # Random
      next if newPkmn<0
      @battle.pbRecallAndReplace(b.index, newPkmn, true)
      @battle.pbDisplay(_INTL("{1} was dragged out!",b.pbThis))
      @battle.pbClearChoice(b.index)   # Replacement Pokémon does nothing this round
      switchedBattlers.push(b.index)
      roarSwitched.push(b.index)
    end
    if roarSwitched.length>0
      @battle.moldBreaker = false if roarSwitched.include?(user.index)
      @battle.pbPriority(true).each do |b|
        b.pbEffectsOnSwitchIn(true) if roarSwitched.include?(b.index)
      end
    end
  end
end

class PokeBattle_Move_290 < PokeBattle_BurnMove
  def pbBaseAccuracy(user, target)
    return 0 if @battle.pbWeather != :None
    return super
  end
end

class PokeBattle_Move_291 < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    case @battle.pbRandom(2)
    when 0 then
      target.pbFreeze(user) if target.pbCanFreeze?(user, false, self)
    when 1 then
      target.pbParalyze(user) if target.pbCanParalyze?(user, false, self)
    end
  end
end

class PokeBattle_Move_292 < PokeBattle_MultiStatUpMove
  def initialize(battle, move)
    super
    @statUp = [:ATTACK, 1, :DEFENSE, 2, :SPECIAL_ATTACK, 1]
  end
end

class PokeBattle_Move_293 < PokeBattle_TargetMultiStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 1, :SPEED, 1]
  end

  def pbAdditionalEffect(user,target)
    super
    return if target.damageState.substitute
    chance = pbAdditionalEffectChance(user, target, 10)
    return if chance == 0
    if @battle.pbRandom(100, user, target) < chance
      target.pbFreeze(user) if target.pbCanFreeze?(user,false,self)
    end
  end
end

class PokeBattle_Move_294 < PokeBattle_Move
  def pbCalcAccuracyMultipliers(user,target,multipliers)
    super
    modifiers[:evasion_stage] = 0
  end

  def pbGetDefenseStats(user,target)
    ret1, _ret2 = super
    return ret1, 6 
  end

  def pbGetAttackStats(user, target)
    ret1, _ret2 = super
    return ret1, 6
  end

  def pbEffectAfterAllHits(user, target)
    return if user.fainted? || target.damageState.unaffected
    if user.effects[PBEffects::Trapping] > 0
      trapMove = GameData::Move.get(user.effects[PBEffects::TrappingMove]).name
      trapUser = @battle.battlers[user.effects[PBEffects::TrappingUser]]
      @battle.pbDisplay(_INTL("{1} got free of {2}'s {3}!", user.pbThis, trapUser.pbThis(true), trapMove))
      user.effects[PBEffects::Trapping] = 0
      user.effects[PBEffects::TrappingMove] = nil
      user.effects[PBEffects::TrappingUser] = -1
    end
    if user.effects[PBEffects::LeechSeed] >= 0
      user.effects[PBEffects::LeechSeed] = -1
      @battle.pbDisplay(_INTL("{1} shed Leech Seed!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::StealthRock]
      user.pbOwnSide.effects[PBEffects::StealthRock] = false
      @battle.pbDisplay(_INTL("{1} blew away stealth rocks!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::Spikes] > 0
      user.pbOwnSide.effects[PBEffects::Spikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::ToxicSpikes] > 0
      user.pbOwnSide.effects[PBEffects::ToxicSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away poison spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::FlameSpikes] > 0
      user.pbOwnSide.effects[PBEffects::FlameSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away flame spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::FrostSpikes] > 0
      user.pbOwnSide.effects[PBEffects::FrostSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away frost spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::ChargeStones]
      user.pbOwnSide.effects[PBEffects::ChargeStones] = false
      @battle.pbDisplay(_INTL("{1} blew away charge stones!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::StickyWeb]
      user.pbOwnSide.effects[PBEffects::StickyWeb] = false
      @battle.pbDisplay(_INTL("{1} blew away sticky webs!", user.pbThis))
    end
  end
end

class PokeBattle_Move_295 < PokeBattle_Move
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 2;    end

  def pbInitialEffect(user,targets,hitNum)
    if hitNum == 1
      @calcType = :FIRE
      @category = 0
    else
      @calcType = :ICE
      @category = 1
    end
  end
end

class PokeBattle_Move_296 < PokeBattle_Move
  def pbCritialOverride(user,target); return 1; end

  def pbFailsAgainstTarget?(user,target)
    if target.raid
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
  end

  def pbEffectAfterAllHits(user,target)
    return if @battle.wildBattle? && user.opposes?   # Wild Pokémon can't knock off
    return if user.fainted?
    return if target.damageState.unaffected || target.damageState.substitute
    return if !target.item || target.unlosableItem?(target.item)
    return if target.hasActiveAbility?([:STICKYHOLD, :EONBOOST]) && !@battle.moldBreaker
    itemName = target.itemName
    target.pbRemoveItem(false)
    @battle.pbDisplay(_INTL("{1} dropped its {2}!",target.pbThis,itemName))
  end
end

class PokeBattle_Move_297 < PokeBattle_Move
  def pbChangeUsageCounters(user, specialUsage)
    super
    @battle.moldBreaker = true if !specialUsage
  end

  def pbGetDefenseStats(user,target)
    ret1, ret2 = super
    return ret1 / 2, ret2
  end
end

class PokeBattle_Move_298 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    hpLoss = [user.totalhp / 3, 1].max
    if user.hp <= hpLoss
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return true if !user.pbCanRaiseStatStage?(:ATTACK, user, self, true) &&
    !user.pbCanRaiseStatStage?(:DEFENSE, user, self, true) &&
    !user.pbCanRaiseStatStage?(:SPECIAL_ATTACK, user, self, true) &&
    !user.pbCanRaiseStatStage?(:SPECIAL_DEFENSE, user, self, true)
    return false
  end

  def pbEffectGeneral(user)
    hpLoss = [user.totalhp / 3, 1].max
    user.pbReduceHP(hpLoss, false)
    user.pbRaiseStatStage(:ATTACK,2,user)
    user.pbRaiseStatStage(:DEFENSE,1,user)
    user.pbRaiseStatStage(:SPECIAL_ATTACK,2,user)
    user.pbRaiseStatStage(:SPECIAL_DEFENSE,1,user)
    user.pbItemHPHealCheck
  end
end

class PokeBattle_Move_299 < PokeBattle_MultiStatUpMove
  def initialize(battle, move)
    super
    @statUp = [:ATTACK, 1, :DEFENSE, 1, :SPECIAL_ATTACK, 1, :SPECIAL_DEFENSE, 1, :SPEED, 1]
  end

  def pbCalcTypeMod(movetype,user,target,tera=nil)
    return Effectiveness::SUPER_EFFECTIVE_ONE
  end
end

class PokeBattle_Move_300 < PokeBattle_PoisonMove
  def pbEffectAgainstTarget(user,target)
    return if target.fainted? || target.damageState.substitute
    return if target.effects[PBEffects::Trapping]>0
    # Set trapping effect duration and info
    if user.hasActiveItem?(:GRIPCLAW)
      target.effects[PBEffects::Trapping] = (Settings::MECHANICS_GENERATION >= 5) ? 8 : 6
    else
      target.effects[PBEffects::Trapping] = 5+@battle.pbRandom(2, user, target)
    end
    target.effects[PBEffects::TrappingMove] = @id
    target.effects[PBEffects::TrappingUser] = user.index
    # Message
    msg = _INTL("{1} was squeezed by {2}!",target.pbThis,user.pbThis(true))
    @battle.pbDisplay(msg)
  end
end

class PokeBattle_Move_301 < PokeBattle_Move
  def pbFailsAgainstTarget?(user,target)
    if target.isDynamaxed?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbBaseDamage(baseDmg,user,target)
    ret = 20
    weight = target.pbWeight
    if weight>=2000;    ret = 120
    elsif weight>=1000; ret = 100
    elsif weight>=500;  ret = 80
    elsif weight>=250;  ret = 60
    elsif weight>=100;  ret = 40
    end
    return ret
  end

  def ignoresReflect?
    return true;
  end

  def pbEffectGeneral(user)
    if user.pbOpposingSide.effects[PBEffects::LightScreen] > 0
      user.pbOpposingSide.effects[PBEffects::LightScreen] = 0
      @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::Reflect] > 0
      user.pbOpposingSide.effects[PBEffects::Reflect] = 0
      @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::AuroraVeil] > 0
      user.pbOpposingSide.effects[PBEffects::AuroraVeil] = 0
      @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", user.pbOpposingTeam))
    end
  end
end

class PokeBattle_Move_302 < PokeBattle_TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:SPEED, 1]
  end

  def pbFailsAgainstTarget?(user,target)
    return (!target.pbCanSleep?(user,true,self)) && super
  end

  def pbEffectAgainstTarget(user,target)
    super
    target.pbSleep
  end
end

class PokeBattle_Move_303 < PokeBattle_PoisonMove
  def initialize(battle, move)
    super
    @toxic = true
  end

  def flinchingMove?; return true; end

  def pbAdditionalEffect(user,target)
    super
    return if target.damageState.substitute
    chance = pbAdditionalEffectChance(user, target, 20)
    return if chance == 0
    target.pbFlinch(user) if @battle.pbRandom(100, user, target) < chance
  end
end

class PokeBattle_Move_304 < PokeBattle_TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:SPECIAL_DEFENSE, 1]
  end

  def multiHitMove?; return true; end

  def pbNumHits(user,targets)
    hitChances = [2,2,3,3,4,5]
    hitChances = [4,5] if user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
    r = @battle.pbRandom(hitChances.length, user, targets, false)
    r = hitChances.length-1 if user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM])
    return hitChances[r]
  end
end

class PokeBattle_Move_305 < PokeBattle_FixedDamageMove
  def pbAddTarget(targets, user)
    t = user.effects[PBEffects::CounterTarget]
    t += user.effects[PBEffects::MirrorCoatTarget]
    return if t < 0 || !user.opposes?(t)
    user.pbAddTarget(targets, user, @battle.battlers[t], self, false)
  end

  def pbMoveFailed?(user, targets)
    if targets.length == 0
      @battle.pbDisplay(_INTL("But there was no target..."))
      return true
    end
    return false
  end

  def pbFixedDamage(user, target)
    dmg = user.effects[PBEffects::Counter] * 2
    dmg += user.effects[PBEffects::MirrorCoat] * 2
    dmg = 1 if dmg == 0
    return dmg
  end
end

class PokeBattle_Move_306 < PokeBattle_TargetMultiStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 2, :SPECIAL_DEFENSE, 2]
  end
end


class PokeBattle_Move_307 < PokeBattle_Move
  def ignoresSubstitute?(user); return true; end

  def pbFailsAgainstTarget?(user, target)
    return false if damagingMove?
    return true if !target.pbCanAttract?(user) && target.effects[PBEffects::Taunt]>0
    return true if pbMoveFailedAromaVeil?(user, target)
    return false
  end

  def pbEffectAgainstTarget(user, target)
    return if damagingMove?
    target.pbAttract(user)
    return if target.hasActiveAbility?(:OBLIVIOUS) && !@battle.moldBreaker
    target.effects[PBEffects::Taunt] = 4
    @battle.pbDisplay(_INTL("{1} fell for the taunt!",target.pbThis))
    target.pbItemStatusCureCheck
  end

  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    target.pbAttract(user) if target.pbCanAttract?(user, false)
  end
end

class PokeBattle_Move_308 < PokeBattle_Move
  def pbCritialOverride(user,target); return [:Sun, :HarshSun].include?(@battle.pbWeather); end
end

class PokeBattle_Move_309 < PokeBattle_Move_0C4
  def pbAdditionalEffect(user)
    @battle.pbStartTerrain(user, :Grassy)
  end
end

class PokeBattle_Move_310 < PokeBattle_Move
  def healingMove?
    return true;
  end

  def pbEffectAgainstTarget(user, target)
    return if target.damageState.hpLost <= 0
    hpGain = (target.damageState.hpLost * 0.3).round
    hpGain = (target.damageState.hpLost * 0.6).round if [:Sun, :HarshSun].include?(@battle.pbWeather) || @battle.field.terrain == :Grassy
    user.pbRecoverHPFromDrain(hpGain, target)
  end
end

class PokeBattle_Move_311 < PokeBattle_StatDownMove
  def initialize(battle, move)
    super
    @statDown = [:ATTACK, 1, :DEFENSE, 1]
  end

  def pbMoveFailed?(user, targets)
    if user.pbOpposingSide.effects[PBEffects::Spikes] >= 3 && statusMove?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    return if user.pbOpposingSide.effects[PBEffects::Spikes] >= 3
    user.pbOpposingSide.effects[PBEffects::Spikes] += 1
    @battle.pbDisplay(_INTL("Spikes were scattered all around {1}'s feet!",
                            user.pbOpposingTeam(true)))
  end
end

class PokeBattle_Move_312 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if user.pbOpposingSide.effects[PBEffects::Spikes] >= 3 && statusMove? && @battle.field.terrain == :Grassy
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    @battle.pbStartTerrain(user, :Grassy)
    user.pbOpposingSide.effects[PBEffects::Spikes] += 1
    @battle.pbDisplay(_INTL("Spikes were scattered all around {1}'s feet!",
                            user.pbOpposingTeam(true)))
  end
end

class PokeBattle_Move_313 < PokeBattle_Move
  def healingMove?
    return true;
  end

  def pbEffectAgainstTarget(user, target)
    return if target.damageState.hpLost <= 0
    hpGain = (target.damageState.hpLost * 0.5).round
    user.pbRecoverHPFromDrain(hpGain, target)
  end

  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    target.pbAttract(user) if target.pbCanAttract?(user, false)
  end
end

class PokeBattle_Move_314 < PokeBattle_TargetMultiStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 1, :SPECIAL_DEFENSE, 1]
  end

  def pbEffectAgainstTarget(user,target)
    super
    target.pbAttract(user) if target.pbCanAttract?(user, false)
    return if target.fainted? || target.damageState.substitute
    return if target.effects[PBEffects::Trapping]>0
    # Set trapping effect duration and info
    target.effects[PBEffects::Trapping] = 1000
    target.effects[PBEffects::TrappingMove] = @id
    target.effects[PBEffects::TrappingUser] = user.index
    # Message
    msg = _INTL("{1} was squeezed by {2}!",target.pbThis,user.pbThis(true))
    @battle.pbDisplay(msg)
  end
end

class PokeBattle_Move_315 < PokeBattle_Move
  def ignoresReflect?
    return true;
  end

  def pbEffectGeneral(user)
    if user.pbOpposingSide.effects[PBEffects::LightScreen] > 0
      user.pbOpposingSide.effects[PBEffects::LightScreen] = 0
      @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::Reflect] > 0
      user.pbOpposingSide.effects[PBEffects::Reflect] = 0
      @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::AuroraVeil] > 0
      user.pbOpposingSide.effects[PBEffects::AuroraVeil] = 0
      @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", user.pbOpposingTeam))
    end
  end

  def pbAdditionalEffect(user, target)
    return if target.effects[PBEffects::LeechSeed]>=0
    return if target.pbHasType?(:GRASS)
    return if target.effects[PBEffects::Substitute]>0 || target.effects[PBEffects::RedstoneCube]>0
    target.effects[PBEffects::LeechSeed] = user.index
    @battle.pbDisplay(_INTL("{1} was seeded!",target.pbThis))
  end
end

class PokeBattle_Move_316 < PokeBattle_Move_06C
  def pbEffectAgainstTarget(user, target)
    target.pbPoison(user,nil,@toxic) if target.pbCanPoison?(user, true, self)
    target.pbAttract(user) if target.pbCanAttract?(user)
    return if target.hasActiveAbility?(:OBLIVIOUS) && !@battle.moldBreaker
    target.effects[PBEffects::Taunt] = 4
    @battle.pbDisplay(_INTL("{1} fell for the taunt!",target.pbThis))
    target.pbItemStatusCureCheck
  end
end

class PokeBattle_Move_317 < PokeBattle_Move
  def pbAdditionalEffect(user,target)
    return if target.damageState.substitute
    target.pbSleep if target.pbCanSleep?(user,false,self)
  end

  def pbEffectGeneral(user)
    return if !user.pbCanLowerStatStage?(:SPECIAL_DEFENSE,user,self)
    user.pbLowerStatStage(:SPECIAL_DEFENSE,2,user)
  end
end

class PokeBattle_Move_318 < PokeBattle_Move_06C
  def pbEffectAgainstTarget(user,target)
    target.effects[PBEffects::PerishSong]     = 4
    target.effects[PBEffects::PerishSongUser] = user.index
  end

  def pbEffectGeneral(user)
    @battle.pbStartTerrain(user, :Misty)
  end
end

class PokeBattle_Move_319 < PokeBattle_StatDownMove
  def initialize(battle, move)
    super
    @statDown = [:SPECIAL_ATTACK, 2]
  end

  def healingMove?
    return true;
  end

  def pbEffectAgainstTarget(user, target)
    return if target.damageState.hpLost <= 0
    hpGain = (target.damageState.hpLost * 0.5).round
    user.pbRecoverHPFromDrain(hpGain, target)
  end
end

class PokeBattle_Move_320 < PokeBattle_StatUpMove
  def initialize(battle, move)
    super
    @statUp = [:ATTACK, 3]
  end
end

class PokeBattle_Move_321 < PokeBattle_TargetMultiStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 1, :SPECIAL_DEFENSE, 1]
  end

  def pbInitialEffect(user,targets,hitNum)
    if [:LATIAS, :LATIOS, :B378H379, :B379H378].include?(user.pokemon.species)
      user.pokemon.setOriginalForm
      @battle.pbMegaEvolve(user.index, true)
    end
  end
end

class PokeBattle_Move_322 < PokeBattle_TargetMultiStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:ATTACK, 1, :SPECIAL_ATTACK, 1, :EVASION]
  end

  def pbInitialEffect(user,targets,hitNum)
    if [:LATIAS, :LATIOS, :B378H379, :B379H378].include?(user.pokemon.species)
      user.pokemon.setOriginalForm
      @battle.pbMegaEvolve(user.index, true)
    end
  end

  def pbEffectAgainstTarget(user, target)
    if target.pbOwnSide.effects[PBEffects::AuroraVeil] > 0
      target.pbOwnSide.effects[PBEffects::AuroraVeil] = 0
      @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", target.pbTeam))
    end
    if target.pbOwnSide.effects[PBEffects::LightScreen] > 0
      target.pbOwnSide.effects[PBEffects::LightScreen] = 0
      @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", target.pbTeam))
    end
    if target.pbOwnSide.effects[PBEffects::Reflect] > 0
      target.pbOwnSide.effects[PBEffects::Reflect] = 0
      @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", target.pbTeam))
    end
    if target.pbOwnSide.effects[PBEffects::Mist] > 0
      target.pbOwnSide.effects[PBEffects::Mist] = 0
      @battle.pbDisplay(_INTL("{1}'s Mist faded!", target.pbTeam))
    end
    if target.pbOwnSide.effects[PBEffects::Safeguard] > 0
      target.pbOwnSide.effects[PBEffects::Safeguard] = 0
      @battle.pbDisplay(_INTL("{1} is no longer protected by Safeguard!!", target.pbTeam))
    end
    if target.pbOwnSide.effects[PBEffects::StealthRock] ||
        target.pbOpposingSide.effects[PBEffects::StealthRock]
      target.pbOwnSide.effects[PBEffects::StealthRock] = false
      target.pbOpposingSide.effects[PBEffects::StealthRock] = false
      @battle.pbDisplay(_INTL("{1} blew away stealth rocks!", user.pbThis))
    end
    if target.pbOwnSide.effects[PBEffects::Spikes] > 0 ||
        target.pbOpposingSide.effects[PBEffects::Spikes] > 0
      target.pbOwnSide.effects[PBEffects::Spikes] = 0
      target.pbOpposingSide.effects[PBEffects::Spikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away spikes!", user.pbThis))
    end
    if target.pbOwnSide.effects[PBEffects::ToxicSpikes] > 0 ||
        target.pbOpposingSide.effects[PBEffects::ToxicSpikes] > 0
      target.pbOwnSide.effects[PBEffects::ToxicSpikes] = 0
      target.pbOpposingSide.effects[PBEffects::ToxicSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away poison spikes!", user.pbThis))
    end
    if target.pbOwnSide.effects[PBEffects::FlameSpikes] > 0 ||
        target.pbOpposingSide.effects[PBEffects::FlameSpikes] > 0
      target.pbOwnSide.effects[PBEffects::FlameSpikes] = 0
      target.pbOpposingSide.effects[PBEffects::FlameSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away flame spikes!", user.pbThis))
    end
    if target.pbOwnSide.effects[PBEffects::FrostSpikes] > 0 ||
        target.pbOpposingSide.effects[PBEffects::FrostSpikes] > 0
      target.pbOwnSide.effects[PBEffects::FrostSpikes] = 0
      target.pbOpposingSide.effects[PBEffects::FrostSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away frost spikes!", user.pbThis))
    end
    if target.pbOwnSide.effects[PBEffects::ChargeStones] ||
        target.pbOpposingSide.effects[PBEffects::ChargeStones]
      target.pbOwnSide.effects[PBEffects::ChargeStones] = false
      target.pbOpposingSide.effects[PBEffects::ChargeStones] = false
      @battle.pbDisplay(_INTL("{1} blew away charge stones!", user.pbThis))
    end
    if target.pbOwnSide.effects[PBEffects::StickyWeb] ||
        target.pbOpposingSide.effects[PBEffects::StickyWeb]
      target.pbOwnSide.effects[PBEffects::StickyWeb] = false
      target.pbOpposingSide.effects[PBEffects::StickyWeb] = false
      @battle.pbDisplay(_INTL("{1} blew away sticky webs!", user.pbThis))
    end
    if @battle.field.terrain != :None
      case @battle.field.terrain
      when :Electric
        @battle.pbDisplay(_INTL("The electricity disappeared from the battlefield."))
      when :Grassy
        @battle.pbDisplay(_INTL("The grass disappeared from the battlefield."))
      when :Misty
        @battle.pbDisplay(_INTL("The mist disappeared from the battlefield."))
      when :Psychic
        @battle.pbDisplay(_INTL("The weirdness disappeared from the battlefield."))
      end
      @battle.field.terrain = :None
    end
  end
end

class PokeBattle_Move_323 < PokeBattle_Move
  def pbInitialEffect(user,targets,hitNum)
    targets.each do |target|
      if pbCalcTypeMod(:ELECTRIC,user,target) > pbCalcTypeMod(@calcType,user,target)
        @calcType = :ELECTRIC
        break
      end
    end
  end
end

class PokeBattle_Move_324 < PokeBattle_Move
  def pbInitialEffect(user,targets,hitNum)
    targets.each do |target|
      if pbCalcTypeMod(:FIRE,user,target) > pbCalcTypeMod(@calcType,user,target)
        @calcType = :FIRE
        break
      end
    end
  end
end

class PokeBattle_Move_325 < PokeBattle_Move
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 3;    end

  def pbInitialEffect(user,targets,hitNum)
    if hitNum == 0
      case user.species
      when :VOCALLEEK
        hitNum = 0
      when :VOCALDRILL
        hitNum = 1
      when :VOCALCELL
        hitNum = 2
      end
    else
      case user.species
      when :VOCALLEEK
        hitNum = 1
        user.species = :VOCALDRILL
        user.pokemon.species = :VOCALDRILL
        user.playChangeFormAnimation("Shiny")
      when :VOCALDRILL
        hitNum = 2
        user.species = :VOCALCELL
        user.pokemon.species = :VOCALCELL
        user.playChangeFormAnimation("Shiny")
      when :VOCALCELL
        hitNum = 0
        user.species = :VOCALLEEK
        user.pokemon.species = :VOCALLEEK
        user.playChangeFormAnimation("Shiny")
      end
    end
    case hitNum
    when 0
      @calcType = :FAIRY
      stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
      stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
      attackstage = user.stages[:ATTACK] + 6
      attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
      spatkstage = user.stages[:SPECIAL_ATTACK] + 6
      spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
      if attack > spatk
        @category = 0
      else
        @category = 1
      end
    when 1
      @calcType = :STEEL
      @category = 0
    when 2
      @calcType = :ELECTRIC
      @category = 1
    end
  end
end

class PokeBattle_Move_326 < PokeBattle_Move
  def pbFailsAgainstTarget?(user,target)
    return !target.pbCanSleep?(user,true,self,true)
  end

  def pbEffectAgainstTarget(user,target)
    target.pbSleep
    target.pbAttract(user) if @battle.pbRandom(100, user, target) < 20 && target.pbCanAttract?(user, false)
    target.pbConfuse if @battle.pbRandom(100, user, target) < 20 && target.pbCanConfuse?(user,false,self)
    if @battle.pbRandom(100, user, target) < 20 && !(pbMoveFailedAromaVeil?(user,target) || (target.hasActiveAbility?(:OBLIVIOUS) && !@battle.moldBreaker))
      target.effects[PBEffects::Taunt] = 4
      @battle.pbDisplay(_INTL("{1} fell for the taunt!",target.pbThis))
    end
    if @battle.pbRandom(100, user, target) < 20
      target.effects[PBEffects::Nightmare] = true
      @battle.pbDisplay(_INTL("{1} began having a nightmare!", target.pbThis))
    end
    if @battle.pbRandom(100, user, target) < 20 && !(target.isDynamaxed? || pbMoveFailedAromaVeil?(user,target))
      target.effects[PBEffects::Torment] = true
      @battle.pbDisplay(_INTL("{1} was subjected to torment!",target.pbThis))
    end
    if @battle.pbRandom(100, user, target) < 20
      target.effects[PBEffects::Embargo] = 5
      @battle.pbDisplay(_INTL("{1} can't use items anymore!",target.pbThis))
    end
    if @battle.pbRandom(100, user, target) < 20 && !target.unstoppableAbility?
      target.effects[PBEffects::GastroAcid] = true
      target.effects[PBEffects::Truant] = false
      @battle.pbDisplay(_INTL("{1}'s Ability was suppressed!", target.pbThis))
      target.pbOnAbilityChanged(target.ability)
    end
    target.pbItemStatusCureCheck
  end
end

class PokeBattle_Move_327 < PokeBattle_ProtectMove
  def initialize(battle, move)
    super
    @effect = PBEffects::Obstruct
  end
end

class PokeBattle_Move_328 < PokeBattle_Move
  def pbMoveFailed?(user,targets)
    return true if !user.item || !user.item.is_berry?
    return !user.pbCanRaiseStatStage?(:DEFENSE,user,self,true)
  end

  def pbEffectGeneral(user)
    return if damagingMove?
    user.pbHeldItemTriggerCheck(user.item,false)
    user.pbRemoveItem
    user.pbRaiseStatStage(:DEFENSE,2,user)
  end
end

class PokeBattle_Move_329 < PokeBattle_SleepMove
  def pbGetAttackStats(user, target)
    return super unless user.hasActiveAbility?([:VOCALIZE, :VOCALOID])
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end

  def pbEndOfMoveUsageEffect(user, targets, numHits, switchedBattlers)
    return if numHits == 0
    return if user.fainted? || user.effects[PBEffects::Transform]
    return if !user.isFusionOf([:MELOETTA_A, :MELOETTA_P])
    return if user.hasActiveAbility?([:SHEERFORCE, :SHEERFORCEPLUS, :VOCALIZE, :VOCALOID])

    is_meloetta_A = user.isFusionOf(:MELOETTA_A)
    is_meloetta_P = user.isFusionOf(:MELOETTA_P)
    #reverse the fusion if it's a meloA and meloP fusion
    # There's probably a smarter way to do this but laziness lol
    if is_meloetta_A && is_meloetta_P
      body_id = user.pokemon.species_data.get_body_species()
      body_species = GameData::Species.get(body_id)
      if body_species == :MELOETTA_A
        changeSpeciesSpecific(user.pokemon,:B467H466)
      else
        changeSpeciesSpecific(user.pokemon,:B466H467)
      end
      if user.hasActiveAbility?(:KEYCHANGE)
        @battle.pbShowAbilitySplash(user)
        user.pbRaiseStatStage(:ATTACK,1,user)
        user.pbRaiseStatStage(:SPEED,1,user)
        user.pbRaiseStatStage(:SPECIAL_ATTACK,1,user)
        user.pbRaiseStatStage(:SPECIAL_DEFENSE,1,user)
        @battle.pbHideAbilitySplash(user)
      end
      user.playChangeFormAnimation("Shiny")
    else
      user.changeSpecies(user.pokemon, :MELOETTA_A, :MELOETTA_P, "Shiny") if is_meloetta_A
      user.changeSpecies(user.pokemon, :MELOETTA_P, :MELOETTA_A, "Shiny") if is_meloetta_P
      if user.hasActiveAbility?(:KEYCHANGE)
        @battle.pbShowAbilitySplash(user)
        user.pbRaiseStatStage(:ATTACK,1,user) if is_meloetta_P
        user.pbRaiseStatStage(:SPEED,1,user) if is_meloetta_P
        user.pbRaiseStatStage(:SPECIAL_ATTACK,1,user) if is_meloetta_A
        user.pbRaiseStatStage(:SPECIAL_DEFENSE,1,user) if is_meloetta_A
        @battle.pbHideAbilitySplash(user)
      end
    end
  end
  def pbCritialOverride(user,target); return user.hasActiveAbility?([:VOCALIZE,:VOCALOID]); end
end

class PokeBattle_Move_330 < PokeBattle_PoisonMove
  def pbBaseDamage(baseDmg, user, target)
    if target.pbHasAnyStatus? &&
      ((target.effects[PBEffects::Substitute] == 0 && target.effects[PBEffects::RedstoneCube] == 0) || ignoresSubstitute?(user))
      baseDmg *= 2
    end
    return baseDmg
  end
end

class PokeBattle_Move_331 < PokeBattle_Move
  def pbBaseDamage(baseDmg, user, target)
    if @battle.pbRandom(100, user, target) < 30
      @battle.pbDisplay(_INTL("{1} is going all out with this attack!", user.pbThis))
      baseDmg *= 2
    end
    return baseDmg
  end
end

class PokeBattle_Move_332 < PokeBattle_StatDownMove
  def initialize(battle, move)
    super
    @statDown = [:SPEED, 2]
  end
end

class PokeBattle_Move_333 < PokeBattle_Move
  def pbBaseDamage(baseDmg, user, target)
    baseDmg = baseDmg * 3 / 2 if @battle.field.terrain == :Electric
    return baseDmg
  end
end

class PokeBattle_Move_334 < PokeBattle_Move
  def pbBaseDamage(baseDmg, user, target)
    baseDmg *= 2 if target.isDynamaxed?
    return baseDmg
  end
end

class PokeBattle_Move_335 < PokeBattle_Move
  def pbAccuracyCheck(user,target)
    return false if target.isCommander?
    return true
  end

  def pbGetAttackStats(user, target)
    return user.attack, [user.stages[:ATTACK] + 6, 6].max
  end

  def pbGetDefenseStats(user, target)
    return target.defense, [target.stages[:DEFENSE] + 6, 6].min
  end
end

class PokeBattle_Move_336 < PokeBattle_Move
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 3;    end

  def pbMoveFailed?(user,targets)
    @typelist = [:FIRE, :ELECTRIC, :ICE]
    return super
  end

  def pbInitialEffect(user,targets,hitNum)
    randomtype = @typelist.sample
    @typelist.delete(randomtype)
    @calcType = randomtype
  end

  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    case @calcType
    when :FIRE then
      target.pbBurn(user) if target.pbCanBurn?(user, false, self)
    when :ICE then
      target.pbFreeze(user) if target.pbCanFreeze?(user, false, self)
    when :ELECTRIC then
      target.pbParalyze(user) if target.pbCanParalyze?(user, false, self)
    end
  end
end

class PokeBattle_Move_337 < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    case @battle.pbRandom(3)
    when 0 then
      target.pbBurn(user) if target.pbCanBurn?(user, false, self)
    when 1 then
      target.pbSleep if target.pbCanSleep?(user, false, self)
    when 2 then
      target.pbParalyze(user) if target.pbCanParalyze?(user, false, self)
    end
  end
end

class PokeBattle_Move_338 < PokeBattle_BurnMove
  def pbBaseDamage(baseDmg, user, target)
    if target.pbHasAnyStatus? &&
      ((target.effects[PBEffects::Substitute] == 0 && target.effects[PBEffects::RedstoneCube] == 0) || ignoresSubstitute?(user))
      baseDmg *= 2
    end
    return baseDmg
  end
end

class PokeBattle_Move_339 < PokeBattle_Move
  def healingMove?;       return true; end
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbMoveFailed?(user, targets)
    @validTargets = []
    @battle.eachSameSideBattler(user) do |b|
      next if b.status == :NONE && b.hp == b.adjustedTotalhp
      @validTargets.push(b)
    end
    if @validTargets.length == 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbFailsAgainstTarget?(user, target)
    return false if @validTargets.any? { |b| b.index == target.index }
    return true if target.status == :NONE && target.hp == target.adjustedTotalhp
    @battle.pbDisplay(_INTL("{1}' HP is full!", target.pbThis))
    return true
  end

  def pbEffectAgainstTarget(user, target)
    target.status = :NONE
    target.pbRecoverHP(target.totalhp / 4)
    @battle.pbDisplay(_INTL("{1}'s HP was restored.",target.pbThis))
  end

  def pbEffectGeneral(user)
    return if pbTarget(user) != :UserSide
    @validTargets.each { |b| pbEffectAgainstTarget(user, b) }
  end
end

class PokeBattle_Move_340 < PokeBattle_Move
  def pbEffectAfterAllHits(user, target)
    user.effects[PBEffects::GlaiveRush] = true
  end
end

class PokeBattle_Move_341 < PokeBattle_PoisonMove
  def pbEffectAfterAllHits(user, target)
    return if user.fainted? || target.damageState.unaffected
    if user.effects[PBEffects::Trapping] > 0
      trapMove = GameData::Move.get(user.effects[PBEffects::TrappingMove]).name
      trapUser = @battle.battlers[user.effects[PBEffects::TrappingUser]]
      @battle.pbDisplay(_INTL("{1} got free of {2}'s {3}!", user.pbThis, trapUser.pbThis(true), trapMove))
      user.effects[PBEffects::Trapping] = 0
      user.effects[PBEffects::TrappingMove] = nil
      user.effects[PBEffects::TrappingUser] = -1
    end
    if user.effects[PBEffects::LeechSeed] >= 0
      user.effects[PBEffects::LeechSeed] = -1
      @battle.pbDisplay(_INTL("{1} shed Leech Seed!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::StealthRock]
      user.pbOwnSide.effects[PBEffects::StealthRock] = false
      @battle.pbDisplay(_INTL("{1} blew away stealth rocks!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::Spikes] > 0
      user.pbOwnSide.effects[PBEffects::Spikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::ToxicSpikes] > 0
      user.pbOwnSide.effects[PBEffects::ToxicSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away poison spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::FlameSpikes] > 0
      user.pbOwnSide.effects[PBEffects::FlameSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away flame spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::FrostSpikes] > 0
      user.pbOwnSide.effects[PBEffects::FrostSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away frost spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::ChargeStones]
      user.pbOwnSide.effects[PBEffects::ChargeStones] = false
      @battle.pbDisplay(_INTL("{1} blew away charge stones!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::StickyWeb]
      user.pbOwnSide.effects[PBEffects::StickyWeb] = false
      @battle.pbDisplay(_INTL("{1} blew away sticky webs!", user.pbThis))
    end
  end
end

class PokeBattle_Move_342 < PokeBattle_Move
  def pbEffectAfterAllHits(user, target)
    if user.pbOwnedByPlayer?
      @battle.field.effects[PBEffects::PayDay] += 5 * user.level
    end
    @battle.pbDisplay(_INTL("Coins were scattered everywhere!"))
    return if user.fainted? || target.damageState.unaffected
    if user.pbCanLowerStatStage?(:SPECIAL_ATTACK,user,self)
      user.pbLowerStatStage(:SPECIAL_ATTACK,2,user,true)
    end
  end
end

class PokeBattle_Move_343 < PokeBattle_Move
  def pbAccuracyCheck(user,target)
    return false if target.isCommander?
    return true
  end
  def pbCritialOverride(user,target); return 1; end
end

class PokeBattle_Move_344 < PokeBattle_BurnMove
  def healingMove?
    return true;
  end

  def pbEffectAgainstTarget(user, target)
    return if target.damageState.hpLost <= 0
    hpGain = (target.damageState.hpLost * 0.5).round
    user.pbRecoverHPFromDrain(hpGain, target)
  end
end

class PokeBattle_Move_345 < PokeBattle_PoisonMove
  def initialize(battle, move)
    super
    @toxic = true
  end
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 2;    end

  def pbEffectAfterAllHits(user, target)
    return if !target.damageState.fainted
    return if !user.pbCanRaiseStatStage?(:ATTACK, user, self)
    user.pbRaiseStatStage(:ATTACK, 2, user)
  end
end

class PokeBattle_Move_346 < PokeBattle_Move
  def pbDisplayChargeMessage(user)
    user.eachOpposing do |opponent|
      opponent.effects[PBEffects::Taunt] = 1
      @battle.pbDisplay(_INTL("{1} fell for the taunt!",opponent.pbThis))
    end
  end

  def pbEffectGeneral(user)
    if $PokemonGlobal.battledepth == nil
      $PokemonGlobal.battledepth = 0
    end
    $PokemonGlobal.battledepth += 1
    $PokemonGlobal.nextBattleBGM = "VSCelebi2"
    pbLegendaryBattle("Celebi", false, 1)
    $Trainer.party.each do |pkmn|
      pkmn.hp = $PokemonGlobal.battlehplist[pkmn] 
    end
    @battle.eachBattler do |b|
      next unless $Trainer.party.include?(b.pokemon)
      b.hp = b.pokemon.hp
      b.pbFaint if b.fainted?
    end
  end
end

class PokeBattle_Move_347 < PokeBattle_Move
  def pbCritialOverride(user,target)
    return 1 if target.hp >= target.adjustedTotalhp / 2
    return super
  end

  def pbAdditionalEffect(user,target)
    case rand(2)
    when 0 then
      if target.pbCanLowerStatStage?(:DEFENSE,user,self)
        target.pbLowerStatStage(:DEFENSE,1,user)
      end
      if target.pbCanLowerStatStage?(:SPECIAL_DEFENSE,user,self)
        target.pbLowerStatStage(:SPECIAL_DEFENSE,1,user)
      end
    when 1 then
      if target.pbCanLowerStatStage?(:SPEED,user,self)
        target.pbLowerStatStage(:SPEED,1,user)
      end
    end
  end
end

class PokeBattle_Move_348 < PokeBattle_TargetStatDownMove
  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end

  def initialize(battle, move)
    super
    @statDown = [:SPEED, 1]
  end
end

class PokeBattle_Move_349 < PokeBattle_Move
  def multiHitMove?; return true; end

  def pbNumHits(user,targets)
    hitChances = [2,2,3,3,4,5]
    hitChances = [4,5] if user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
    r = @battle.pbRandom(hitChances.length, user, targets, false)
    r = hitChances.length-1 if user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM])
    return hitChances[r]
  end
  
  def damageReducedByBurn?
    return false;
  end

  def pbBaseDamage(baseDmg, user, target)
    baseDmg *= 2 if user.status != :NONE
    return baseDmg
  end
end

class PokeBattle_Move_350 < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    chance = pbAdditionalEffectChance(user, target, 30)
    chance2 = pbAdditionalEffectChance(user, target, 30)
    return if chance == 0 && chance2 == 0
    target.pbLowerStatStage(:ACCURACY,1,user) if target.pbCanLowerStatStage?(:ACCURACY,user,self) && @battle.pbRandom(100) < chance
    user.pbRaiseStatStage(:EVASION,1,user) if user.pbCanRaiseStatStage?(:EVASION,user,self) && @battle.pbRandom(100) < chance2
  end
end

class PokeBattle_Move_351 < PokeBattle_TwoTurnMove
  def pbChargingTurnMessage(user,targets)
    @battle.pbDisplay(_INTL("{1} is overflowing with rock polish!",user.pbThis))
  end

  def pbChargingTurnEffect(user,target)
    if user.pbCanRaiseStatStage?(:SPEED,user,self)
      user.pbRaiseStatStage(:SPEED,2,user)
    end
  end

  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::SUPER_EFFECTIVE_ONE if [:ROCK, :GROUND, :STEEL].include?(defType)
    return super
  end

  def pbAdditionalEffect(user, target)
    user.pbOpposingSide.effects[PBEffects::StealthRock] = true
    @battle.pbDisplay(_INTL("Pointed stones float in the air around {1}!",
                            user.pbOpposingTeam(true)))
  end
end

class PokeBattle_Move_352 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if @battle.field.effects[PBEffects::Web]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    @battle.field.effects[PBEffects::Web] = true
    @battle.pbDisplay(_INTL("A web has been laid out!"))
  end
end

class PokeBattle_Move_353 < PokeBattle_TargetMultiStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 1, :SPECIAL_DEFENSE, 1]
  end
end

class PokeBattle_Move_354 < PokeBattle_StatUpMove
  def initialize(battle, move)
    super
    @statUp = [:SPECIAL_ATTACK, 1]
  end

  def multiHitMove?; return true; end

  def pbNumHits(user,targets)
    hitChances = [2,2,3,3,4,5]
    hitChances = [4,5] if user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
    r = @battle.pbRandom(hitChances.length, user, targets, false)
    r = hitChances.length-1 if user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM])
    return hitChances[r]
  end
end

class PokeBattle_Move_355 < PokeBattle_Move
  def pbGetDefenseStats(user, target)
    return target.defense, target.stages[:DEFENSE] + 6
  end
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets)
    return 4 + @battle.pbRandom(7, user, targets, false) if user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
    return 10
  end

  def successCheckPerHit?
    return @accCheckPerHit
  end

  def pbOnStartUse(user,targets)
    @accCheckPerHit = !user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM]) || !user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
  end
end

class PokeBattle_Move_356 < PokeBattle_Move
  def worksWithNoTargets?;     return true; end
  def pbNumHits(user,targets); return 1;    end

  def pbSelfKO(user)
    return if user.fainted?
    user.pbReduceHP(user.hp,false)
    user.pbItemHPHealCheck
  end

  def pbEffectGeneral(user)
    return if user.pbOpposingSide.effects[PBEffects::GmaxWildfire] > 0
    @battle.applyEffect(user, user.pbOpposingSide, :GmaxWildfire, 4)
    @battle.pbDisplay("The opposing Pokemon were surrounded by fire!")
  end
end

class PokeBattle_Move_357 < PokeBattle_Move
  def pbCritialOverride(user,target); return 1; end

  def pbEffectGeneral(user)
    @battle.pbDisplay(_INTL("The Tailwind blew from behind {1}!", user.pbTeam(true)))
    @battle.applyEffect(user, user.pbOwnSide, :Tailwind, 4)
  end
end

class PokeBattle_Move_358 < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbAdditionalEffect(user, target)
    target.pbAttract(user) if target.pbCanAttract?(user, false)
    return if !target.pbCanConfuse?(user,false,self)
    target.pbConfuse
  end
end

class PokeBattle_Move_359 < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    randomUp = []
    randomDown = []
    GameData::Stat.each_battle do |s|
      randomUp.push(s.id) if user.pbCanRaiseStatStage?(s.id, user)
      randomDown.push(s.id) if user.pbCanLowerStatStage?(s.id, user)
    end
    return if randomUp.length==0 && randomDown.length==0
    if randomUp.length>0
      r = @battle.pbRandom(randomUp.length)
      user.pbRaiseStatStage(randomUp[r], 2, user, false)
      randomDown.delete(randomUp[r])
    end
    if randomDown.length>0
      r = @battle.pbRandom(randomDown.length)
      user.pbLowerStatStage(randomDown[r], 1, user, false)
    end
    user.pbItemStatRestoreCheck if randomDown.length>0
  end
end

class PokeBattle_Move_360 < PokeBattle_Move
  def ignoresReflect?
    return true;
  end

  def pbEffectGeneral(user)
    if user.pbOpposingSide.effects[PBEffects::LightScreen] > 0
      user.pbOpposingSide.effects[PBEffects::LightScreen] = 0
      @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::Reflect] > 0
      user.pbOpposingSide.effects[PBEffects::Reflect] = 0
      @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::AuroraVeil] > 0
      user.pbOpposingSide.effects[PBEffects::AuroraVeil] = 0
      @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", user.pbOpposingTeam))
    end
  end

  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 2;    end

  def pbOnStartUse(user,targets)
    @calcBaseDmg = 180
  end

  def pbBaseDamage(baseDmg,user,target)
    @calcBaseDmg /= 2
    return @calcBaseDmg
  end

  def pbRecoilDamage(user,target)
    return (target.damageState.totalHPLost/3.0).round
  end
end

class PokeBattle_Move_361 < PokeBattle_Move
  def pbBaseDamage(baseDmg, user, target)
    baseDmg *= 1.5 if @battle.field.terrain == :Misty && user.affectedByTerrain?
    return baseDmg
  end

  def worksWithNoTargets?;     return true; end
  def pbNumHits(user,targets); return 1;    end

  def pbSelfKO(user)
    return if user.fainted?
    user.pbReduceHP(user.hp,false)
    user.pbItemHPHealCheck
  end
end

class PokeBattle_Move_362 < PokeBattle_ParalysisMove
  def pbBaseAccuracy(user, target)
    return 0 if [:Rain, :HeavyRain].include?(@battle.pbWeather)
    return super
  end
end

class PokeBattle_Move_363 < PokeBattle_TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:SPEED, 1]
  end

  def pbBaseAccuracy(user, target)
    return 0 if [:Rain, :HeavyRain].include?(@battle.pbWeather)
    return super
  end
end

class PokeBattle_Move_364 < PokeBattle_BurnMove
  def pbBaseAccuracy(user, target)
    return 0 if [:Rain, :HeavyRain].include?(@battle.pbWeather)
    return super
  end
end

class PokeBattle_Move_365 < PokeBattle_Move_207
  def pbBaseDamage(baseDmg, user, target)
    baseDmg *= 1.5 if @battle.pbWeather == :None && @battle.field.terrain == :None
    return baseDmg
  end

  def pbEffectGeneral(user)
    return if ![:ALTARIAHARCANINE].include?(user.pokemon.species)
    user.pokemon.setOriginalForm
    user.battle.pbMegaEvolve(user.index, true)
  end
end

class PokeBattle_Move_366 < PokeBattle_Move
  def initialize(battle, move)
    super
    @statUp = [:ATTACK, 3, :SPECIAL_ATTACK, 3]
    @statDown = [:DEFENSE, 1, :SPECIAL_DEFENSE, 1]
  end

  def pbMoveFailed?(user, targets)
    failed = true
    for i in 0...@statUp.length / 2
      if user.pbCanRaiseStatStage?(@statUp[i * 2], user, self)
        failed = false; break
      end
    end
    for i in 0...@statDown.length / 2
      if user.pbCanLowerStatStage?(@statDown[i * 2], user, self)
        failed = false; break
      end
    end
    if failed
      @battle.pbDisplay(_INTL("{1}'s stats can't be changed further!", user.pbThis))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    showAnim = true
    for i in 0...@statDown.length / 2
      next if !user.pbCanLowerStatStage?(@statDown[i * 2], user, self)
      if user.pbLowerStatStage(@statDown[i * 2], @statDown[i * 2 + 1], user, showAnim)
        showAnim = false
      end
    end
    showAnim = true
    for i in 0...@statUp.length / 2
      next if !user.pbCanRaiseStatStage?(@statUp[i * 2], user, self)
      if user.pbRaiseStatStage(@statUp[i * 2], @statUp[i * 2 + 1], user, showAnim)
        showAnim = false
      end
    end
    user.effects[PBEffects::FocusEnergy] += 1
    @battle.pbDisplay(_INTL("{1}'s critical rate increased!",user.pbThis))
  end
end

class PokeBattle_Move_367 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    return true if !user.pbCanRaiseStatStage?(:ATTACK, user, self, true) &&
    !user.pbCanRaiseStatStage?(:DEFENSE, user, self, true) &&
    !user.pbCanRaiseStatStage?(:SPEED, user, self, true)
    return false
  end

  def pbEffectGeneral(user)
    user.pbRaiseStatStage(:ATTACK,2,user)
    user.pbRaiseStatStage(:DEFENSE,2,user)
    user.pbRaiseStatStage(:SPEED,1,user) if [:Sun, :HarshSun].include?(@battle.pbWeather)
  end
end

class PokeBattle_Move_368 < PokeBattle_TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:ACCURACY, 1]
  end

  def pbEffectGeneral(user)
    @battle.eachSameSideBattler(user) do |b|
      statArray = []
      GameData::Stat.each_battle do |s|
        statArray.push(s.id) if b.pbCanRaiseStatStage?(s.id, user, self)
      end
      return if statArray.length == 0
      stat = statArray[@battle.pbRandom(statArray.length)]
      b.pbRaiseStatStage(stat, 1, user)
      end
  end
end

class PokeBattle_Move_369 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    return true if !user.pbCanRaiseStatStage?(:DEFENSE, user, self, true) &&
    !user.pbCanRaiseStatStage?(:SPECIAL_DEFENSE, user, self, true) &&
    user.effects[PBEffects::AquaRing] &&
    !user.pbCanBurn?(user,true,self,true)
    return false
  end

  def pbEffectGeneral(user)
    user.pbRaiseStatStage(:DEFENSE,1,user)
    user.pbRaiseStatStage(:SPECIAL_DEFENSE,1,user)
    @battle.applyEffect(user, user, :AquaRing)
    user.pbBurn(user)
  end
end

class PokeBattle_Move_370 < PokeBattle_Move
  def healingMove?
    return true;
  end

  def pbCalcDamage(user, target, numTargets = 1)
    if target.hasRaisedStatStages?
      pbShowAnimation(:SPECTRALTHIEF, user, target, 1) # Stat stage-draining animation
      @battle.pbDisplay(_INTL("{1} stole the target's boosted stats!", user.pbThis))
      showAnim = true
      GameData::Stat.each_battle do |s|
        next if target.stages[s.id] <= 0
        if user.pbCanRaiseStatStage?(s.id, user, self)
          if user.pbRaiseStatStage(s.id, target.stages[s.id], user, showAnim)
            showAnim = false
          end
        end
        target.stages[s.id] = 0
      end
    end
    super
  end

  def pbEffectAgainstTarget(user, target)
    return if target.damageState.hpLost <= 0
    hpGain = (target.damageState.hpLost * 0.4).round
    user.pbRecoverHPFromDrain(hpGain, target)
  end
end

class PokeBattle_Move_371 < PokeBattle_FreezeMove
  def pbAdditionalEffect(user, target)
    super if @battle.pbRandom(100, user, target) < pbAdditionalEffectChance(user, target, 20)
    target.pbLowerStatStage(:SPECIAL_DEFENSE,1,user) if target.pbCanLowerStatStage?(:SPECIAL_DEFENSE,user,self) && !target.damageState.substitute
    @battle.eachSameSideBattler(user) do |b|
      b.pbRaiseStatStage(:SPEED,1,user)
    end
  end
end

class PokeBattle_Move_372 < PokeBattle_Move_207
  def pbBaseDamage(baseDmg,user,target)
    baseDmg *= 1.5 if [:Hail, :Snow].include?(@battle.pbWeather)
    return baseDmg
  end
end

class PokeBattle_Move_373 < PokeBattle_Move_207
  def pbEffectGeneral(user)
    user.pbRaiseStatStage(:ATTACK,2,user)
    user.pbRaiseStatStage(:DEFENSE,2,user)
    user.pbRaiseStatStage(:SPECIAL_ATTACK,2,user)
    user.pbRaiseStatStage(:SPECIAL_DEFENSE,2,user)
    user.pbRaiseStatStage(:SPEED,2,user)
    user.pbRaiseStatStage(:ACCURACY,2,user)
  end
end

class PokeBattle_Move_374 < PokeBattle_Move_188
  def pbEffectGeneral(user)
    return if user.pbOpposingSide.effects[PBEffects::GmaxWildfire] > 0
    @battle.applyEffect(user, user.pbOpposingSide, :GmaxWildfire, 4)
    @battle.pbDisplay("The opposing Pokemon were surrounded by fire!")
  end
end

class PokeBattle_Move_375 < PokeBattle_Move_188
  def pbEffectGeneral(user)
    @battle.applyEffect(user, user.pbOwnSide, :AuroraVeil, 5)
  end
end

class PokeBattle_Move_376 < PokeBattle_Move
  def pbCritialOverride(user,target); return 1; end

  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end
end

class PokeBattle_Move_377 < PokeBattle_Move
  def pbEffectAfterAllHits(user,target)
    return if user.fainted? || target.damageState.unaffected
    if user.pbCanLowerStatStage?(:SPECIAL_ATTACK,user,self)
      user.pbLowerStatStage(:SPECIAL_ATTACK,1,user)
    end
  end
end

class PokeBattle_Move_378 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if @battle.field.effects[PBEffects::InverseRoom] > 100
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    if @battle.field.effects[PBEffects::InverseRoom] > 0
      @battle.field.effects[PBEffects::InverseRoom] = 0
      @battle.pbDisplay(_INTL("{1} reverted the dimensions!", user.pbThis))
    else
      @battle.applyEffect(user, @battle.field, :InverseRoom, 5)
      @battle.pbDisplay(_INTL("{1} inverted the dimensions!", user.pbThis))
    end
  end

  def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    return if @battle.field.effects[PBEffects::InverseRoom] > 0 # No animation
    super
  end
end

class PokeBattle_Move_379 < PokeBattle_Move
  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end

  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 3;    end

  def successCheckPerHit?
    return @accCheckPerHit
  end

  def pbOnStartUse(user,targets)
    @calcBaseDmg = 0
    @accCheckPerHit = !user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM]) || !user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
  end

  def pbBaseDamage(baseDmg,user,target)
    @calcBaseDmg += baseDmg
    return @calcBaseDmg
  end
end

class PokeBattle_Move_380 < PokeBattle_BurnMove
  def hitsFlyingTargets?
    return true;
  end

  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::NORMAL_EFFECTIVE_ONE if moveType == :GROUND && defType == :FLYING && !target.isFusionOf(:FANROTOM)
    return super
  end

  def pbEffectAfterAllHits(user, target)
    return if target.fainted?
    return if target.damageState.unaffected || target.damageState.substitute
    return if target.inTwoTurnAttack?("0CE") || target.effects[PBEffects::SkyDrop] >= 0 # Sky Drop
    return if !target.airborne? && !target.inTwoTurnAttack?("0C9", "0CC") # Fly/Bounce
    target.effects[PBEffects::SmackDown] = true
    if target.inTwoTurnAttack?("0C9", "0CC") # Fly/Bounce. NOTE: Not Sky Drop.
      target.effects[PBEffects::TwoTurnAttack] = nil
      @battle.pbClearChoice(target.index) if !target.movedThisRound?
    end
    target.effects[PBEffects::MagnetRise] = 0
    target.effects[PBEffects::Telekinesis] = 0
    @battle.pbDisplay(_INTL("{1} fell straight down!", target.pbThis))
  end
end

class PokeBattle_Move_381 < PokeBattle_ConfuseMove
  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end

  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 3;    end

  def pbEffectAfterAllHits(user,target)
    return if user.fainted? || target.fainted? || target.damageState.unaffected
    return unless @battle.pbRandom(100, user, target) < 30
    @battle.pbDisplay(_INTL("A knife launches out!"))  
    oldLastRoundMoved = user.lastRoundMoved
    user.pbUseMoveSimple(:KNIFE)
    user.lastRoundMoved = oldLastRoundMoved
  end
end

class PokeBattle_Move_382 < PokeBattle_Move
  def pbEffectAfterAllHits(user, target)
    @battle.pbDisplay(_INTL("The board got cleaved in half."))
    @battle.pbDisplay(_INTL("All effects disappeared from the battlefield."))
    @battle.field.terrain = :None
    @battle.field.weather = :None
    user.pbOwnSide.effects.each do |effect|
      if effect.is_a?(Integer)
        effect = 0
      else
        effect = false
      end
    end
    user.pbOpposingSide.effects.each do |effect|
      if effect.is_a?(Integer)
        effect = 0
      else
        effect = false
      end
    end
    @battle.field.effects.each do |effect|
      if effect.is_a?(Integer)
        next if effect > 100
        effect = 0
      else
        effect = false
      end
    end
  end
end

class PokeBattle_Move_383 < PokeBattle_Move
  def pbBaseDamage(baseDmg,user,target)
    return [200*((user.adjustedTotalhp-user.hp)/user.adjustedTotalhp),1].max
  end

  def pbEffectGeneral(user)
    return if user.hp > user.adjustedTotalhp / 2
    user.pbRaiseStatStage(:ATTACK, 1, user)
    user.pbRaiseStatStage(:SPECIAL_ATTACK, 1, user)
  end
end

class PokeBattle_Move_384 < PokeBattle_FlinchMove
  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::SUPER_EFFECTIVE_ONE if defType == :GHOST
    return super
  end
end

class PokeBattle_Move_385 < PokeBattle_Move
  def pbBaseType(user)
    userTypes = user.pbTypes(true)
    return userTypes[1] if userTypes.length > 1
    return userTypes[0]
  end
end

class PokeBattle_Move_386 < PokeBattle_SleepMove
  def pbFailsAgainstTarget?(user, target)
    if target.effects[PBEffects::Nightmare]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true if !super
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    super
    return if !target.asleep?
    target.effects[PBEffects::Nightmare] = true
    @battle.pbDisplay(_INTL("{1} began having a nightmare!", target.pbThis))
  end
end

class PokeBattle_Move_387 < PokeBattle_FlinchMove
  def pbAdditionalEffect(user, target)
    user.pbRaiseStatStage(:ATTACK, 1, user)
    return if user.turnCount > 1
    super
  end
end

class PokeBattle_Move_388 < PokeBattle_Move
  def recoilMove?
    return true;
  end

  def unusableInGravity?
    return true;
  end

  def pbCrashDamage(user)
    return if !user.takesIndirectDamage?
    return if user.fainted?
    @battle.pbDisplay(_INTL("{1} kept going and crashed!", user.pbThis))
    @battle.scene.pbDamageAnimation(user)
    user.pbReduceHP(1, false)
    user.pbItemHPHealCheck
    if user.fainted?
      user.pbFaint 
      @battle.pbDisplay("How the fuck did you manage to faint from 1 crash damage.")
    end
  end

  def pbInitialEffect(user,targets,hitNum)
    targets.each do |target|
      if pbCalcTypeMod(:NORMAL,user,target) > pbCalcTypeMod(@calcType,user,target)
        @calcType = :NORMAL
        break
      end
    end
  end
end

class PokeBattle_Move_389 < PokeBattle_TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 1]
  end
  
  def pbAccuracyCheck(user,target)
    return false if target.isCommander?
    return true
  end

  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end
end

class PokeBattle_Move_390 < PokeBattle_Move
  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end

  def pbCalcAccuracyMultipliers(user,target,multipliers)
    super
    modifiers[:evasion_stage] = 0
  end

  def pbGetDefenseStats(user,target)
    ret1, _ret2 = super
    return ret1, 6   # Def/SpDef stat stage
  end

  def ignoresReflect?
    return true;
  end

  def pbEffectGeneral(user)
    if user.pbOpposingSide.effects[PBEffects::LightScreen] > 0
      user.pbOpposingSide.effects[PBEffects::LightScreen] = 0
      @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::Reflect] > 0
      user.pbOpposingSide.effects[PBEffects::Reflect] = 0
      @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::AuroraVeil] > 0
      user.pbOpposingSide.effects[PBEffects::AuroraVeil] = 0
      @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", user.pbOpposingTeam))
    end
  end
end

class PokeBattle_Move_391 < PokeBattle_Move
  def pbInitialEffect(user,targets,hitum)
    return if user.hasActiveAbility?(:LEVITATE)
    user.extraabilities.push(:LEVITATE)
    @battle.pbDisplay(_INTL("{1} levitated!", user.pbThis))
  end

  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 3;    end

  def successCheckPerHit?
    return @accCheckPerHit
  end

  def pbOnStartUse(user,targets)
    @calcBaseDmg = 0
    @accCheckPerHit = !user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM]) || !user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
  end

  def pbBaseDamage(baseDmg,user,target)
    @calcBaseDmg += baseDmg
    return @calcBaseDmg
  end

  def pbEndOfMoveUsageEffect(user,targets,numHits,switchedBattlers)
    return if user.fainted? || numHits==0
    return if !targets[0].fainted?
    targetSwitched = true
    targets.each do |b|
      targetSwitched = false if !switchedBattlers.include?(b.index)
    end
    return if targetSwitched
    return if !@battle.pbCanChooseNonActive?(user.index)
    @battle.pbDisplay(_INTL("{1} went back to {2}!",user.pbThis,
       @battle.pbGetOwnerName(user.index)))
    @battle.pbPursuit(user.index)
    return if user.fainted?
    newPkmn = @battle.pbGetReplacementPokemonIndex(user.index)   # Owner chooses
    return if newPkmn<0
    @battle.pbRecallAndReplace(user.index,newPkmn)
    @battle.pbClearChoice(user.index)   # Replacement Pokémon does nothing this round
    @battle.moldBreaker = false
    switchedBattlers.push(user.index)
    user.pbEffectsOnSwitchIn(true)
  end
end

class PokeBattle_Move_392 < PokeBattle_TargetMultiStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:DEFENSE, 1, :SPECIAL_DEFENSE, 1]
  end

  def pbBaseDamage(baseDmg, user, target)
    baseDmg *= 1.5 if user.pbHasType?(:DRAGON)
    return baseDmg
  end

  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end
end

class PokeBattle_Move_393 < PokeBattle_Move
  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]

    bonusattack = 0
    partylist = []
    @battle.eachInTeamFromBattlerIndex(user.index) do |pkmn,i|
      next if !pkmn.able? || pkmn == user.pokemon
      partylist.push(pkmn)
    end
    if partylist.length > 0
      partymon = partylist[partylist.length-1]
      bonusattack = [partymon.baseStats[:ATTACK], partymon.baseStats[:SPECIAL_ATTACK]].max
    end
    if attack > spatk
      return user.attack + bonusattack, user.stages[:ATTACK] + 6
    end
    return user.spatk + bonusattack, user.stages[:SPECIAL_ATTACK] + 6
  end
end

class PokeBattle_Move_394 < PokeBattle_ParalysisMove
  def pbGetAttackStats(user, target)
    return user.defense, user.stages[:DEFENSE] + 6
  end

  def tramplesMinimize?(param = 1)
    return true if param == 1 # Perfect accuracy
    return true if param == 2 # Double damage
    return super
  end
end

class PokeBattle_Move_395 < PokeBattle_FlinchMove
  def pbFailsAgainstTarget?(user, target)
    if @battle.choices[target.index][0] != :UseMove
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    oppMove = @battle.choices[target.index][2]
    if !oppMove ||
      (oppMove.function != "0B0" && # Me First
        (target.movedThisRound? || oppMove.statusMove?))
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end
end

class PokeBattle_Move_396 < PokeBattle_Move
  def pbEffectAfterAllHits(user,target)
    return if user.fainted? || target.fainted? || target.damageState.unaffected
    return unless @battle.pbRandom(100, user, target) < 30
    oldLastRoundMoved = user.lastRoundMoved
    user.pbUseMoveSimple(:MOONBLAST)
    user.lastRoundMoved = oldLastRoundMoved
  end
end

class PokeBattle_Move_397 < PokeBattle_FixedDamageMove
  def pbFixedDamage(user, target)
    return user.level * 1.5
  end
end

class PokeBattle_Move_398 < PokeBattle_Move
  def pbBaseType(user)
    return pbHiddenPower(user,user.pokemon.hiddenPowerType)[0] if user.isTerastallized?
    return super
  end

  def pbBaseDamage(baseDmg,user,target)
    return baseDmg * 1.5 if user.isTerastallized?
    return super
  end
end

class PokeBattle_Move_399 < PokeBattle_StatUpMove
  def initialize(battle, move)
    super
    @statUp = [:SPEED, 1]
  end

  def pbEffectAfterAllHits(user, target)
    return if user.fainted? || target.damageState.unaffected
    if @battle.field.terrain != :None
      case @battle.field.terrain
      when :Electric
        @battle.pbDisplay(_INTL("The electricity disappeared from the battlefield."))
      when :Grassy
        @battle.pbDisplay(_INTL("The grass disappeared from the battlefield."))
      when :Misty
        @battle.pbDisplay(_INTL("The mist disappeared from the battlefield."))
      when :Psychic
        @battle.pbDisplay(_INTL("The weirdness disappeared from the battlefield."))
      end
      @battle.field.terrain = :None
    end
    if user.effects[PBEffects::Trapping] > 0
      trapMove = GameData::Move.get(user.effects[PBEffects::TrappingMove]).name
      trapUser = @battle.battlers[user.effects[PBEffects::TrappingUser]]
      @battle.pbDisplay(_INTL("{1} got free of {2}'s {3}!", user.pbThis, trapUser.pbThis(true), trapMove))
      user.effects[PBEffects::Trapping] = 0
      user.effects[PBEffects::TrappingMove] = nil
      user.effects[PBEffects::TrappingUser] = -1
    end
    if user.effects[PBEffects::LeechSeed] >= 0
      user.effects[PBEffects::LeechSeed] = -1
      @battle.pbDisplay(_INTL("{1} shed Leech Seed!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::StealthRock]
      user.pbOwnSide.effects[PBEffects::StealthRock] = false
      @battle.pbDisplay(_INTL("{1} blew away stealth rocks!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::Spikes] > 0
      user.pbOwnSide.effects[PBEffects::Spikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::ToxicSpikes] > 0
      user.pbOwnSide.effects[PBEffects::ToxicSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away poison spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::FlameSpikes] > 0
      user.pbOwnSide.effects[PBEffects::FlameSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away flame spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::FrostSpikes] > 0
      user.pbOwnSide.effects[PBEffects::FrostSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away frost spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::ChargeStones]
      user.pbOwnSide.effects[PBEffects::ChargeStones] = false
      @battle.pbDisplay(_INTL("{1} blew away charge stones!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::StickyWeb]
      user.pbOwnSide.effects[PBEffects::StickyWeb] = false
      @battle.pbDisplay(_INTL("{1} blew away sticky webs!", user.pbThis))
    end
  end
end

class PokeBattle_Move_400 < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    target.pbAttract(user) if target.pbCanAttract?(user, false)
    chance = pbAdditionalEffectChance(user, target, 30)
    return if chance == 0 && chance2 == 0
    if @battle.pbRandom(100, user, target) < chance && target.pbHasType?(:DARK)
      target.pbBurn(user) if target.pbCanBurn?(user, true)
    end
  end
end

class PokeBattle_Move_401 < PokeBattle_Move
  def ignoresSubstitute?(user)
    return true;
  end

  def pbBaseDamage(baseDmg, user, target)
    return 60 if @switchmove
    return baseDmg
  end

  def pbOnStartUse(user,targets)
    if @battle.pbRandom(100, user) < 30
      @switchmove = true
    end
  end

  def pbSwitchOutTargetsEffect(user,targets,numHits,switchedBattlers)
    return if !@switchmove
    return if @battle.wildBattle?
    return if user.fainted? || numHits==0
    roarSwitched = []
    targets.each do |b|
      next if b.isDynamaxed?
      next if b.fainted? || b.damageState.unaffected || b.damageState.substitute
      next if switchedBattlers.include?(b.index)
      next if b.effects[PBEffects::Ingrain]
      next if b.hasActiveAbility?(:SUCTIONCUPS) && !@battle.moldBreaker
      newPkmn = @battle.pbGetReplacementPokemonIndex(b.index,true)   # Random
      next if newPkmn<0
      @battle.pbRecallAndReplace(b.index, newPkmn, true)
      @battle.pbDisplay(_INTL("{1} was dragged out!",b.pbThis))
      @battle.pbClearChoice(b.index)   # Replacement Pokémon does nothing this round
      switchedBattlers.push(b.index)
      roarSwitched.push(b.index)
    end
    if roarSwitched.length>0
      @battle.moldBreaker = false if roarSwitched.include?(user.index)
      @battle.pbPriority(true).each do |b|
        b.pbEffectsOnSwitchIn(true) if roarSwitched.include?(b.index)
      end
    end
  end
end

class PokeBattle_Move_402 < PokeBattle_Move
  def pbBaseDamage(baseDmg, user, target)
    baseDmg *= 2 if target.isDynamaxed?
    return baseDmg
  end

  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end

  def pbGetDefenseStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    defensestage = target.stages[:DEFENSE] + 6
    defense = target.defense*stageMul[defensestage]/stageDiv[defensestage]
    spdefstage = target.stages[:SPECIAL_DEFENSE] + 6
    spdef = target.spdef*stageMul[spdefstage]/stageDiv[spdefstage]
    if defense > spdef
      return target.spdef, target.stages[:SPECIAL_DEFENSE] + 6
    end
    return target.defense, target.stages[:DEFENSE] + 6
  end
end

class PokeBattle_Move_403 < PokeBattle_Move
  def worksWithNoTargets?
    return true;
  end

  def pbFailsAgainstTarget?(user, target)
    return target.status == :NONE && target.hp == target.adjustedTotalhp
  end

  def pbAromatherapyHeal(pkmn, battler = nil)
    oldStatus = (battler) ? battler.status : pkmn.status
    curedName = (battler) ? battler.pbThis : pkmn.name
    if battler
      battler.pbCureStatus(false)
      battler.pbRecoverHP(battler.adjustedTotalhp / 5)
    else
      pkmn.status = :NONE
      pkmn.statusCount = 0
      pkmn.hp = [pkmn.totalhp / 5, pkmn.totalhp].max
    end
    case oldStatus
    when :SLEEP
      @battle.pbDisplay(_INTL("{1} was woken from its drowsiness.", curedName))
    when :POISON
      @battle.pbDisplay(_INTL("{1} was cured of its poisoning.", curedName))
    when :BURN
      @battle.pbDisplay(_INTL("{1}'s burn was healed.", curedName))
    when :PARALYSIS
      @battle.pbDisplay(_INTL("{1} was cured of paralysis.", curedName))
    when :FROZEN
      @battle.pbDisplay(_INTL("{1}'s frostbite was healed.", curedName))
    when :HYPERREVERSE
      @battle.pbDisplay(_INTL("{1} came to its senses.", curedName))
    when :WITHER
      @battle.pbDisplay(_INTL("{1} was cured of its withering.", curedName))
    end
  end

  def pbEffectAgainstTarget(user, target)
    # Cure all Pokémon in battle on the user's side.
    pbAromatherapyHeal(target.pokemon, target)
  end

  def pbEffectGeneral(user)
    # Cure all Pokémon in battle on the user's side. For the benefit of the Gen
    # 5 version of this move, to make Pokémon out in battle get cured first.
    if pbTarget(user) == :UserSide
      @battle.eachSameSideBattler(user) do |b|
        pbAromatherapyHeal(b.pokemon, b)
      end
    end
    # Cure all Pokémon in the user's and partner trainer's party.
    # NOTE: This intentionally affects the partner trainer's inactive Pokémon
    #       too.
    @battle.pbParty(user.index).each_with_index do |pkmn, i|
      next if !pkmn || !pkmn.able?
      next if @battle.pbFindBattler(i, user) # Skip Pokémon in battle
      pbAromatherapyHeal(pkmn)
    end
  end
end

class PokeBattle_Move_404 < PokeBattle_HealingMove
  def pbHealAmount(user)
    return (user.totalhp*2/3.0).round
  end
end

class PokeBattle_Move_405 < PokeBattle_Move
  def pbEffectAgainstTarget(user, target)
    return if target.airborne?
    target.effects[PBEffects::GastroAcid] = true
    target.effects[PBEffects::Truant] = false
    @battle.pbDisplay(_INTL("{1}'s Ability was suppressed!", target.pbThis))
    target.pbOnAbilityChanged(target.ability)
    target.pbResetStatStages
    @battle.pbDisplay(_INTL("{1}'s stat changes were eliminated!", target.pbThis))
    if target.pbCanLowerStatStage?(:DEFENSE, user, self)
      target.pbLowerStatStage(:DEFENSE, 1, user)
    end
    if @battle.pbRandom(100, user, target) < 30
      target.pbParalyze(user) if target.pbCanParalyze?(user, true)
    end
  end
end

class PokeBattle_Move_406 < PokeBattle_Move
  def pbGetAttackStats(user, target)
    return user.attack + user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end
end

class PokeBattle_Move_407 < PokeBattle_ProtectMove
  def initialize(battle, move)
    super
    @effect = PBEffects::ShieldAndCounter
  end
end

class PokeBattle_Move_408 < PokeBattle_TwoTurnMove
  def pbChargingTurnMessage(user,targets)
    @battle.pbDisplay(_INTL("{1} is overflowing with power!",user.pbThis))
  end

  def pbChargingTurnEffect(user,target)
    if user.pbCanRaiseStatStage?(:ATTACK,user,self)
      user.pbRaiseStatStage(:ATTACK,2,user)
    end
    if user.pbCanRaiseStatStage?(:SPECIAL_ATTACK,user,self)
      user.pbRaiseStatStage(:SPECIAL_ATTACK,2,user)
    end
  end

  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end

  def pbGetDefenseStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = target.stages[:DEFENSE] + 6
    attack = target.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = target.stages[:SPECIAL_DEFENSE] + 6
    spatk = target.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return target.attack, target.stages[:SPECIAL_DEFENSE] + 6
    end
    return target.spatk, target.stages[:DEFENSE] + 6
  end
end

class PokeBattle_Move_409 < PokeBattle_Move
  def pbCritialOverride(user,target); return target.pbHasType?(:DARK) || target.pbHasType?(:GHOST) || target.isShadowPokemon?; end

  def pbBaseType(user)
    hp = pbHiddenPower(user,user.pokemon.hiddenPowerType)
    return hp[0]
  end

  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end
end

class PokeBattle_Move_410 < PokeBattle_Move
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 7;    end

  def successCheckPerHit?
    return @accCheckPerHit
  end

  def pbOnStartUse(user,targets)
    @calcBaseDmg = 0
    @accCheckPerHit = !user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM]) || !user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
  end

  def pbBaseDamage(baseDmg,user,target)
    @calcBaseDmg += baseDmg
    return @calcBaseDmg
  end
end

class PokeBattle_Move_411 < PokeBattle_ConfuseMove
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 2;    end

  def successCheckPerHit?
    return true
  end

  def pbBaseAccuracy(user, target)
    case @battle.pbWeather
    when :Rain, :HeavyRain
      return 0
    end
    return super
  end
end

class PokeBattle_Move_412 < PokeBattle_MultiStatUpMove
  def initialize(battle, move)
    super
    @statUp = [:DEFENSE, 1, :SPECIAL_ATTACK, 1]
  end

  def pbEffectGeneral(user)
    super
    @battle.pbStartWeather(user,:HarshSun,true,false)
    @battle.applyEffect(user, user, :AquaRing)
  end

  def pbMoveFailed?(user,targets)
    return false
  end
end

class PokeBattle_Move_413 < PokeBattle_ParalysisMove
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 3;    end

  def successCheckPerHit?
    return @accCheckPerHit
  end

  def pbOnStartUse(user,targets)
    @calcBaseDmg = 0
    @accCheckPerHit = !user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM]) || !user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
  end

  def pbBaseDamage(baseDmg,user,target)
    @calcBaseDmg += baseDmg
    return @calcBaseDmg
  end

  def hitsFlyingTargets?
    return true;
  end

  def pbBaseAccuracy(user, target)
    case @battle.pbWeather
    when :Rain, :HeavyRain
      return 0
    end
    return super
  end
end

class PokeBattle_Move_414 < PokeBattle_ProtectMove
  def initialize(battle,move)
    super
    @effect = PBEffects::Protect
  end

  def pbEffectGeneral(user)
    super
    user.hpbars = 1 if user.hpbars.nil?
    user.hpbars += 1
    user.pbRecoverHP(user.adjustedTotalhp)
    GameData::Stat.each_battle { |s| user.stages[s.id] = 0 if user.stages[s.id] < 0 }
    user.pbCureStatus()
    #todo maybe clear more negative things?
  end
end

class PokeBattle_Move_415 < PokeBattle_ConfuseMove
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 2;    end
end

class PokeBattle_Move_416 < PokeBattle_Move
  def multiHitMove?; return true; end

  def pbNumHits(user,targets)
    hitChances = [2,2,3,3,4,5]
    hitChances = [4,5] if user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
    r = @battle.pbRandom(hitChances.length, user, targets, false)
    r = hitChances.length-1 if user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM])
    return hitChances[r]
  end

  def healingMove?; return true; end

  def pbEffectAgainstTarget(user,target)
    return if target.damageState.hpLost<=0
    hpGain = (target.damageState.hpLost/2.0).round
    user.pbRecoverHPFromDrain(hpGain,target)
  end
end

class PokeBattle_Move_417 < PokeBattle_Move
  def ignoresSubstitute?(user)
    ; return true;
  end

  def pbFailsAgainstTarget?(user, target)
    if user.pbHasType?(:GHOST) && target.effects[PBEffects::Curse]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    @battle.applyEffect(user, target, :Curse)
  end
end

class PokeBattle_Move_418 < PokeBattle_Move
  def pbFailsAgainstTarget?(user,target)
    return true if target.raid
    return false
  end

  def pbEffectAgainstTarget(user,target)
    if target.effects[PBEffects::PerishSong] == 0
      @battle.pbDisplay(_INTL("#{target.pbThis} will faint in three turns!"))
      target.effects[PBEffects::PerishSong]     = 4
      target.effects[PBEffects::PerishSongUser] = user.index
    end
  end
end

class PokeBattle_Move_419 < PokeBattle_FlinchMove
  def pbFailsAgainstTarget?(user,target)
    return true if target.raid
    return false
  end

  def pbEffectAgainstTarget(user,target)
    if target.effects[PBEffects::PerishSong] == 0
      @battle.pbDisplay(_INTL("#{target.pbThis} will faint in three turns!"))
      target.effects[PBEffects::PerishSong]     = 4
      target.effects[PBEffects::PerishSongUser] = user.index
    end
  end
end

class PokeBattle_Move_420 < PokeBattle_Move
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 2;    end

  def pbFailsAgainstTarget?(user, target)
    return false if damagingMove?
    return true if !target.pbCanAttract?(user)
    return true if pbMoveFailedAromaVeil?(user, target)
    return false
  end

  def pbEffectAgainstTarget(user, target)
    return if damagingMove?
    target.pbAttract(user)
  end

  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    target.pbAttract(user) if target.pbCanAttract?(user, false)
  end
end

class PokeBattle_Move_421 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if !user.pbCanLowerStatStage?(:SPEED, user, self) &&
      !user.pbCanRaiseStatStage?(:ATTACK, user, self) &&
      !user.pbCanRaiseStatStage?(:DEFENSE, user, self)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    if user.pbCanLowerStatStage?(:SPEED, user, self)
      user.pbLowerStatStage(:SPEED, 1, user)
    end
    showAnim = true
    if user.pbCanRaiseStatStage?(:ATTACK, user, self)
      if user.pbRaiseStatStage(:ATTACK, 1, user, showAnim)
        showAnim = false
      end
    end
    if user.pbCanRaiseStatStage?(:DEFENSE, user, self)
      user.pbRaiseStatStage(:DEFENSE, 1, user, showAnim)
    end
    @battle.eachBattler do |b|
      if @battle.pbRandom(100, user, b) < 10
        if b.effects[PBEffects::PerishSong] == 0
          @battle.pbDisplay(_INTL("#{b.pbThis} will faint in three turns!"))
          b.effects[PBEffects::PerishSong]     = 4
          b.effects[PBEffects::PerishSongUser] = user.index
        end
      end
      if @battle.pbRandom(100, user, b) < 10
        @battle.applyEffect(user, b, :Curse)
      end
    end
  end
end

class PokeBattle_Move_422 < PokeBattle_Move
  def pbFailsAgainstTarget?(user, target)
    if @battle.choices[target.index][0] != :UseMove
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    oppMove = @battle.choices[target.index][2]
    if !oppMove ||
      (oppMove.function != "0B0" && # Me First
        (target.movedThisRound? || oppMove.statusMove?))
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def multiHitMove?; return true; end

  def pbNumHits(user,targets)
    hitChances = [2,2,3,3,4,5]
    hitChances = [4,5] if user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
    r = @battle.pbRandom(hitChances.length, user, targets, false)
    r = hitChances.length-1 if user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM])
    return hitChances[r]
  end
end

class PokeBattle_Move_423 < PokeBattle_BurnMove
  def pbCritialOverride(user,target); return 1; end

  def healingMove?; return true; end

  def pbEffectAgainstTarget(user,target)
    return if target.damageState.hpLost<=0
    hpGain = (target.damageState.hpLost*0.3).round
    user.pbRecoverHPFromDrain(hpGain,target)
  end
end

class PokeBattle_Move_424 < PokeBattle_Move
  def pbAdditionalEffect(user, target)
    return if target.effects[PBEffects::CloudMinion]
    return if target.fainted? || target.damageState.substitute
    target.effects[PBEffects::CloudMinion] = true
    @battle.pbDisplay(_INTL("{1} was Cloud Minioned!",target.pbThis))
  end
end

class PokeBattle_Move_425 < PokeBattle_Move
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets)
    return 4 + @battle.pbRandom(7, user, targets, false) if user.hasActiveItem?([:LOADEDDICE, :DRAGONSCALE])
    return 10
  end

  def successCheckPerHit?
    return @accCheckPerHit
  end

  def pbOnStartUse(user,targets)
    @accCheckPerHit = !user.hasActiveAbility?([:SKILLLINK, :THEROARING, :SHADOWSWARM]) || !user.hasActiveItem?([:LOADEDDICE, :LOADEDDICESET, :DRAGONSCALE])
  end

  def healingMove?; return true; end

  def pbEffectAgainstTarget(user,target)
    return if target.damageState.hpLost<=0
    return if @battle.pbRandom(100, user, target) >= 30
    hpGain = (target.damageState.hpLost/2.0).round
    user.pbRecoverHPFromDrain(hpGain,target)
  end
end

class PokeBattle_Move_426 < PokeBattle_ParalysisMove
  def pbAdditionalEffect(user, target)
    super
    target.pbChangeTypes(:DARK)
  end
end

class PokeBattle_Move_427 < PokeBattle_SleepMove
  def pbEffectAgainstTarget(user,target)
    super
    return if target.fainted? || target.damageState.substitute
    return if target.effects[PBEffects::Trapping]>0
    # Set trapping effect duration and info
    if user.hasActiveItem?(:GRIPCLAW)
      target.effects[PBEffects::Trapping] = (Settings::MECHANICS_GENERATION >= 5) ? 8 : 6
    else
      target.effects[PBEffects::Trapping] = 5+@battle.pbRandom(2, user, target, false)
    end
    target.effects[PBEffects::TrappingMove] = @id
    target.effects[PBEffects::TrappingUser] = user.index
    # Message
    msg = _INTL("{1} was trapped in the vortex!",target.pbThis)
    @battle.pbDisplay(msg)
  end
end

class PokeBattle_Move_428 < PokeBattle_BurnMove
  def pbBaseAccuracy(user, target)
    case @battle.pbWeather
    when :ShadowSky
      return 0
    end
    return super
  end
end

class PokeBattle_Move_429 < PokeBattle_Move
  def pbCalcType(user)
    types = [:NORMAL, :FIGHTING, :FLYING, :POISON, :GROUND, :ROCK, :BUG, :GHOST, :STEEL, :QMARKS, :FIRE, :WATER, :GRASS, :ELECTRIC, :PSYCHIC, :ICE, :DRAGON, :DARK, :FAIRY, :SOUND, :GUN]
    return types.sample
  end
end

class PokeBattle_Move_430 < PokeBattle_TargetMultiStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:ATTACK, 1, :DEFENSE, 1, :SPECIAL_ATTACK, 1, :SPECIAL_DEFENSE, 1, :SPEED, 1]
  end
end

class PokeBattle_Move_431 < PokeBattle_FlinchMove
  def multiHitMove?;           return true; end
  def pbNumHits(user,targets); return 2;    end

  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end
end

class PokeBattle_Move_432 < PokeBattle_Move
  def pbCritialOverride(user,target);
    return 1 if target.status != :NONE
    GameData::Stat.each_battle { |s| return 1 if target.stages[s.id] < 0 }
    return super
  end
  def pbAdditionalEffect(user, target)
    if @battle.pbRandom(100, user, target) < 10 && target.pbCanConfuse?(user,false,self)
      target.pbConfuse
    end
    if @battle.pbRandom(100, user, target) < 10 && !(target.isDynamaxed? || pbMoveFailedAromaVeil?(user,target))
      target.effects[PBEffects::Torment] = true
      @battle.pbDisplay(_INTL("{1} was subjected to torment!",target.pbThis))
    end
    if @battle.pbRandom(100, user, target) < 10 && !(pbMoveFailedAromaVeil?(user,target) || (target.hasActiveAbility?(:OBLIVIOUS) && !@battle.moldBreaker))
      target.effects[PBEffects::Taunt] = 4
      @battle.pbDisplay(_INTL("{1} fell for the taunt!",target.pbThis))
    end
    if @battle.pbRandom(100, user, target) < 10 && target.pbCanAttract?(user) && !pbMoveFailedAromaVeil?(user, target)
      target.pbAttract(user)
    end
    if @battle.pbRandom(100, user, target) < 10 && target.lastRegularMoveUsed
      target.effects[PBEffects::Encore]     = 4
      target.effects[PBEffects::EncoreMove] = target.lastRegularMoveUsed
      @battle.pbDisplay(_INTL("{1} received an encore!",target.pbThis))
    end
    if @battle.pbRandom(100, user, target) < 10
      target.effects[PBEffects::MeanLook] = user.index
      @battle.pbDisplay(_INTL("{1} can no longer escape!",target.pbThis))
    end
    if @battle.pbRandom(100, user, target) < 10
      @battle.applyEffect(user, target, :Curse)
    end
    if @battle.pbRandom(100, user, target) < 10
      target.effects[PBEffects::HealBlock] = 5
      @battle.pbDisplay(_INTL("{1} was prevented from healing!",target.pbThis))
      target.pbItemStatusCureCheck
    end
    if @battle.pbRandom(100, user, target) < 10
      user.effects[PBEffects::LockOn]    = 2
      user.effects[PBEffects::LockOnPos] = target.index
      @battle.pbDisplay(_INTL("{1} took aim at {2}!",user.pbThis,target.pbThis(true)))
    end
    if @battle.pbRandom(100, user, target) < 10
      target.effects[PBEffects::LeechSeed] = user.index
      @battle.pbDisplay(_INTL("{1} was seeded!",target.pbThis))
    end
    if @battle.pbRandom(100, user, target) < 10 && target.lastRegularMoveUsed
      target.effects[PBEffects::Disable]     = 5
      target.effects[PBEffects::DisableMove] = target.lastRegularMoveUsed
      @battle.pbDisplay(_INTL("{1}'s {2} was disabled!",target.pbThis,
         GameData::Move.get(target.lastRegularMoveUsed).name))
      target.pbItemStatusCureCheck
    end
    if @battle.pbRandom(100, user, target) < 10 && !target.unstoppableAbility?
      target.effects[PBEffects::GastroAcid] = true
      target.effects[PBEffects::Truant] = false
      @battle.pbDisplay(_INTL("{1}'s Ability was suppressed!", target.pbThis))
      target.pbOnAbilityChanged(target.ability)
    end
    if @battle.pbRandom(100, user, target) < 10
      target.effects[PBEffects::SaltCure] = true
      @battle.pbDisplay(_INTL("{1} was salt cured!",target.pbThis))
    end
    if @battle.pbRandom(100, user, target) < 10
      @battle.pbDisplay(_INTL("The effects of {1} prevent {2} from using certain moves!",
                              @name, target.pbThis(true))) if target.effects[PBEffects::ThroatChop] == 0
      target.effects[PBEffects::ThroatChop] = 3
    end
  end
end

class PokeBattle_Move_433 < PokeBattle_Move
  def callsAnotherMove?; return true; end

  def pbEffectGeneral(user)
    metronomeMoveList = []
    metronomecount = 1
    metronomecount = 2 if @id == :GREATROULETTE
    metronomecount = 3 if @id == :GREATERROULETTE
    metronomecount = 4 if @id == :GREATESTROULETTE
    metronomecount += 1 if user.hasActiveEmera?(:NOTEBLOCK)
    metronomecount += 1 if user.hasActiveItem?(:METRONAGA)
    move_keys = GameData::Move::DATA.keys
    # NOTE: You could be really unlucky and roll blacklisted moves 1000 times in
    #       a row. This is too unlikely to care about, though.
    10000.times do
      move_id = move_keys[@battle.pbRandom(move_keys.length)]
      move_data = GameData::Move.get(move_id)
      next if move_data.type != :GUN
      metronomeMoveList.push(move_id)
      break if metronomeMoveList.length >= metronomecount
    end
    metronomeMoveList.each do |move|
      next if user.fainted?
      if @battle.pbRandom(6, user) == 5
        @battle.pbDisplay("#{user.pbThis} shot themselves.")
        user.pbReduceHP(user.totalhp / 6, false)
        user.pbItemHPHealCheck
      else
        user.pbUseMoveSimple(move)
      end
    end
  end
end

class PokeBattle_Move_434 < PokeBattle_Move
  def pbEffectAgainstTarget(user,target)
    user.effects[PBEffects::LockOn]    = 2
    user.effects[PBEffects::LockOnPos] = target.index
    @battle.pbDisplay(_INTL("{1} took aim at {2}!",user.pbThis,target.pbThis(true)))
    if target.airborne? || target.inTwoTurnAttack?("0C9", "0CC")
      target.effects[PBEffects::SmackDown] = true
      if target.inTwoTurnAttack?("0C9", "0CC") # Fly/Bounce. NOTE: Not Sky Drop.
        target.effects[PBEffects::TwoTurnAttack] = nil
        @battle.pbClearChoice(target.index) if !target.movedThisRound?
      end
      target.effects[PBEffects::MagnetRise] = 0
      target.effects[PBEffects::Telekinesis] = 0
      @battle.pbDisplay(_INTL("{1} fell straight down!", target.pbThis))
    end
    chance = pbAdditionalEffectChance(user, target, 40)
    chance2 = pbAdditionalEffectChance(user, target, 40)
    chance3 = pbAdditionalEffectChance(user, target, 40)
    return if chance == 0 && chance2 == 0
    if @battle.pbRandom(100, user, target) < chance
      target.pbLowerStatStage(:DEFENSE,2,user) if target.pbCanLowerStatStage?(:DEFENSE,user,self)
    end
    if @battle.pbRandom(100, user, target) < chance2
      target.pbLowerStatStage(:SPEED,2,user) if target.pbCanLowerStatStage?(:SPEED,user,self)
    end
    if @battle.pbRandom(100, user, target) < chance3
      target.pbParalyze(user) if target.pbCanParalyze?(user, true)
    end
  end
end

class PokeBattle_Move_435 < PokeBattle_Move
  def pbEffectAgainstTarget(user,target)
    chance = pbAdditionalEffectChance(user, target, 20)
    chance2 = pbAdditionalEffectChance(user, target, 20)
    return if chance == 0 && chance2 == 0
    if @battle.pbRandom(100, user, target) < chance
      target.pbConfuse if target.pbCanConfuse?(user,true,self)
    end
    if @battle.pbRandom(100, user, target) < chance2
      target.pbParalyze(user) if target.pbCanParalyze?(user, true)
    end
  end
end

class PokeBattle_Move_436 < PokeBattle_Move
  def pbEffectAgainstTarget(user, target)
    @battle.applyEffect(user, target, :Yawn, 2)
    @battle.applyEffect(user, target, :GastroAcid, true)
    user.pbRecoverHP(user.totalhp / 2)
  end
end

class PokeBattle_Move_437 < PokeBattle_Move
  def pbGetAttackStats(user, target)
    stageMul = [2,2,2,2,2,2, 2, 3,4,5,6,7,8]
    stageDiv = [8,7,6,5,4,3, 2, 2,2,2,2,2,2]
    attackstage = user.stages[:ATTACK] + 6
    attack = user.attack*stageMul[attackstage]/stageDiv[attackstage]
    spatkstage = user.stages[:SPECIAL_ATTACK] + 6
    spatk = user.spatk*stageMul[spatkstage]/stageDiv[spatkstage]
    if attack > spatk
      return user.attack, user.stages[:ATTACK] + 6
    end
    return user.spatk, user.stages[:SPECIAL_ATTACK] + 6
  end
  
  def worksWithNoTargets?;     return true; end
  def pbNumHits(user,targets); return 1;    end

  def pbSelfKO(user)
    return if user.fainted?
    user.pbReduceHP(user.hp,false)
    user.pbItemHPHealCheck
  end
end

class PokeBattle_Move_438 < PokeBattle_TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:SPEED, 1]
  end

  def pbAdditionalEffect(user, target)
    return if target.isShadowPokemon?
    super
  end
end


class PokeBattle_Move_439 < PokeBattle_Move
  def pbEffectGeneral(user)
    @battle.eachOtherSideBattler(user) do |b|
      b.pbResetStatStages
    end
    @battle.pbDisplay(_INTL("{1}'s stat changes were eliminated!", user.pbOpposingTeam))
  end
end

class PokeBattle_Move_440 < PokeBattle_RecoilMove
  def pbIsCritical?(user,target)
    if user.hyperReversed?
      return @battle.pbRandom(100, user, target) < 91
    end
    return super
  end
  def pbRecoilDamage(user,target)
    return (target.damageState.totalHPLost/16.0).round
  end
end

class PokeBattle_Move_441 < PokeBattle_Move
  def hitsFlyingTargets?
    return false;
  end

  def hitsDiggingTargets?
    return true;
  end

  def pbBaseAccuracy(user, target)
    case @battle.field.terrain
    when :Shadow
      return 0
    end
    return super
  end

  def pbAdditionalEffect(user, target)
    return if target.isShadowPokemon?
    return if user.pbOpposingSide.effects[PBEffects::Spikes] >= 3
    user.pbOpposingSide.effects[PBEffects::Spikes] += 1
    @battle.pbDisplay(_INTL("Spikes were scattered all around {1}'s feet!",
                            user.pbOpposingTeam(true)))
  end
end


class PokeBattle_Move_442 < PokeBattle_Move
  def pbEffectGeneral(user)
    @battle.pbDisplay(_INTL("All effects disappeared from the battlefield."))
    user.pbOwnSide.effects.each do |effect|
      if effect.is_a?(Integer)
        effect = 0
      else
        effect = false
      end
    end
    user.pbOpposingSide.effects.each do |effect|
      if effect.is_a?(Integer)
        effect = 0
      else
        effect = false
      end
    end
    @battle.field.effects.each do |effect|
      if effect.is_a?(Integer)
        next if effect > 100
        effect = 0
      else
        effect = false
      end
    end
  end
end

class PokeBattle_Move_443 < PokeBattle_Move
  def pbEffectGeneral(user)
    @battle.eachBattler do |b|
      next if b.hp==1
      next if b.raid
      b.pbReduceHP(b.adjustedCurrenthp/2,false)
    end
    @battle.pbDisplay(_INTL("Each Pokémon's HP was halved!"))
    @battle.eachBattler { |b| b.pbItemHPHealCheck }
  end
end

class PokeBattle_Move_444 < PokeBattle_HyperReverseMove
  def hitsFlyingTargets?
    return true;
  end

  def pbBaseAccuracy(user, target)
    case @battle.pbWeather
    when :ShadowSky
      return 0
    end
    return super
  end
end

class PokeBattle_Move_445 < PokeBattle_WeatherMove
  def initialize(battle,move)
    super
    @weatherType = :ShadowSky
  end
end

class PokeBattle_Move_446 < PokeBattle_RecoilMove
  def pbBaseAccuracy(user, target)
    return 75 if user.hyperReversed?
    return super
  end

  def pbRecoilDamage(user,target)
    return (target.damageState.totalHPLost/2.0).round
  end
end

class PokeBattle_Move_447 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if @battle.field.terrain == :Shadow
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    @battle.pbStartTerrain(user, :Shadow)
  end
end

class PokeBattle_Move_448 < PokeBattle_Move
  def pbMoveFailed?(user, targets)
    if @battle.rules["ohkoclause"]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    target = targets[0]
    return true if !target
    if target.level > user.level || target.raid
      @battle.pbDisplay(_INTL("{1} is unaffected!", target.pbThis))
      return true
    end
    if target.isDynamaxed?
      @battle.pbDisplay(_INTL("But it failed to affect {1}!", target.pbThis(true)))
      return true
    end
    if target.hasActiveAbility?([:STURDY, :SHELLARMORPLUS, :FEAR, :STOPRIGHTTHERE]) && !@battle.moldBreaker
      @battle.pbShowAbilitySplash(target)
      if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
        @battle.pbDisplay(_INTL("But it failed to affect {1}!", target.pbThis(true)))
      else
        @battle.pbDisplay(_INTL("But it failed to affect {1} because of its {2}!",
                                target.pbThis(true), target.abilityName))
      end
      @battle.pbHideAbilitySplash(target)
      return true
    end
    return false
  end

  def pbCalcDamage(user,target,numTargets=1)
    if target.damageState.abyssohko
      return target.totalhp
    end
    return super
  end

  def pbHitEffectivenessMessages(user, target, numTargets = 1)
    if target.fainted? && target.damageState.abyssohko
      @battle.pbDisplay(_INTL("It's a one-hit KO!"))
    end
  end
end

class PokeBattle_Move_449 < PokeBattle_Move
  def pbEffectAgainstTarget(user, target)
    if !target.asleep?
      target.pbSleep if target.pbCanSleep?(user, true)
      @battle.applyEffect(user, target, :Curse)
    else
      [:ATTACK, :DEFENSE, :SPECIAL_ATTACK, :SPECIAL_DEFENSE, :SPEED].each do |stat|
        next if !target.pbCanLowerStatStage?(stat, user)
        target.pbLowerStatStage(stat, 1, user)
      end
    end
  end
end

class PokeBattle_Move_450 < PokeBattle_TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:ATTACK, 1]
  end

  def pbBaseDamage(baseDmg, user, target)
    if target.pbHasAnyStatus? &&
      ((target.effects[PBEffects::Substitute] == 0 && target.effects[PBEffects::RedstoneCube] == 0) || ignoresSubstitute?(user))
      baseDmg *= 2
    end
    return baseDmg
  end

  def pbAdditionalEffect(user,target)
    super
    return if target.damageState.substitute
    target.pbFreeze(user) if target.pbCanFreeze?(user,false,self)
  end
end

class PokeBattle_Move_451 < PokeBattle_Move
  def pbCalcDamage(user,target,numTargets=1)
    super
    target.damageState.calcDamage += user.level * 2 if !user.isFusion?
  end

  def pbAdditionalEffect(user,target)
    randomUp = []
    randomDown = []
    GameData::Stat.each_battle do |s|
      randomUp.push(s.id) if user.pbCanRaiseStatStage?(s.id, user)
      randomDown.push(s.id) if user.pbCanLowerStatStage?(s.id, user)
    end
    if randomUp.length !=0 && randomDown.length != 0
      if randomUp.length>0
        r = @battle.pbRandom(randomUp.length)
        user.pbRaiseStatStage(randomUp[r],2,user,true)
        randomDown.delete(randomUp[r])
      end
      if randomDown.length>0
        r = @battle.pbRandom(randomDown.length)
        user.pbLowerStatStage(randomDown[r],1,user,true)
      end
      user.pbItemStatRestoreCheck if randomDown.length>0
    end
    randomUp = []
    randomDown = []
    GameData::Stat.each_battle do |s|
      randomUp.push(s.id) if target.pbCanRaiseStatStage?(s.id, target)
      randomDown.push(s.id) if target.pbCanLowerStatStage?(s.id, target)
    end
    if randomUp.length !=0 && randomDown.length != 0
      if randomDown.length>0
        r = @battle.pbRandom(randomDown.length)
        target.pbLowerStatStage(randomDown[r],2,target,true)
        randomUp.delete(randomDown[r])
      end
      if randomUp.length>0
        r = @battle.pbRandom(randomUp.length)
        target.pbRaiseStatStage(randomUp[r],1,target,true)
      end
      target.pbItemStatRestoreCheck if randomDown.length>0
    end
  end
end

class PokeBattle_Move_452 < PokeBattle_ProtectMove
  def initialize(battle,move)
    super
    @effect = PBEffects::MaxGuard
  end
end

class PokeBattle_Move_453 < PokeBattle_TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:ATTACK, 1]
  end

  def pbBaseAccuracy(user, target)
    return 0 if [:Rain, :HeavyRain].include?(@battle.pbWeather)
    return super
  end
end

class PokeBattle_Move_454 < PokeBattle_TargetMultiStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:ATTACK, 1, :DEFENSE, 1, :SPEED]
  end

  def pbEffectGeneral(user)
    return if user.pbOpposingSide.effects[PBEffects::Spikes] >= 3
    user.pbOpposingSide.effects[PBEffects::Spikes] += 1
    @battle.pbDisplay(_INTL("Spikes were scattered all around {1}'s feet!",
                            user.pbOpposingTeam(true)))
  end

  def pbAdditionalEffect(user,target)
    super
    return if target.fainted? || target.damageState.substitute
    return if target.effects[PBEffects::MeanLook]>=0
    return if Settings::MORE_TYPE_EFFECTS && target.pbHasType?(:GHOST)
    target.effects[PBEffects::MeanLook] = user.index
    @battle.pbDisplay(_INTL("{1} can no longer escape!",target.pbThis))
  end
end

class PokeBattle_Move_455 < PokeBattle_Move
  def worksWithNoTargets?;     return true; end
  def pbNumHits(user,targets); return 1;    end

  def pbSelfKO(user)
    return if user.fainted?
    user.pbReduceHP(user.hp,false)
    user.pbItemHPHealCheck
  end

  def ignoresReflect?
    return true;
  end

  def pbEffectAfterAllHits(user, target)
    return if target.damageState.unaffected
    if user.pbOpposingSide.effects[PBEffects::LightScreen] > 0
      user.pbOpposingSide.effects[PBEffects::LightScreen] = 0
      @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::Reflect] > 0
      user.pbOpposingSide.effects[PBEffects::Reflect] = 0
      @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", user.pbOpposingTeam))
    end
    if user.pbOpposingSide.effects[PBEffects::AuroraVeil] > 0
      user.pbOpposingSide.effects[PBEffects::AuroraVeil] = 0
      @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", user.pbOpposingTeam))
    end
    if target.pbOwnSide.effects[PBEffects::AuroraVeil] > 0
      target.pbOwnSide.effects[PBEffects::AuroraVeil] = 0
      @battle.pbDisplay(_INTL("{1}'s Aurora Veil wore off!", target.pbTeam))
    end
    if target.pbOwnSide.effects[PBEffects::LightScreen] > 0
      target.pbOwnSide.effects[PBEffects::LightScreen] = 0
      @battle.pbDisplay(_INTL("{1}'s Light Screen wore off!", target.pbTeam))
    end
    if target.pbOwnSide.effects[PBEffects::Reflect] > 0
      target.pbOwnSide.effects[PBEffects::Reflect] = 0
      @battle.pbDisplay(_INTL("{1}'s Reflect wore off!", target.pbTeam))
    end
    if target.pbOwnSide.effects[PBEffects::Mist] > 0
      target.pbOwnSide.effects[PBEffects::Mist] = 0
      @battle.pbDisplay(_INTL("{1}'s Mist faded!", target.pbTeam))
    end
    if target.pbOwnSide.effects[PBEffects::Safeguard] > 0
      target.pbOwnSide.effects[PBEffects::Safeguard] = 0
      @battle.pbDisplay(_INTL("{1} is no longer protected by Safeguard!!", target.pbTeam))
    end
    if target.pbOwnSide.effects[PBEffects::StealthRock] ||
        target.pbOpposingSide.effects[PBEffects::StealthRock]
      target.pbOwnSide.effects[PBEffects::StealthRock] = false
      target.pbOpposingSide.effects[PBEffects::StealthRock] = false
      @battle.pbDisplay(_INTL("{1} blew away stealth rocks!", user.pbThis))
    end
    if target.pbOwnSide.effects[PBEffects::Spikes] > 0 ||
        target.pbOpposingSide.effects[PBEffects::Spikes] > 0
      target.pbOwnSide.effects[PBEffects::Spikes] = 0
      target.pbOpposingSide.effects[PBEffects::Spikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away spikes!", user.pbThis))
    end
    if target.pbOwnSide.effects[PBEffects::ToxicSpikes] > 0 ||
        target.pbOpposingSide.effects[PBEffects::ToxicSpikes] > 0
      target.pbOwnSide.effects[PBEffects::ToxicSpikes] = 0
      target.pbOpposingSide.effects[PBEffects::ToxicSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away poison spikes!", user.pbThis))
    end
    if target.pbOwnSide.effects[PBEffects::FlameSpikes] > 0 ||
        target.pbOpposingSide.effects[PBEffects::FlameSpikes] > 0
      target.pbOwnSide.effects[PBEffects::FlameSpikes] = 0
      target.pbOpposingSide.effects[PBEffects::FlameSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away flame spikes!", user.pbThis))
    end
    if target.pbOwnSide.effects[PBEffects::FrostSpikes] > 0 ||
        target.pbOpposingSide.effects[PBEffects::FrostSpikes] > 0
      target.pbOwnSide.effects[PBEffects::FrostSpikes] = 0
      target.pbOpposingSide.effects[PBEffects::FrostSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away frost spikes!", user.pbThis))
    end
    if target.pbOwnSide.effects[PBEffects::ChargeStones] ||
        target.pbOpposingSide.effects[PBEffects::ChargeStones]
      target.pbOwnSide.effects[PBEffects::ChargeStones] = false
      target.pbOpposingSide.effects[PBEffects::ChargeStones] = false
      @battle.pbDisplay(_INTL("{1} blew away charge stones!", user.pbThis))
    end
    if target.pbOwnSide.effects[PBEffects::StickyWeb] ||
        target.pbOpposingSide.effects[PBEffects::StickyWeb]
      target.pbOwnSide.effects[PBEffects::StickyWeb] = false
      target.pbOpposingSide.effects[PBEffects::StickyWeb] = false
      @battle.pbDisplay(_INTL("{1} blew away sticky webs!", user.pbThis))
    end
    if @battle.field.terrain != :None
      case @battle.field.terrain
      when :Electric
        @battle.pbDisplay(_INTL("The electricity disappeared from the battlefield."))
      when :Grassy
        @battle.pbDisplay(_INTL("The grass disappeared from the battlefield."))
      when :Misty
        @battle.pbDisplay(_INTL("The mist disappeared from the battlefield."))
      when :Psychic
        @battle.pbDisplay(_INTL("The weirdness disappeared from the battlefield."))
      end
      @battle.field.terrain = :None
    end
    if @battle.pbWeather != :None
      @battle.pbDisplay(_INTL("The weather disappeared from the battlefield."))
      @battle.field.weather = :None
    end
  end
end

class PokeBattle_Move_456 < PokeBattle_TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:SPEED, 1]
  end

  def pbEffectGeneral(user)
    return if user.pbOpposingSide.effects[PBEffects::Spikes] >= 3
    user.pbOpposingSide.effects[PBEffects::Spikes] += 1
    @battle.pbDisplay(_INTL("Spikes were scattered all around {1}'s feet!",
                            user.pbOpposingTeam(true)))
  end
end

class PokeBattle_Move_457 < PokeBattle_ProtectMove
  def initialize(battle,move)
    super
    @effect = PBEffects::ShadowBlock
  end

  def pbProtectMessage(user)
    @battle.pbDisplay(_INTL("{1} braced itself!",user.pbThis))
  end
end

class PokeBattle_Move_458 < PokeBattle_Move
  def pbInitialEffect(user,targets,hitNum)
    user.pbRaiseStatStage(2, :ATTACK, user)
    user.pbConfuse() if user.pbCanConfuseSelf?(false)
  end

  def pbEffectAfterAllHits(user,target)
    if !target.damageState.unaffected && user.effects[PBEffects::Outrage]==0
      user.effects[PBEffects::Outrage] = 2+@battle.pbRandom(2, user, target)
      user.currentMove = @id
    end
    if user.effects[PBEffects::Outrage]>0
      user.effects[PBEffects::Outrage] -= 1
    end
  end
end

class PokeBattle_Move_459 < PokeBattle_Move
  def pbEffectAfterAllHits(user, target)
    return if target.damageState.fainted
    user.effects[PBEffects::HyperBeam] = 2
    user.currentMove = @id
  end
end

class PokeBattle_Move_460 < PokeBattle_Move_188
  def pbEffectGeneral(user)
    return if user.pbOpposingSide.effects[PBEffects::GmaxCannonade] > 0
    @battle.applyEffect(user, user.pbOpposingSide, :GmaxCannonade, 4)
    @battle.pbDisplay("The opposing Pokemon were surrounded by water!")
  end
end