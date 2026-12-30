class PokeBattle_Battle
    def applyEffect(user, target, effect, duration = true, args = {})
        return false if target.effects.nil?
        if !args[:override]
            if target.effects[PBEffects.const_get(effect)].is_a?(Integer)
                return false if target.effects[PBEffects.const_get(effect)] > 0
            else
                return false if target.effects[PBEffects.const_get(effect)]
            end
        end
        case effect

        #battler effects
        when :AquaRing
            pbDisplay(_INTL("{1} surrounded itself with a veil of water!",user.pbThis)) if !args[:nomessage]
        when :Curse
            pbDisplay(_INTL("{1} laid a curse on {2}!", user.pbThis, target.pbThis(true))) if !args[:nomessage]
        when :GastroAcid
            return false if target.unstoppableAbility?
            target.effects[PBEffects::GastroAcid] = true
            target.effects[PBEffects::Truant] = false
            pbDisplay(_INTL("{1}'s Ability was suppressed!", target.pbThis))
            target.pbOnAbilityChanged(target.ability)
            return true
        when :Yawn
            pbDisplay(_INTL("{1} made {2} drowsy!", user.pbThis, target.pbThis(true)))

        #side effects
        when :AuroraVeil
            pbDisplay(_INTL("{1}'s Defense and Special Defense is raised by the effect of Aurora Veil!", user.pbTeam))
            if user.hasActiveItem?(:LIGHTCLAY) && duration.is_a?(Integer)
                duration += 3
                duration += 3 if user.hasActiveAbility?(:HOLD)
            end
        when :LightScreen
            pbDisplay(_INTL("{1}'s Special Defense is raised by the Light Screen!", user.pbTeam))
            if !args[:recursion] && user.hasActiveItem?(:LIGHTTABLE)
                args[:recursion] = true
                applyEffect(user, target, :Reflect, duration, args)
            end
            if user.hasActiveItem?(:LIGHTCLAY) && duration.is_a?(Integer)
                duration += 3
                duration += 3 if user.hasActiveAbility?(:HOLD)
            end
        when :LuckyChant
            pbDisplay(_INTL("The Lucky Chant shielded {1} from critical hits!",user.pbTeam(true)))
        when :Mist
            pbDisplay(_INTL("{1} became shrouded in mist!", user.pbTeam))
        when :Reflect
            pbDisplay(_INTL("{1}'s Defense is raised by the Reflect!", user.pbTeam))
            if !args[:recursion] && user.hasActiveItem?(:LIGHTTABLE)
                args[:recursion] = true
                applyEffect(user, target, :LightScreen, duration, args)
            end
            if user.hasActiveItem?(:LIGHTCLAY) && duration.is_a?(Integer)
                duration += 3
                duration += 3 if user.hasActiveAbility?(:HOLD)
            end
        when :ShadowVeil
            pbDisplay(_INTL("{1}'s Special Attack is raised by the Shadow Veil!", user.pbTeam))
            if user.hasActiveItem?(:LIGHTCLAY) && duration.is_a?(Integer)
                duration += 3
                duration += 3 if user.hasActiveAbility?(:HOLD)
            end

        #field effects
        when :Gravity
            pbDisplay(_INTL("Gravity intensified!"))
            eachBattler do |b|
                showMessage = false
                if b.inTwoTurnAttack?("0C9", "0CC", "0CE") # Fly/Bounce/Sky Drop
                    b.effects[PBEffects::TwoTurnAttack] = nil
                    pbClearChoice(b.index) if !b.movedThisRound?
                    showMessage = true
                end
                if b.effects[PBEffects::MagnetRise] > 0 || b.effects[PBEffects::Telekinesis] > 0 || b.effects[PBEffects::SkyDrop] >= 0
                    b.effects[PBEffects::MagnetRise] = 0
                    b.effects[PBEffects::Telekinesis] = 0
                    b.effects[PBEffects::SkyDrop] = -1
                    showMessage = true
                end
                pbDisplay(_INTL("{1} couldn't stay airborne because of gravity!", b.pbThis)) if showMessage
            end
        end
        duration += 1 if duration.is_a?(Integer) && user.hasActiveEmera?(:HEAVYCLAY) && [:AuroraVeil, :LightScreen, :LuckyChant, :Mist, :Rainbow, :Reflect, :Safeguard, :SeaOfFire, :Swamp, :Tailwind, :GmaxWildFire, :GmaxCannonade, :FairyLock, :Gravity, :MagicRoom, :TrickRoom, :WonderRoom, :InverseRoom]
        target.effects[PBEffects.const_get(effect)] = duration
        return true
    end

    def hasScreens(targetside)
        return true if targetside.effects[PBEffects::LightScreen] > 0
        return true if targetside.effects[PBEffects::Reflect] > 0
        return true if targetside.effects[PBEffects::AuroraVeil] > 0
        return true if targetside.effects[PBEffects::ShadowVeil] > 0
        return false
    end

    def breakScreens(targetside, targetstring)
        if targetside.effects[PBEffects::AuroraVeil] > 0
            targetside.effects[PBEffects::AuroraVeil] = 0
            pbDisplay(_INTL("{1}'s Aurora Veil wore off!", targetstring))
        end
        if targetside.effects[PBEffects::LightScreen] > 0
            targetside.effects[PBEffects::LightScreen] = 0
            pbDisplay(_INTL("{1}'s Light Screen wore off!", targetstring))
        end
        if targetside.effects[PBEffects::Reflect] > 0
            targetside.effects[PBEffects::Reflect] = 0
            pbDisplay(_INTL("{1}'s Reflect wore off!", targetstring))
        end
        if targetside.effects[PBEffects::ShadowVeil] > 0
            targetside.effects[PBEffects::ShadowVeil] = 0
            pbDisplay(_INTL("{1}'s Shadow Veil wore off!", targetstring))
        end
    end

    def hasHazarads(targetside)
        return true if targetside.effects[PBEffects::StealthRock]
        return true if targetside.effects[PBEffects::Spikes] > 0
        return true if targetside.effects[PBEffects::ToxicSpikes] > 0
        return true if targetside.effects[PBEffects::FlameSpikes] > 0
        return true if targetside.effects[PBEffects::FrostSpikes] > 0
        return true if targetside.effects[PBEffects::ChargeStones]
        return true if targetside.effects[PBEffects::StickyWeb]
        return true if targetside.effects[PBEffects::ShadowRock]
        return true if targetside.effects[PBEffects::SteelSpikes]
        return false
    end

    def clearHazards(targetside, userstring, customstring = "blew away")
        if targetside.effects[PBEffects::StealthRock]
            targetside.effects[PBEffects::StealthRock] = false
            pbDisplay("#{userstring} #{customstring} stealth rocks!")
        end
        if targetside.effects[PBEffects::Spikes] > 0
            targetside.effects[PBEffects::Spikes] = 0
            pbDisplay("#{userstring} #{customstring} spikes!")
        end
        if targetside.effects[PBEffects::ToxicSpikes] > 0
            targetside.effects[PBEffects::ToxicSpikes] = 0
            pbDisplay("#{userstring} #{customstring} poison spikes!")
        end
        if targetside.effects[PBEffects::FlameSpikes] > 0
            targetside.effects[PBEffects::FlameSpikes] = 0
            pbDisplay("#{userstring} #{customstring} flame spikes!")
        end
        if targetside.effects[PBEffects::FrostSpikes] > 0
            targetside.effects[PBEffects::FrostSpikes] = 0
            pbDisplay("#{userstring} #{customstring} frost spikes!")
        end
        if targetside.effects[PBEffects::ChargeStones]
            targetside.effects[PBEffects::ChargeStones] = false
            pbDisplay("#{userstring} #{customstring} charge stones!")
        end
        if targetside.effects[PBEffects::ShadowRock]
            targetside.effects[PBEffects::ShadowRock] = false
            pbDisplay("#{userstring} #{customstring} shadowy stones!")
        end
        if targetside.effects[PBEffects::StickyWeb]
            targetside.effects[PBEffects::StickyWeb] = false
            pbDisplay("#{userstring} #{customstring} sticky webs!")
        end
        if targetside.effects[PBEffects::SteelSpikes]
            targetside.effects[PBEffects::SteelSpikes] = false
            pbDisplay("#{userstring} #{customstring} steel spikes!")
        end
    end

    def hasSubstitute(user)
        return true if user.effects[PBEffects::Substitute]>0
        return true if user.effects[PBEffects::RedstoneCube] > 0
        return true if user.effects[PBEffects::VoidShadow] > 0
        return false
    end
end