#include "macros/btlcmd.inc"


_000:
    PrintBufferedMessage
    Wait
    WaitButtonABTime 30
    PrepareFutureSight
    CheckMoveHit BTLSCR_MSG_ATTACKER, BTLSCR_MSG_TEMP, BTLSCR_MSG_TEMP, _missed
    CalcCrit
    CalcDamage
    ApplyTypeEffectiveness
    CheckSubstitute BTLSCR_MSG_TEMP, _substitute
    Call BATTLE_SUBSCRIPT_TYPE_RESIST_BERRY
    FinishFutureSight
    CompareVarToValue OPCODE_FLAG_SET, BTLVAR_MOVE_STATUS_FLAGS, MOVE_STATUS_INEFFECTIVE|MOVE_STATUS_WONDER_GUARD, _no_effect
    UpdateVar OPCODE_SET, BTLVAR_MOVE_EFFECT_CHANCE, 1
    PlayMoveAnimationOnMons BTLSCR_MSG_TEMP, BTLSCR_MSG_ATTACKER, BTLSCR_MSG_TEMP
    Wait
    UpdateVar OPCODE_FLAG_OFF, BTLVAR_BATTLE_CTX_STATUS, SYSCTL_PLAYED_MOVE_ANIMATION
    GoTo _hit

_substitute:
    FinishFutureSight
    CompareVarToValue OPCODE_FLAG_SET, BTLVAR_MOVE_STATUS_FLAGS, MOVE_STATUS_INEFFECTIVE|MOVE_STATUS_WONDER_GUARD, _no_effect
    UpdateVar OPCODE_SET, BTLVAR_MOVE_EFFECT_CHANCE, 1
    PlayMoveAnimationOnMons BTLSCR_MSG_TEMP, BTLSCR_MSG_ATTACKER, BTLSCR_MSG_TEMP
    Wait
    UpdateVar OPCODE_FLAG_OFF, BTLVAR_BATTLE_CTX_STATUS, SYSCTL_PLAYED_MOVE_ANIMATION
    UpdateVar OPCODE_MUL, BTLVAR_HP_CALC_TEMP, -1
    CompareMonDataToVar OPCODE_LTE, BTLSCR_MSG_TEMP, BATTLEMON_SUBSTITUTE_HP, BTLVAR_HP_CALC_TEMP, _substitute_broken
    UpdateMonDataFromVar OPCODE_SUB, BTLSCR_MSG_TEMP, BATTLEMON_SUBSTITUTE_HP, BTLVAR_HP_CALC_TEMP
    GoTo _substitute_hit

_substitute_broken:
    UpdateMonData OPCODE_SET, BTLSCR_MSG_TEMP, BATTLEMON_SUBSTITUTE_HP, 0
    UpdateMonData OPCODE_FLAG_OFF, BTLSCR_MSG_TEMP, BATTLEMON_VOLATILE_STATUS, VOLATILE_CONDITION_SUBSTITUTE

_substitute_hit:
    Call BATTLE_SUBSCRIPT_HIT_SUBSTITUTE
    CompareVarToValue OPCODE_EQU, BTLVAR_CRITICAL_MUL, 1, _substitute_followup
    // A critical hit!
    PrintMessage BattleStrings_Text_ACriticalHit, TAG_NONE
    Wait
    WaitButtonABTime 30

_substitute_followup:
    Call BATTLE_SUBSCRIPT_MOVE_FOLLOWUP_MESSAGE
    UpdateVar OPCODE_FLAG_ON, BTLVAR_DEFENDER_SELF_TURN_STATUS_FLAGS, SELF_TURN_FLAG_SUBSTITUTE_HIT
    GoTo _held_item

_hit:
    CheckHoldOnWith1HP BTLSCR_MSG_TEMP
    Call BATTLE_SUBSCRIPT_UPDATE_HP
    CompareMonDataToValue OPCODE_FLAG_NOT, BTLSCR_MSG_TEMP, BATTLEMON_VOLATILE_STATUS, VOLATILE_CONDITION_RAGE, _messages
    CompareMonDataToValue OPCODE_EQU, BTLSCR_MSG_TEMP, BATTLEMON_CUR_HP, 0, _messages
    CompareMonDataToValue OPCODE_EQU, BTLSCR_MSG_TEMP, BATTLEMON_ATTACK_STAGE, 12, _messages
    UpdateMonData OPCODE_ADD, BTLSCR_MSG_TEMP, BATTLEMON_ATTACK_STAGE, 1
    // {0}’s rage is building!
    PrintMessage BattleStrings_Text_PokemonsRageIsBuilding_Ally, TAG_NICKNAME, BTLSCR_MSG_TEMP
    Wait
    WaitButtonABTime 30

_messages:
    Call BATTLE_SUBSCRIPT_CRITICAL_HIT
    Call BATTLE_SUBSCRIPT_MOVE_FOLLOWUP_MESSAGE
    CompareMonDataToValue OPCODE_NEQ, BTLSCR_DEFENDER, BATTLEMON_CUR_HP, 0, _ability
    Call BATTLE_SUBSCRIPT_FAINT_MON

_ability:
    TryFutureSightAbility _held_item
    CallFromVar BTLVAR_SCRIPT_TEMP

_held_item:
    CompareMonDataToValue OPCODE_EQU, BTLSCR_DEFENDER, BATTLEMON_CUR_HP, 0, _life_orb
    CheckItemHoldEffect CHECK_HAVE, BTLSCR_DEFENDER, HOLD_EFFECT_RECOIL_PHYSICAL, _life_orb
    CheckItemHoldEffect CHECK_HAVE, BTLSCR_DEFENDER, HOLD_EFFECT_RECOIL_SPECIAL, _life_orb
    UpdateVar OPCODE_SET, BTLVAR_SIDE_EFFECT_TYPE, SIDE_EFFECT_TYPE_NONE
    UpdateVarFromVar OPCODE_SET, BTLVAR_DEFENDER_PHYSICAL_DAMAGE_TAKEN, BTLVAR_DAMAGE
    TriggerHeldItemOnHit _held_item_done
    CallFromVar BTLVAR_SCRIPT_TEMP

_held_item_done:
    UpdateVar OPCODE_SET, BTLVAR_DEFENDER_PHYSICAL_DAMAGE_TAKEN, 0

_life_orb:
    UpdateVar OPCODE_FLAG_OFF, BTLVAR_DEFENDER_SELF_TURN_STATUS_FLAGS, SELF_TURN_FLAG_SUBSTITUTE_HIT
    TryFutureSightLifeOrb _end
    Call BATTLE_SUBSCRIPT_LOSE_HP_FROM_ITEM
    CompareMonDataToValue OPCODE_NEQ, BTLSCR_ATTACKER, BATTLEMON_CUR_HP, 0, _end
    Call BATTLE_SUBSCRIPT_FAINT_MON

_end:
    End

_no_effect:
    CompareVarToValue OPCODE_FLAG_NOT, BTLVAR_MOVE_STATUS_FLAGS, MOVE_STATUS_WONDER_GUARD, _doesnt_affect
    ShowAbilityPopupAuto BTLSCR_MSG_TEMP

_doesnt_affect:
    // It doesn’t affect {0}…
    PrintMessage BattleStrings_Text_ItDoesntAffectPokemon_Ally, TAG_NICKNAME, BTLSCR_MSG_TEMP
    Wait
    WaitButtonABTime 30
    End

_missed:
    FinishFutureSight
    WaitButtonABTime 30
    // But it failed!
    PrintMessage BattleStrings_Text_ButItFailed, TAG_NONE
    Wait
    WaitButtonABTime 30
    End
