#include "macros/btlcmd.inc"


_000:
    PlayBattleAnimation BTLSCR_SIDE_EFFECT_MON, BATTLE_ANIMATION_HELD_ITEM
    Wait
    WaitButtonABTime 15

_normal_switch:
    // {0}'s {1} activated!
    PrintMessage BattleStrings_Text_PokemonsEjectButtonActivated_Ally, TAG_NICKNAME_ITEM, BTLSCR_SIDE_EFFECT_MON, BTLSCR_MSG_TEMP
    Wait
    WaitButtonABTime 30
    RemoveItem BTLSCR_SIDE_EFFECT_MON
    UpdateVarFromVar OPCODE_SET, BTLVAR_SWITCHED_MON, BTLVAR_SIDE_EFFECT_MON
    CompareVarToValue OPCODE_FLAG_NOT, BTLVAR_BATTLE_CTX_STATUS_2, SYSCTL_NEUTRALIZING_GAS_ACTIVE, _neutralizing_gas_done
    CompareMonDataToValue OPCODE_NEQ, BTLSCR_SWITCHED_MON, BATTLEMON_ABILITY, ABILITY_NEUTRALIZING_GAS, _neutralizing_gas_done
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
    TryRestoreStatusOnSwitch BTLSCR_SWITCHED_MON, _natural_cure_done
    UpdateMonData OPCODE_SET, BTLSCR_SWITCHED_MON, BATTLEMON_STATUS, MON_CONDITION_NONE

_natural_cure_done:
    TryRegeneratorOnSwitch BTLSCR_SWITCHED_MON, _regenerator_done
    UpdateMonDataFromVar OPCODE_GET, BTLSCR_SWITCHED_MON, BATTLEMON_MAX_HP, BTLVAR_HP_CALC_TEMP
    DivideVarByValue BTLVAR_HP_CALC_TEMP, 3
    UpdateHealthBarValue BTLSCR_SWITCHED_MON

_regenerator_done:
    CompareVarToValue OPCODE_FLAG_NOT, BTLVAR_BATTLE_TYPE, BATTLE_TYPE_TRAINER, _player_switch
    CompareVarToValue OPCODE_FLAG_SET, BTLVAR_SWITCHED_MON, 1, _ai_switch
    GoTo _player_switch

_player_switch:
    DeletePokemon BTLSCR_SWITCHED_MON
    Wait
    HealthbarSlideOut BTLSCR_SWITCHED_MON
    Wait
    UpdateVar OPCODE_FLAG_ON, BTLVAR_BATTLE_CTX_STATUS_2, SYSCTL_UTURN_ACTIVE
    GoToSubscript BATTLE_SUBSCRIPT_SHOW_PARTY_LIST

_ai_switch:
    DeletePokemon BTLSCR_SWITCHED_MON
    Wait
    HealthbarSlideOut BTLSCR_SWITCHED_MON
    Wait
    UpdateVar OPCODE_FLAG_ON, BTLVAR_BATTLE_CTX_STATUS_2, SYSCTL_UTURN_ACTIVE
    SwitchAndUpdateMon BTLSCR_SWITCHED_MON
    Wait
    PokemonSendOut BTLSCR_SWITCHED_MON
    WaitTime 72
    HealthbarSlideIn BTLSCR_SWITCHED_MON
    Wait
    Call BATTLE_SUBSCRIPT_HAZARDS_CHECK
    End
