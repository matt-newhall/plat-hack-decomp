#include "macros/btlcmd.inc"


_000:
    CompareVarToValue OPCODE_NEQ, BTLVAR_CURRENT_MOVE, MOVE_DRAGON_TAIL, _check_blockers
    CompareMonDataToValue OPCODE_EQU, BTLSCR_DEFENDER, BATTLEMON_CUR_HP, 0, _100
    CheckSubstitute BTLSCR_DEFENDER, _100

_check_blockers:
    CompareVarToValue OPCODE_FLAG_SET, BTLVAR_MOVE_STATUS_FLAGS, MOVE_STATUS_SEMI_INVULNERABLE, _074
    CheckIgnorableAbility CHECK_HAVE, BTLSCR_DEFENDER, ABILITY_SUCTION_CUPS, _079
    CompareMonDataToValue OPCODE_FLAG_SET, BTLSCR_DEFENDER, BATTLEMON_MOVE_EFFECTS_MASK, MOVE_EFFECT_INGRAIN, _086
    CompareVarToValue OPCODE_EQU, BTLVAR_BATTLE_TYPE, BATTLE_TYPE_DOUBLES|BATTLE_TYPE_2vs2|BATTLE_TYPE_AI, _074
    TryWhirlwind _074
    Call BATTLE_SUBSCRIPT_ATTACK_MESSAGE_AND_ANIMATION
    CompareVarToValue OPCODE_FLAG_NOT, BTLVAR_BATTLE_TYPE, BATTLE_TYPE_TRAINER, _032
    CompareVarToValue OPCODE_FLAG_NOT, BTLVAR_BATTLE_CTX_STATUS_2, SYSCTL_NEUTRALIZING_GAS_ACTIVE, _neutralizing_gas_done
    CompareMonDataToValue OPCODE_NEQ, BTLSCR_DEFENDER, BATTLEMON_ABILITY, ABILITY_NEUTRALIZING_GAS, _neutralizing_gas_done
    UpdateVar OPCODE_FLAG_OFF, BTLVAR_BATTLE_CTX_STATUS_2, SYSCTL_NEUTRALIZING_GAS_ACTIVE
    // Neutralizing Gas wore off!
    PrintMessage BattleStrings_Text_AnnounceNeutralizingGasDisabled, TAG_NONE
    Wait
    WaitButtonABTime 30

_neutralizing_gas_wearoff_loop:
    TriggerNeutralizingGasWearOffStep _neutralizing_gas_done
    CallFromVar BTLVAR_SCRIPT_TEMP
    GoTo _neutralizing_gas_wearoff_loop

_neutralizing_gas_done:
    TryRestoreStatusOnSwitch BTLSCR_DEFENDER, _007
    UpdateMonData OPCODE_SET, BTLSCR_DEFENDER, BATTLEMON_STATUS, MON_CONDITION_NONE
    GoTo _032

_007:
    TryRegeneratorOnSwitch BTLSCR_DEFENDER, _032
    UpdateMonDataFromVar OPCODE_GET, BTLSCR_DEFENDER, BATTLEMON_MAX_HP, BTLVAR_HP_CALC_TEMP
    DivideVarByValue BTLVAR_HP_CALC_TEMP, 3
    UpdateHealthBarValue BTLSCR_DEFENDER

_032:
    CompareVarToValue OPCODE_NEQ, BTLVAR_CURRENT_MOVE, MOVE_DRAGON_TAIL, _035
    UpdateVar OPCODE_FLAG_OFF, BTLVAR_BATTLE_CTX_STATUS, SYSCTL_PLAYED_MOVE_ANIMATION
    UpdateVar OPCODE_SET, BTLVAR_MOVE_EFFECT_CHANCE, 1
    PlayMoveAnimation BTLSCR_ATTACKER
    Wait 

_035:
    DeletePokemon BTLSCR_DEFENDER
    Wait 
    CompareVarToValue OPCODE_FLAG_NOT, BTLVAR_BATTLE_TYPE, BATTLE_TYPE_TRAINER, _067
    HealthbarSlideOut BTLSCR_DEFENDER
    Wait 
    SwitchAndUpdateMon BTLSCR_FORCED_OUT
    Wait 
    PokemonSendOut BTLSCR_DEFENDER
    WaitTime 72
    HealthbarSlideIn BTLSCR_DEFENDER
    Wait 
    // {0} was dragged out!
    PrintMessage BattleStrings_Text_PokemonWasDraggedOut_Ally, TAG_NICKNAME, BTLSCR_DEFENDER
    Wait 
    WaitButtonABTime 30
    UpdateVarFromVar OPCODE_SET, BTLVAR_SWITCHED_MON, BTLVAR_DEFENDER
    UpdateVar OPCODE_SET, BTLVAR_MSG_TEMP, MOVE_ROAR
    Call BATTLE_SUBSCRIPT_HAZARDS_CHECK
    UpdateVar OPCODE_SET, BTLVAR_MSG_TEMP, MOVE_NONE
    End 

_067:
    FadeOutBattle 
    SwitchToxic
    ResetSleepTurns
    Wait
    UpdateVar OPCODE_FLAG_ON, BTLVAR_RESULT_MASK, BATTLE_RESULT_PLAYER_FLED
    End 

_074:
    CompareVarToValue OPCODE_EQU, BTLVAR_CURRENT_MOVE, MOVE_DRAGON_TAIL, _100
    UpdateVar OPCODE_FLAG_ON, BTLVAR_MOVE_STATUS_FLAGS, MOVE_STATUS_FAILED
    End 

_079:
    PrintAttackMessage 
    Wait 
    WaitButtonABTime 30
    ShowAbilityPopupAuto BTLSCR_DEFENDER
    // {0} anchors itself with {1}!
    BufferMessage BattleStrings_Text_PokemonAnchorsItselfWithAbility_Ally, TAG_NICKNAME, BTLSCR_DEFENDER
    GoTo _090

_086:
    PrintAttackMessage 
    Wait 
    WaitButtonABTime 30
    // {0} anchored itself with its roots!
    BufferMessage BattleStrings_Text_PokemonAnchoredItselfWithItsRoots_Ally, TAG_NICKNAME, BTLSCR_DEFENDER

_090:
    PrintBufferedMessage 
    Wait 
    WaitButtonABTime 30
    CompareVarToValue OPCODE_EQU, BTLVAR_CURRENT_MOVE, MOVE_DRAGON_TAIL, _100
    UpdateVar OPCODE_FLAG_ON, BTLVAR_MOVE_STATUS_FLAGS, MOVE_STATUS_NO_MORE_WORK
    End 

_100:
    End 