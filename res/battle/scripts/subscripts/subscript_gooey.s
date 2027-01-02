#include "macros/btlcmd.inc"


_000:
    GoToIfStatStageChangeUnblocked _apply
    End

_apply:
    ShowAbilityPopupAuto BTLSCR_MSG_BATTLER_TEMP
    UpdateVarFromVar OPCODE_SET, BTLVAR_LAST_BATTLER_ID, BTLVAR_ATTACKER
    UpdateVarFromVar OPCODE_SET, BTLVAR_ATTACKER, BTLVAR_DEFENDER
    Call BATTLE_SUBSCRIPT_UPDATE_STAT_STAGE
    UpdateVarFromVar OPCODE_SET, BTLVAR_ATTACKER, BTLVAR_LAST_BATTLER_ID
    End
