#include "macros/btlcmd.inc"


_000:
    PlayBattleAnimation BTLSCR_DEFENDER, BATTLE_ANIMATION_HELD_ITEM
    Wait
    WaitButtonABTime 15

_normal_switch:
    // {0}'s {1} activated!
    PrintMessage BattleStrings_Text_PokemonsEjectButtonActivated_Ally, TAG_NICKNAME_ITEM, BTLSCR_DEFENDER, BTLSCR_DEFENDER
    Wait
    WaitButtonABTime 30
    RemoveItem BTLSCR_DEFENDER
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
    TryRestoreStatusOnSwitch BTLSCR_DEFENDER, _natural_cure_done
    UpdateMonData OPCODE_SET, BTLSCR_DEFENDER, BATTLEMON_STATUS, MON_CONDITION_NONE

_natural_cure_done:
    TryRegeneratorOnSwitch BTLSCR_DEFENDER, _regenerator_done
    UpdateMonDataFromVar OPCODE_GET, BTLSCR_DEFENDER, BATTLEMON_MAX_HP, BTLVAR_HP_CALC_TEMP
    DivideVarByValue BTLVAR_HP_CALC_TEMP, 3
    UpdateHealthBarValue BTLSCR_DEFENDER

_regenerator_done:
    CompareVarToValue OPCODE_FLAG_NOT, BTLVAR_BATTLE_TYPE, BATTLE_TYPE_TRAINER, _player_switch
    // Trainer battle: player side shows party screen; AI side uses pre-selected slot
    CompareVarToValue OPCODE_FLAG_SET, BTLVAR_DEFENDER, 1, _ai_switch
    GoTo _player_switch

_player_switch:
    UpdateVarFromVar OPCODE_SET, BTLVAR_SWITCHED_MON, BTLVAR_DEFENDER
    DeletePokemon BTLSCR_SWITCHED_MON
    Wait
    HealthbarSlideOut BTLSCR_SWITCHED_MON
    Wait
    UpdateVar OPCODE_FLAG_ON, BTLVAR_BATTLE_CTX_STATUS_2, SYSCTL_UTURN_ACTIVE
    GoToSubscript BATTLE_SUBSCRIPT_SHOW_PARTY_LIST

_ai_switch:
    UpdateVarFromVar OPCODE_SET, BTLVAR_SWITCHED_MON, BTLVAR_DEFENDER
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

