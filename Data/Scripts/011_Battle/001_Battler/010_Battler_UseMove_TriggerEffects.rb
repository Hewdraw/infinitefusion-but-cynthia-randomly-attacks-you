class PokeBattle_Battler
  #=============================================================================
  # Effect per hit
  #=============================================================================
  #

  def triggerAbilityEffectsOnHit(move,user,target)
    # Target's ability
    if target.abilityActive?(true)
      oldHP = user.hp
      BattleHandlers.triggerTargetAbilityOnHit(target.ability,target,user,move,@battle)
      user.pbItemHPHealCheck if user.hp<oldHP
    end
    BattleHandlers.triggerTargetAbilityOnHit(:EMERA,target,user,move,@battle)
    # User's ability
    if user.abilityActive?(true)
      BattleHandlers.triggerUserAbilityOnHit(user.ability,user,target,move,@battle)
      user.pbItemHPHealCheck
    end
    if user.hasActiveItem?(:ELECTIRIZER) && move.contactMove? && @battle.pbRandom(100, user, target)<30 && user.isFusionOf([:ELEKID, :ELECTABUZZ, :ELECTIVIRE])
      if target.pbCanParalyze?(user,false)
        target.pbParalyze?(user)
      end
    end
  end

  def pbEffectsOnMakingHit(move,user,target)
    if target.damageState.calcDamage>0 && !target.damageState.substitute
      triggerAbilityEffectsOnHit(move,user,target)
      # Target's item
      if target.itemActive?(true)
        oldHP = user.hp
        BattleHandlers.triggerTargetItemOnHit(target.item,target,user,move,@battle)
        user.pbItemHPHealCheck if user.hp<oldHP
      end
    end
    if target.opposes?(user)
      # Rage
      if target.effects[PBEffects::Rage] && !target.fainted?
        if target.pbCanRaiseStatStage?(:ATTACK,target)
          @battle.pbDisplay(_INTL("{1}'s rage is building!",target.pbThis))
          target.pbRaiseStatStage(:ATTACK,1,target)
        end
      end
      # Beak Blast
      if target.effects[PBEffects::BeakBlast]
        PBDebug.log("[Lingering effect] #{target.pbThis}'s Beak Blast")
        if move.pbContactMove?(user) && user.affectedByContactEffect?
          target.pbBurn(user) if target.pbCanBurn?(user,false,self)
        end
      end
      # Shell Trap (make the trapper move next if the trap was triggered)
      if target.effects[PBEffects::ShellTrap] &&
         @battle.choices[target.index][0]==:UseMove && !target.movedThisRound?
        if target.damageState.hpLost>0 && !target.damageState.substitute && move.physicalMove?
          target.tookPhysicalHit              = true
          target.effects[PBEffects::MoveNext] = true
          target.effects[PBEffects::Quash]    = 0
        end
      end
      if target.effects[PBEffects::ShadowBlock] && move.physicalMove?
        user.effects[PBEffects::LeechSeed] = target.index
        @battle.pbDisplay(_INTL("{1} was seeded!",user.pbThis))
        user.pbOwnSide.effects[PBEffects::ShadowRock] = true
        @battle.pbDisplay(_INTL("Shadowy stones float in the air around {1}!",
                                user.pbTeam(true)))

      end
      # Grudge
      if target.effects[PBEffects::Grudge] && target.fainted?
        move.pp = 0
        @battle.pbDisplay(_INTL("{1}'s {2} lost all of its PP due to the grudge!",
           user.pbThis,move.name))
      end
      # Destiny Bond (recording that it should apply)
      if target.effects[PBEffects::DestinyBond] && target.fainted?
        if user.effects[PBEffects::DestinyBondTarget]<0
          user.effects[PBEffects::DestinyBondTarget] = target.index
        end
      end
    end
  end

  #=============================================================================
  # Effects after all hits (i.e. at end of move usage)
  #=============================================================================
  def pbEffectsAfterMove(user,targets,move,numHits)
    # Defrost
    # if move.damagingMove?
    #   targets.each do |b|
    #     next if b.damageState.unaffected || b.damageState.substitute
    #     next if b.status != :FROZEN
    #     # NOTE: Non-Fire-type moves that thaw the user will also thaw the
    #     #       target (in Gen 6+).
    #     if move.calcType == :FIRE || (Settings::MECHANICS_GENERATION >= 6 && move.thawsUser?)
    #       b.pbCureStatus
    #     end
    #   end
    # end
    if move.shadowMove?(user) || [:SHADOWBALL, :SHADOWPUNCH, :SHADOWCLAW, :SHADOWSNEAK, :SHADOWFORCE, :SHADOWBONE].include?(move.id)
      battle.eachBattler do |b|
        next if !b.isShadowPokemon?
        next if b.fainted?
        if b.affectedByTerrain? && @battle.field.terrain == :Shadow
          next if (@battle.pbRandom(100, user, nil, false) >= 30 || (@battle.pbRandom(100, user, nil, false) >= 40 && user.hasActiveAbility?(:RAVENOUS)))
        else
          next if (@battle.pbRandom(100, user, nil, false) >= 15 || (@battle.pbRandom(100, user, nil, false) >= 20 && user.hasActiveAbility?(:RAVENOUS)))
        end
        b.pbHyperReverse(b) if b.pbCanHyperReverse?(b, true)
      end
    end
    # Destiny Bond
    # NOTE: Although Destiny Bond is similar to Grudge, they don't apply at
    #       the same time (although Destiny Bond does check whether it's going
    #       to trigger at the same time as Grudge).
    if user.effects[PBEffects::DestinyBondTarget]>=0 && !user.fainted? && !user.isDynamaxed? && !user.raid
      dbName = @battle.battlers[user.effects[PBEffects::DestinyBondTarget]].pbThis
      @battle.pbDisplay(_INTL("{1} took its attacker down with it!",dbName))
      user.pbReduceHP(user.hp,false)
      user.pbItemHPHealCheck
      user.pbFaint
      @battle.pbJudgeCheckpoint(user)
    end
    # User's ability
    if user.abilityActive?
      BattleHandlers.triggerUserAbilityEndOfMove(user.ability,user,targets,move,@battle)
    end
    BattleHandlers.triggerUserAbilityEndOfMove(:EMERA,user,targets,move,@battle)
    # Consume user's Gem
    if user.effects[PBEffects::GemConsumed]
      # NOTE: The consume animation and message for Gems are shown immediately
      #       after the move's animation, but the item is only consumed now.
      user.pbConsumeItem
    end
    # Pokémon switching caused by Roar, Whirlwind, Circle Throw, Dragon Tail
    switchedBattlers = []
    move.pbSwitchOutTargetsEffect(user,targets,numHits,switchedBattlers)
    # Target's item, user's item, target's ability (all negated by Sheer Force)
    if move.addlEffect==0 || !user.hasActiveAbility?([:SHEERFORCE, :SHEERFORCEPLUS]) || user.isDynamaxed?
      pbEffectsAfterMove2(user,targets,move,numHits,switchedBattlers)
    end
    # Some move effects that need to happen here, i.e. U-turn/Volt Switch
    # switching, Baton Pass switching, Parting Shot switching, Relic Song's form
    # changing, Fling/Natural Gift consuming item.
    if !switchedBattlers.include?(user.index)
      move.pbEndOfMoveUsageEffect(user,targets,numHits,switchedBattlers)
    end
    if numHits>0
      @battle.eachBattler { |b| b.pbItemEndOfMoveCheck }
    end
    if user.hasActiveEmera?(:EJEECTBALLS)
      return if user.fainted? || numHits==0
      return if switchedBattlers.include?(user.index)
      return if user.effects[PBEffects::Ingrain]
      roarSwitched = []
      newPkmn = @battle.pbGetReplacementPokemonIndex(b.index,true)   # Random
      return if newPkmn<0
      @battle.pbRecallAndReplace(b.index, newPkmn, true)
      switchedBattlers.push(b.index)
      roarSwitched.push(b.index)
      if roarSwitched.length>0
        @battle.pbPriority(true).each do |b|
          b.pbEffectsOnSwitchIn(true) if roarSwitched.include?(b.index)
        end
      end
    end
  end

  # Everything in this method is negated by Sheer Force.
  def pbEffectsAfterMove2(user,targets,move,numHits,switchedBattlers)
    hpNow = user.hp   # Intentionally determined now, before Shell Bell
    # Target's held item (Eject Button, Red Card)
    switchByItem = []
    @battle.pbPriority(true).each do |b|
      next if !targets.any? { |targetB| targetB.index==b.index }
      next if b.damageState.unaffected || b.damageState.calcDamage==0 ||
         switchedBattlers.include?(b.index)
      next if !b.itemActive?
      BattleHandlers.triggerTargetItemAfterMoveUse(b.item,b,user,move,switchByItem,@battle)
    end
    @battle.moldBreaker = false if switchByItem.include?(user.index)
    @battle.pbPriority(true).each do |b|
      b.pbEffectsOnSwitchIn(true) if switchByItem.include?(b.index)
    end
    switchByItem.each { |idxB| switchedBattlers.push(idxB) }
    # User's held item (Life Orb, Shell Bell)
    if !switchedBattlers.include?(user.index) && user.itemActive?
      BattleHandlers.triggerUserItemAfterMoveUse(user.item,user,targets,move,numHits,@battle)
    end
    # Target's ability (Berserk, Color Change, Emergency Exit, Pickpocket, Wimp Out)
    switchWimpOut = []
    @battle.pbPriority(true).each do |b|
      if move.id == :STRUGGLE && b.hasActiveAbility?(:THEMOON)
        b.pbRaiseStatStageByAbility(:ATTACK,1,b,true,GameData::Ability.get(:THEMOON).name)
      end
      next if !targets.any? { |targetB| targetB.index==b.index }
      next if b.damageState.unaffected || switchedBattlers.include?(b.index)
      next if !b.abilityActive?
      BattleHandlers.triggerTargetAbilityAfterMoveUse(b.ability,b,user,move,switchedBattlers,@battle)
      if !switchedBattlers.include?(b.index) && move.damagingMove?
        if b.pbAbilitiesOnDamageTaken(b.damageState.initialHP)   # Emergency Exit, Wimp Out
          switchWimpOut.push(b.index)
        end
      end
    end
    @battle.moldBreaker = false if switchWimpOut.include?(user.index)
    @battle.pbPriority(true).each do |b|
      next if b.index==user.index
      b.pbEffectsOnSwitchIn(true) if switchWimpOut.include?(b.index)
    end
    switchWimpOut.each { |idxB| switchedBattlers.push(idxB) }
    # User's ability (Emergency Exit, Wimp Out)
    if !switchedBattlers.include?(user.index) && move.damagingMove?
      hpNow = user.hp if user.hp<hpNow   # In case HP was lost because of Life Orb
      if user.pbAbilitiesOnDamageTaken(user.initialHP,hpNow)
        @battle.moldBreaker = false
        user.pbEffectsOnSwitchIn(true)
        switchedBattlers.push(user.index)
      end
    end
  end
end
