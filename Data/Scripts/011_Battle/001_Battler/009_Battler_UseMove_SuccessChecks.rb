class PokeBattle_Battler
  #=============================================================================
  # Decide whether the trainer is allowed to tell the Pokémon to use the given
  # move. Called when choosing a command for the round.
  # Also called when processing the Pokémon's action, because these effects also
  # prevent Pokémon action. Relevant because these effects can become active
  # earlier in the same round (after choosing the command but before using the
  # move) or an unusable move may be called by another move such as Metronome.
  #=============================================================================
  def pbCanChooseMove?(move,commandPhase,showMessages=true,specialUsage=false)
    case move.function
    when "012", "174"
      if @turnCount > 1
        if showMessages
          @battle.pbDisplay(_INTL("But it failed!"))
        end
        return false
      end
    when "180", "203", "370", "444"
      if @lastRegularMoveUsed == move.id && !specialUsage
        if showMessages
          @battle.pbDisplay(_INTL("But it failed!"))
        end
        return false
      end
    when "368"
      return false if @status == :None
    when "371"
      return false if [:Hail, :Snow].include?(@battle.pbWeather)
    end
    # Disable
    if @effects[PBEffects::DisableMove]==move.id && !specialUsage
      if showMessages
        msg = _INTL("{1}'s {2} is disabled!",pbThis,move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # Heal Block
    if @effects[PBEffects::HealBlock]>0 && move.healingMove?
      if showMessages
        msg = _INTL("{1} can't use {2} because of Heal Block!",pbThis,move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # Gravity
    if (@battle.field.effects[PBEffects::Gravity]>0 || hasActiveEmera?(:HEAVYCORE)) && move.unusableInGravity?
      if showMessages
        msg = _INTL("{1} can't use {2} because of gravity!",pbThis,move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # Throat Chop
    if @effects[PBEffects::ThroatChop]>0 && move.soundMove?
      if showMessages
        msg = _INTL("{1} can't use {2} because of Throat Chop!",pbThis,move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # Choice Band
    if @effects[PBEffects::ChoiceBand]
      if (hasActiveItem?([:CHOICEBAND,:CHOICESPECS,:CHOICESCARF, :NETHERITECHESTPLATE, :MANKEYSCARF]) || hasActiveAbility?(:GORILLATACTICS)) &&
         pbHasMove?(@effects[PBEffects::ChoiceBand]) && !isDynamaxed?
        if move.id!=@effects[PBEffects::ChoiceBand] && pbHasMove?(move.id)
          if showMessages
            choicename = itemName
            choicename = @ability.name if hasActiveAbility?(:GORILLATACTICS)
            msg = _INTL("{1} allows the use of only {2}!",choicename,
               GameData::Move.get(@effects[PBEffects::ChoiceBand]).name)
            (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
          end
          return false
        end
      else
        @effects[PBEffects::ChoiceBand] = nil
      end
    end
    # Taunt
    if @effects[PBEffects::Taunt]>0 && move.statusMove? && move.name != "The Skeleton Appears" && !hasActiveEmera?(:STICKYKEY) && !hasActiveEmera?(:KEY)
      if showMessages
        msg = _INTL("{1} can't use {2} after the taunt!",pbThis,move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # Torment
    if @effects[PBEffects::Torment] && !@effects[PBEffects::Instructed] &&
       @lastMoveUsed && move.id==@lastMoveUsed && move.id!=@battle.struggle.id && !isDynamaxed?
      if showMessages
        msg = _INTL("{1} can't use the same move twice in a row due to the torment!",pbThis)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # Imprison
    @battle.eachOtherSideBattler(@index) do |b|
      next if !b.effects[PBEffects::Imprison] || !b.pbHasMove?(move.id)
      next if @raid
      if showMessages
        msg = _INTL("{1} can't use its sealed {2}!",pbThis,move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # Assault Vest (prevents choosing status moves but doesn't prevent
    # executing them)
    if (hasActiveItem?([:ASSAULTVEST, :DIAMONDCHESTPLATE, :HEAVYSUIT]) || hasActiveAbility?(:BULLETPROOFPLUS)) && move.statusMove? && commandPhase
      if showMessages
        msg = _INTL("The effects of the {1} prevent status moves from being used!",
           itemName)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # Belch
    return false if !move.pbCanChooseMove?(self,commandPhase,showMessages)
    return true
  end

  #=============================================================================
  # Obedience check
  #=============================================================================
  # Return true if Pokémon continues attacking (although it may have chosen to
  # use a different move in disobedience), or false if attack stops.
  def pbObedienceCheck?(choice)
    return true if usingMultiTurnAttack?
    return true if choice[0]!=:UseMove
    return true if !@battle.internalBattle
    #return true if !@battle.pbOwnedByPlayer?(@index)
    # Pokémon may be disobedient; calculate if it is
    # badgeLevel = 10 * (@battle.pbPlayer.badge_count + 1)
    # badgeLevel = GameData::GrowthRate.max_level if @battle.pbPlayer.badge_count >= 8
    # if (@pokemon.foreign?(@battle.pbPlayer) && @level>badgeLevel) || @pokemon.force_disobey
    #   a = ((@level+badgeLevel)*@battle.pbRandom(256)/256).floor
    #   disobedient |= (a>=badgeLevel)
    # end
    return true if pbHyperModeObedience(choice[2])
    # Pokémon is disobedient; make it do something else
    return pbDisobey(choice)
  end

  def pbDisobey(choice)
    move = choice[2]
    PBDebug.log("[Disobedience] #{pbThis} disobeyed")
    @effects[PBEffects::Rage] = false
    # Do nothing if using Snore/Sleep Talk
    #b = ((@level+badgeLevel)*@battle.pbRandom(256)/256).floor
    # Use another move
    case rand(4)
    when 0
      return false if !@battle.pbCanShowFightMenu?(@index)
      otherMoves = []
      eachMoveWithIndex do |_m,i|
        next if i==choice[1]
        otherMoves.push(i) if @battle.pbCanChooseMove?(@index,i,false)
      end
      return false if otherMoves.length==0   # No other move to use; do nothing
      newChoice = otherMoves[@battle.pbRandom(otherMoves.length)]
      choice[1] = newChoice
      choice[2] = @moves[newChoice]
      choice[3] = -1
      @battle.pbDisplay(_INTL("{1} selfishly used {2} without orders!",pbThis, @moves[newChoice].name))
      return true
    when 1
      @battle.pbDisplay(_INTL("Unbelievable! {1} ignored orders and attacked a trainer (todo)!",pbThis))
      return false
    when 2
      @battle.pbDisplay(_INTL("{1} is in Hyper Reverse Mode! It's too confused to do anything!",pbThis))
      return false
    when 3
      canSwitch = false
      @battle.eachInTeamFromBattlerIndex(@index) do |_pkmn,i|
        next if !@battle.pbCanSwitchLax?(@index,i)
        canSwitch = true
        break
      end
      return true if !canSwitch
      @battle.pbDisplay(_INTL("{1} ignored orders and returned to its ball!",pbThis))
      newPkmn = @battle.pbGetReplacementPokemonIndex(@index)
      return false if newPkmn<0
      @battle.pbRecallAndReplace(@index, newPkmn)
      @battle.pbClearChoice(@index)
      @battle.battlers[newPkmn].pbEffectsOnSwitchIn(true) if @battle.battlers[newPkmn]
      return false
    end
    # c = @level-badgeLevel
    # r = @battle.pbRandom(256)
    # # Fall asleep
    # if r<c && pbCanSleep?(self,false)
    #   pbSleepSelf(_INTL("{1} began to nap!",pbThis))
    #   return false
    # end
    # # Hurt self in confusion
    # r -= c
    # if r < c && @status != :SLEEP
    #   pbConfusionDamage(_INTL("{1} won't obey! It hurt itself in its confusion!",pbThis))
    #   return false
    # end
    # # Show refusal message and do nothing
    # case @battle.pbRandom(4)
    # when 0 then @battle.pbDisplay(_INTL("{1} won't obey!",pbThis))
    # when 1 then @battle.pbDisplay(_INTL("{1} turned away!",pbThis))
    # when 2 then @battle.pbDisplay(_INTL("{1} is loafing around!",pbThis))
    # when 3 then @battle.pbDisplay(_INTL("{1} pretended not to notice!",pbThis))
    # end
    return false
  end

  #=============================================================================
  # Check whether the user (self) is able to take action at all.
  # If this returns true, and if PP isn't a problem, the move will be considered
  # to have been used (even if it then fails for whatever reason).
  #=============================================================================
  def pbTryUseMove(choice,move,specialUsage,skipAccuracyCheck)
    return true if move.id == :KNIFE
    # Check whether it's possible for self to use the given move
    # NOTE: Encore has already changed the move being used, no need to have a
    #       check for it here.
    if !pbCanChooseMove?(move,false,true,specialUsage)
      @lastMoveFailed = true
      return false
    end
    # Check whether it's possible for self to do anything at all
    if @effects[PBEffects::SkyDrop]>=0   # Intentionally no message here
      PBDebug.log("[Move failed] #{pbThis} can't use #{move.name} because of being Sky Dropped")
      return false
    end
    if @effects[PBEffects::HyperBeam]>0   # Intentionally before Truant
      @battle.pbDisplay(_INTL("{1} must recharge!",pbThis))
      return false
    end
    if choice[1]==-2   # Battle Palace
      @battle.pbDisplay(_INTL("{1} appears incapable of using its power!",pbThis))
      return false
    end
    # Skip checking all applied effects that could make self fail doing something
    return true if skipAccuracyCheck
    # Check status problems and continue their effects/cure them
    if @status == :SLEEP && !hasActiveAbility?([:TRUEEYE, :GUTSPLUS])
      if @battle.pbRandom(100, self, nil, false) < ((@battle.pbWeather == :Snow || @battle.pbWeather == :Hail) ? 66 : 33)
        pbContinueStatus
        if !move.usableWhenAsleep?   # Snore/Sleep Talk
          @lastMoveFailed = true
          return false
        end
      end
    end
    if @battle.caughtOffGuard && @battle.turnCount == 0 && !@battle.pbOwnedByPlayer?(@index)
      @battle.pbDisplay(_INTL("{1} was caught off guard and couldn't move!",pbThis))
      return false
    end
     # Obedience check
    return false if !pbObedienceCheck?(choice)
    # Truant
    if hasActiveAbility?([:TRUANT, :TRUANTPLUS])
      @effects[PBEffects::Truant] = !@effects[PBEffects::Truant]
      if !@effects[PBEffects::Truant]   # True means loafing, but was just inverted
        @battle.pbShowAbilitySplash(self)
        @battle.pbDisplay(_INTL("{1} is loafing around!",pbThis))
        if hasActiveAbility?(:TRUANTPLUS)
          pbUseMoveSimple(:SLACKOFF)
        else
          @lastMoveFailed = true
        end
        @battle.pbHideAbilitySplash(self)
        return false
      end
    end
    # Flinching
    if @effects[PBEffects::Flinch]
      @battle.pbDisplay(_INTL("{1} cringed and couldn't move!",pbThis))
      if abilityActive?
        BattleHandlers.triggerAbilityOnFlinch(self.ability,self,@battle)
      end
      @lastMoveFailed = true
      return false
    end
    # Confusion
    if @effects[PBEffects::Confusion]>0
      @effects[PBEffects::Confusion] -= 1
      if @effects[PBEffects::Confusion]<=0
        pbCureConfusion
        @battle.pbDisplay(_INTL("{1} snapped out of its confusion.",pbThis))
      else
        @battle.pbCommonAnimation("Confusion",self)
        @battle.pbDisplay(_INTL("{1} is confused!",pbThis))
        if @battle.pbRandom(100, self, nil, false)<33
          pbConfusionDamage(_INTL("It hurt itself in its confusion!"))
          @lastMoveFailed = true
          return false
        end
      end
    end
    # Paralysis
    if @status == :PARALYSIS
      if @battle.pbRandom(8, self, nil, false)==0 && !hasActiveAbility?([:QUICKFEET, :GUTSPLUS])
        pbContinueStatus
        @lastMoveFailed = true
        return false
      end
    end
    # Infatuation
    if @effects[PBEffects::Attract]>=0
      @battle.pbCommonAnimation("Attract",self)
      @battle.pbDisplay(_INTL("{1} is in love with {2}!",pbThis,
         @battle.battlers[@effects[PBEffects::Attract]].pbThis(true)))
      if @battle.pbRandom(100, self, nil, false)<50
        @battle.pbDisplay(_INTL("{1} is immobilized by love!",pbThis))
        @lastMoveFailed = true
        return false
      end
    end
    return true
  end

  #=============================================================================
  # Initial success check against the target. Done once before the first hit.
  # Includes move-specific failure conditions, protections and type immunities.
  #=============================================================================
  def pbSuccessCheckAgainstTarget(move,user,target)
    typeMod = move.pbCalcTypeMod(move.calcType,user,target)
    target.damageState.typeMod = typeMod
    # Two-turn attacks can't fail here in the charging turn
    return true if user.effects[PBEffects::TwoTurnAttack]
    # Move-specific failures
    return false if move.pbFailsAgainstTarget?(user,target)
    # Immunity to priority moves because of Psychic Terrain
    if @battle.field.terrain == :Psychic && target.affectedByTerrain? && target.opposes?(user) && @battle.choices[user.index] &&
       @battle.choices[user.index][4]>0   # Move priority saved from pbCalculatePriority
      @battle.pbDisplay(_INTL("{1} surrounds itself with psychic terrain!",target.pbThis))
      return false
    end
    if !user.hasActiveAbility?([:UNSEENFIST, :PIERCINGDRILL, :TRUANTPLUS, :GOLDENRATIO])
      # Crafty Shield
      if target.pbOwnSide.effects[PBEffects::CraftyShield] && user.index!=target.index &&
         move.statusMove? && !move.pbTarget(user).targets_all && !user.hasActiveAbility?(:CHARGEDEXPLOSIVE)
        @battle.pbCommonAnimation("CraftyShield",target)
        @battle.pbDisplay(_INTL("Crafty Shield protected {1}!",target.pbThis(true)))
        target.damageState.protected = true
        @battle.successStates[user.index].protected = true
        return false
      end
      # Wide Guard
      if target.pbOwnSide.effects[PBEffects::WideGuard] && user.index!=target.index &&
         move.pbTarget(user).num_targets > 1 && !user.hasActiveAbility?(:CHARGEDEXPLOSIVE)
        @battle.pbCommonAnimation("WideGuard",target)
        @battle.pbDisplay(_INTL("Wide Guard protected {1}!",target.pbThis(true)))
        target.damageState.protected = true
        @battle.successStates[user.index].protected = true
        return false
      end
      if target != user
        # MaxGuard
        if target.effects[PBEffects::MaxGuard]
          @battle.pbCommonAnimation("Protect",target)
          @battle.pbDisplay(_INTL("{1} protected itself!",target.pbThis))
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          return false
        end
      end
      if move.canProtectAgainst? && !user.hasActiveAbility?(:CHARGEDEXPLOSIVE)
        # Quick Guard
        if target.pbOwnSide.effects[PBEffects::QuickGuard] && @battle.choices[user.index] &&
           @battle.choices[user.index][4]>0   # Move priority saved from pbCalculatePriority
          @battle.pbCommonAnimation("QuickGuard",target)
          @battle.pbDisplay(_INTL("Quick Guard protected {1}!",target.pbThis(true)))
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          return false
        end
        # Protect
        if target.effects[PBEffects::Protect]
          @battle.pbCommonAnimation("Protect",target)
          @battle.pbDisplay(_INTL("{1} protected itself!",target.pbThis))
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          return false
        end
        # King's Shield
        if target.effects[PBEffects::KingsShield] && move.damagingMove?
          @battle.pbCommonAnimation("KingsShield",target)
          @battle.pbDisplay(_INTL("{1} protected itself!",target.pbThis))
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect?
            if user.pbCanLowerStatStage?(:ATTACK)
              user.pbLowerStatStage(:ATTACK,1,nil)
            end
          end
          return false
        end
        # Obstruct
        if target.effects[PBEffects::Obstruct] && move.damagingMove?
          @battle.pbCommonAnimation("KingsShield",target)
          @battle.pbDisplay(_INTL("{1} protected itself!",target.pbThis))
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect?
            if user.pbCanLowerStatStage?(:DEFENSE)
              user.pbLowerStatStage(:DEFENSE,2,nil)
            end
          end
          return false
        end
        # Spiky Shield
        if target.effects[PBEffects::SpikyShield]
          @battle.pbCommonAnimation("SpikyShield",target)
          @battle.pbDisplay(_INTL("{1} protected itself!",target.pbThis))
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect?
            @battle.scene.pbDamageAnimation(user)
            user.pbReduceHP(user.totalhp/8,false)
            @battle.pbDisplay(_INTL("{1} was hurt!",user.pbThis))
            user.pbItemHPHealCheck
          end
          return false
        end
        if target.effects[PBEffects::SpikyShield]
          @battle.pbCommonAnimation("SpikyShield",target)
          @battle.pbDisplay(_INTL("{1} protected itself!",target.pbThis))
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          @battle.scene.pbDamageAnimation(user)
          user.pbReduceHP(user.totalhp/4,false)
          @battle.pbDisplay(_INTL("{1} was hurt!",user.pbThis))
          user.pbItemHPHealCheck
          return false
        end
        # Baneful Bunker
        if target.effects[PBEffects::BanefulBunker]
          @battle.pbCommonAnimation("BanefulBunker",target)
          @battle.pbDisplay(_INTL("{1} protected itself!",target.pbThis))
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect?
            user.pbPoison(target) if user.pbCanPoison?(target,false)
          end
          return false
        end
        # Burning Bulwark
        if target.effects[PBEffects::BurningBulwark]
          @battle.pbCommonAnimation("BanefulBunker",target)
          @battle.pbDisplay(_INTL("{1} protected itself!",target.pbThis))
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect?
            user.pbBurn(target) if user.pbCanBurn?(target,false)
          end
          return false
        end
        # Mat Block
        if target.pbOwnSide.effects[PBEffects::MatBlock] && move.damagingMove?
          # NOTE: Confirmed no common animation for this effect.
          @battle.pbDisplay(_INTL("{1} was blocked by the kicked-up mat!",move.name))
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          return false
        end
      end
    end
    # Magic Coat/Magic Bounce
    if move.canMagicCoat? && !target.semiInvulnerable? && target.opposes?(user)
      if target.effects[PBEffects::MagicCoat]
        target.damageState.magicCoat = true
        target.effects[PBEffects::MagicCoat] = false
        return false
      end
      if target.hasActiveAbility?([:MAGICBOUNCE, :ENDER, :POWERBOUNCE, :PRANKINGMIRROR]) && !@battle.moldBreaker &&
         !target.effects[PBEffects::MagicBounce]
        target.damageState.magicBounce = true
        target.effects[PBEffects::MagicBounce] = true
        return false
      end
    end
    # Immunity because of ability (intentionally before type immunity check)
    if target.hasActiveAbility?(:GOODASGOLD) && target != user && move.statusMove?()
      @battle.pbDisplay(_INTL("It doesn't affect {1}...",target.pbThis(true)))
      return false
    end
    if target.hasActiveItem?(:BLACKKNIFE) && target != user && move.statusMove?()
      @battle.pbDisplay(_INTL("Your ACTs do nothing to this foe."))
      return false
    end
    if target.species == :CREEPER && move.calcType == :ELECTRIC
      @battle.pbDisplay(_INTL("{1} got charged by the attack!",target.pbThis(true).capitalize))
      @battle.pbMegaEvolve(target.index, true)
      return false
    end
    return false if move.pbImmunityByAbility(user,target)
    # Type immunity
    if move.pbDamagingMove? && Effectiveness.ineffective?(typeMod)
      PBDebug.log("[Target immune] #{target.pbThis}'s type immunity")
      @battle.pbDisplay(_INTL("It doesn't affect {1}...",target.pbThis(true)))
      return false
    end
    # Dark-type immunity to moves made faster by Prankster
    if user.effects[PBEffects::Prankster] &&
       target.pbHasType?(:DARK) && target.opposes?(user) && !user.hasActiveItem?(:BLACKSHARD)
      PBDebug.log("[Target immune] #{target.pbThis} is Dark-type and immune to Prankster-boosted moves")
      @battle.pbDisplay(_INTL("It doesn't affect {1}...",target.pbThis(true)))
      return false
    end
    # Airborne-based immunity to Ground moves
    if move.damagingMove? && move.calcType == :GROUND &&
       target.airborne? && (!move.hitsFlyingTargets? || target.isFusionOf(:FANROTOM))
      if target.hasLevitate? && !@battle.moldBreaker
        @battle.pbShowAbilitySplash(target)
        if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
          @battle.pbDisplay(_INTL("{1} avoided the attack!",target.pbThis))
        else
          @battle.pbDisplay(_INTL("{1} avoided the attack with {2}!",target.pbThis,target.abilityName))
        end
        @battle.pbHideAbilitySplash(target)
        return false
      end
      if target.hasActiveItem?([:AIRBALLOON, :BUNDLEOFBALLOONS, :FLIGHTLESSWINGSUIT])
        @battle.pbDisplay(_INTL("{1}'s {2} makes Ground moves miss!",target.pbThis,target.itemName))
        return false
      end
      if target.effects[PBEffects::MagnetRise]>0
        @battle.pbDisplay(_INTL("{1} makes Ground moves miss with Magnet Rise!",target.pbThis))
        return false
      end
      if target.effects[PBEffects::Telekinesis]>0
        @battle.pbDisplay(_INTL("{1} makes Ground moves miss with Telekinesis!",target.pbThis))
        return false
      end
    end
    # Immunity to powder-based moves
    if move.powderMove?
      if target.pbHasType?(:GRASS) && Settings::MORE_TYPE_EFFECTS
        PBDebug.log("[Target immune] #{target.pbThis} is Grass-type and immune to powder-based moves")
        @battle.pbDisplay(_INTL("It doesn't affect {1}...",target.pbThis(true)))
        return false
      end
      if target.hasActiveAbility?(:OVERCOAT) && !@battle.moldBreaker
        @battle.pbShowAbilitySplash(target)
        if PokeBattle_SceneConstants::USE_ABILITY_SPLASH
          @battle.pbDisplay(_INTL("It doesn't affect {1}...",target.pbThis(true)))
        else
          @battle.pbDisplay(_INTL("It doesn't affect {1} because of its {2}.",target.pbThis(true),target.abilityName))
        end
        @battle.pbHideAbilitySplash(target)
        return false
      end
      if target.hasActiveItem?(:SAFETYGOGGLES)
        PBDebug.log("[Item triggered] #{target.pbThis} has Safety Goggles and is immune to powder-based moves")
        @battle.pbDisplay(_INTL("It doesn't affect {1}...",target.pbThis(true)))
        return false
      end
    end
    # Substitute
    if (target.effects[PBEffects::Substitute]>0 || target.effects[PBEffects::RedstoneCube]>0) && move.statusMove? &&
       !move.ignoresSubstitute?(user) && user.index!=target.index
      PBDebug.log("[Target immune] #{target.pbThis} is protected by its Substitute")
      @battle.pbDisplay(_INTL("{1} avoided the attack!",target.pbThis(true)))
      return false
    end
    return true
  end

  #=============================================================================
  # Per-hit success check against the target.
  # Includes semi-invulnerable move use and accuracy calculation.
  #=============================================================================
  def pbSuccessCheckPerHit(move,user,target,skipAccuracyCheck)
    # Two-turn attacks can't fail here in the charging turn
    return true if user.effects[PBEffects::TwoTurnAttack]
    # Lock-On
    return true if user.effects[PBEffects::LockOn]>0 &&
                   user.effects[PBEffects::LockOnPos]==target.index
    # Toxic
    return true if move.pbOverrideSuccessCheckPerHit(user,target)
    miss = false; hitsInvul = false
    # No Guard
    hitsInvul = true if user.hasActiveAbility?([:NOGUARD, :NOMERCY]) ||
                        target.hasActiveAbility?([:NOGUARD, :NOMERCY])
    # Future Sight
    hitsInvul = true if @battle.futureSight
    # Helping Hand
    hitsInvul = true if move.function=="09C"
    if !hitsInvul
      # Semi-invulnerable moves
      if target.effects[PBEffects::TwoTurnAttack]
        if target.inTwoTurnAttack?("0C9","0CC","0CE")   # Fly, Bounce, Sky Drop
          miss = true if !move.hitsFlyingTargets?
        elsif target.inTwoTurnAttack?("0CA")            # Dig
          miss = true if !move.hitsDiggingTargets?
        elsif target.inTwoTurnAttack?("0CB")            # Dive
          miss = true if !move.hitsDivingTargets?
        elsif target.inTwoTurnAttack?("0CD","14D")      # Shadow Force, Phantom Force
          miss = true
        end
      end
      if target.effects[PBEffects::SkyDrop]>=0 &&
         target.effects[PBEffects::SkyDrop]!=user.index
        miss = true if !move.hitsFlyingTargets?
      end
    end
    if user.hasActiveItem?(:MANKEYPAW)
      miss = true if @battle.pbRandom(2, user, target)==1
    end
    if !miss
      # Called by another move
      return true if skipAccuracyCheck
      # Accuracy check
      return true if move.pbAccuracyCheck(user,target)   # Includes Counter/Mirror Coat
    end
    # Missed
    PBDebug.log("[Move failed] Failed pbAccuracyCheck or target is semi-invulnerable")
    return false
  end

  #=============================================================================
  # Message shown when a move fails the per-hit success check above.
  #=============================================================================
  def pbMissMessage(move,user,target)
    if target.damageState.affectionmiss
      if target.pbOwnedByPlayer?
        @battle.pbDisplay(_INTL("{1} avoided the move in time with your shout!",target.pbThis))
      else
        @battle.pbDisplay(_INTL("{1} avoided the move in time with {2}'s shout!",target.pbThis, target.pokemon.owner.name))
      end
    elsif move.pbTarget(user).num_targets > 1
      @battle.pbDisplay(_INTL("{1} avoided the attack!",target.pbThis))
    elsif target.effects[PBEffects::TwoTurnAttack]
      @battle.pbDisplay(_INTL("{1} avoided the attack!",target.pbThis))
    elsif !move.pbMissMessage(user,target)
      @battle.pbDisplay(_INTL("{1}'s attack missed!",user.pbThis))
    end
    if user.hasActiveItem?(:BLUNDERPOLICY)
      if user.pbCanRaiseStatStage?(:SPEED,user,self)
        battle.pbDisplay(_INTL("{1} used its {2}!",user.pbThis,user.itemName))
        user.pbHeldItemTriggered(user.item)
        user.pbRaiseStatStage(:SPEED,2,user)
      end
    end
    if user.hasActiveEmera?(:COMEBACKEMERA)
      user.tempability = EMERADICT[:COMEBACKEMERA][:name]
      @battle.pbShowAbilitySplash(user)
      user.pbRaiseStatStage(:ACCURACY,1,user) if user.pbCanRaiseStatStage?(:ACCURACY)
      @battle.pbHideAbilitySplash(user)
    end
  end
end
