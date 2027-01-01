#include "macros/btlcmd.inc"


_000:
    TryPendingHealingWish _hazards
    CompareVarToValue OPCODE_EQU, BTLVAR_SCRIPT_TEMP, TRUE, _lunar_dance
    // The healing wish came true!
    PrintMessage BattleStrings_Text_TheHealingWishCameTrue, TAG_NONE
    Wait 
    WaitButtonABTime 30
    GoTo _restore

_lunar_dance:
    // It became cloaked in mystical moonlight!
    PrintMessage BattleStrings_Text_ItBecameCloakedInAMysticalMoonlight, TAG_NONE
    Wait 
    WaitButtonABTime 30
    UpdateMonDataFromVar OPCODE_GET, BTLSCR_MSG_TEMP, BATTLEMON_MAX_PP_1, BTLVAR_CALC_TEMP
    UpdateMonDataFromVar OPCODE_SET, BTLSCR_MSG_TEMP, BATTLEMON_CUR_PP_1, BTLVAR_CALC_TEMP
    UpdateMonDataFromVar OPCODE_GET, BTLSCR_MSG_TEMP, BATTLEMON_MAX_PP_2, BTLVAR_CALC_TEMP
    UpdateMonDataFromVar OPCODE_SET, BTLSCR_MSG_TEMP, BATTLEMON_CUR_PP_2, BTLVAR_CALC_TEMP
    UpdateMonDataFromVar OPCODE_GET, BTLSCR_MSG_TEMP, BATTLEMON_MAX_PP_3, BTLVAR_CALC_TEMP
    UpdateMonDataFromVar OPCODE_SET, BTLSCR_MSG_TEMP, BATTLEMON_CUR_PP_3, BTLVAR_CALC_TEMP
    UpdateMonDataFromVar OPCODE_GET, BTLSCR_MSG_TEMP, BATTLEMON_MAX_PP_4, BTLVAR_CALC_TEMP
    UpdateMonDataFromVar OPCODE_SET, BTLSCR_MSG_TEMP, BATTLEMON_CUR_PP_4, BTLVAR_CALC_TEMP

_restore:
    UpdateMonData OPCODE_SET, BTLSCR_MSG_TEMP, BATTLEMON_STATUS, MON_CONDITION_NONE
    SetHealthbarStatus BTLSCR_MSG_TEMP, BATTLE_ANIMATION_NONE
    UpdateMonDataFromVar OPCODE_GET, BTLSCR_MSG_TEMP, BATTLEMON_MAX_HP, BTLVAR_HP_CALC_TEMP
    CompareMonDataToVar OPCODE_EQU, BTLSCR_MSG_TEMP, BATTLEMON_CUR_HP, BTLVAR_HP_CALC_TEMP, _000
    UpdateVar OPCODE_FLAG_ON, BTLVAR_BATTLE_CTX_STATUS, SYSCTL_SKIP_SPRITE_BLINK
    PlayBattleAnimation BTLSCR_MSG_TEMP, BATTLE_ANIMATION_RESTORE_HP
    Wait 
    Call BATTLE_SUBSCRIPT_UPDATE_HP
    // {0} regained health!
    PrintMessage BattleStrings_Text_PokemonRegainedHealth_Ally, TAG_NICKNAME, BTLSCR_MSG_TEMP
    Wait 
    WaitButtonABTime 30
    GoTo _000

_hazards:
    GetNextHazard BTLSCR_SWITCHED_MON, _end
    CompareVarToValue OPCODE_EQU, BTLVAR_SCRIPT_TEMP, SIDE_CONDITION_STEALTH_ROCK, _stealth_rock
    CheckGrounded BTLSCR_SWITCHED_MON, _airborne
    GoTo _grounded

_airborne:
    CompareVarToValue OPCODE_NEQ, BTLVAR_MSG_TEMP, MOVE_ROAR, _hazards
    CheckAbility CHECK_NOT_HAVE, BTLSCR_ATTACKER, ABILITY_MOLD_BREAKER, _hazards
    CheckAbility CHECK_NOT_HAVE, BTLSCR_SWITCHED_MON, ABILITY_LEVITATE, _hazards
    CompareMonDataToValue OPCODE_EQU, BTLSCR_SWITCHED_MON, BATTLEMON_TYPE_1, TYPE_FLYING, _hazards
    CompareMonDataToValue OPCODE_EQU, BTLSCR_SWITCHED_MON, BATTLEMON_TYPE_2, TYPE_FLYING, _hazards
    CheckItemHoldEffect CHECK_HAVE, BTLSCR_SWITCHED_MON, HOLD_EFFECT_LEVITATE_POP_ON_HIT, _hazards

_grounded:
    CompareVarToValue OPCODE_EQU, BTLVAR_SCRIPT_TEMP, SIDE_CONDITION_TOXIC_SPIKES, _toxic_spikes
    CompareVarToValue OPCODE_EQU, BTLVAR_SCRIPT_TEMP, SIDE_CONDITION_SPIKES, _spikes
    CheckItemHoldEffect CHECK_HAVE, BTLSCR_SWITCHED_MON, HOLD_EFFECT_IGNORE_ENTRY_HAZARDS, _hazards
    CheckStickyWeb BTLSCR_SWITCHED_MON, _hazards
    UpdateVarFromVar OPCODE_SET, BTLVAR_SIDE_EFFECT_MON, BTLVAR_SWITCHED_MON
    UpdateVar OPCODE_SET, BTLVAR_SIDE_EFFECT_PARAM, MOVE_SUBSCRIPT_PTR_SPEED_DOWN_1_STAGE
    Call BATTLE_SUBSCRIPT_UPDATE_STAT_STAGE
    UpdateVarFromVar OPCODE_SET, BTLVAR_ATTACKER, BTLVAR_LAST_BATTLER_ID
    GoTo _hazards

_toxic_spikes:
    CheckToxicSpikes BTLSCR_SWITCHED_MON, _hazards
    CheckItemHoldEffect CHECK_HAVE, BTLSCR_SWITCHED_MON, HOLD_EFFECT_IGNORE_ENTRY_HAZARDS, _042
    CompareVarToValue OPCODE_EQU, BTLVAR_CALC_TEMP, 0x00000002, _063
    CompareVarToValue OPCODE_EQU, BTLVAR_CALC_TEMP, 0x00000001, _059
    GoTo _047

_042:
    CompareVarToValue OPCODE_NEQ, BTLVAR_CALC_TEMP, 0x00000000, _hazards

_047:
    // The poison spikes disappeared from around your team’s feet!
    PrintMessage BattleStrings_Text_ThePoisonSpikesDisappearedFromAroundYourTeamsFeet, TAG_NONE_SIDE_CONSCIOUS, BTLSCR_SWITCHED_MON
    Wait
    WaitButtonABTime 30
    GoTo _hazards

_059:
    Call BATTLE_SUBSCRIPT_POISON
    GoTo _hazards

_063:
    Call BATTLE_SUBSCRIPT_BADLY_POISON
    GoTo _hazards

_spikes:
    CheckAbility CHECK_HAVE, BTLSCR_SWITCHED_MON, ABILITY_MAGIC_GUARD, _hazards
    CheckItemHoldEffect CHECK_HAVE, BTLSCR_SWITCHED_MON, HOLD_EFFECT_IGNORE_ENTRY_HAZARDS, _hazards
    CheckSpikes BTLSCR_SWITCHED_MON, _hazards
    UpdateVarFromVar OPCODE_SET, BTLVAR_MSG_BATTLER_TEMP, BTLVAR_SWITCHED_MON
    UpdateVar OPCODE_FLAG_ON, BTLVAR_BATTLE_CTX_STATUS, SYSCTL_SKIP_SPRITE_BLINK
    Call BATTLE_SUBSCRIPT_UPDATE_HP
    // {0} is hurt by the spikes!
    PrintMessage BattleStrings_Text_PokemonIsHurtByTheSpikes_Ally, TAG_NICKNAME, BTLSCR_SWITCHED_MON
    Wait 
    WaitButtonABTime 30
    GoTo _hazards

_stealth_rock:
    CheckAbility CHECK_HAVE, BTLSCR_SWITCHED_MON, ABILITY_MAGIC_GUARD, _hazards
    CheckItemHoldEffect CHECK_HAVE, BTLSCR_SWITCHED_MON, HOLD_EFFECT_IGNORE_ENTRY_HAZARDS, _hazards
    CheckStealthRock BTLSCR_SWITCHED_MON, _hazards
    UpdateVarFromVar OPCODE_SET, BTLVAR_MSG_BATTLER_TEMP, BTLVAR_SWITCHED_MON
    UpdateVar OPCODE_FLAG_ON, BTLVAR_BATTLE_CTX_STATUS, SYSCTL_SKIP_SPRITE_BLINK
    Call BATTLE_SUBSCRIPT_UPDATE_HP
    // Pointed stones dug into {0}!
    PrintMessage BattleStrings_Text_PointedStonesDugIntoPokemon_Ally, TAG_NICKNAME, BTLSCR_SWITCHED_MON
    Wait 
    WaitButtonABTime 30
    GoTo _hazards

_end:
    End 
