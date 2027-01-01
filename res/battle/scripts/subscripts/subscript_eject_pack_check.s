#include "macros/btlcmd.inc"

    .data

_000:
    SetupEjectPack
    CompareVarToValue OPCODE_EQU, BTLVAR_SCRIPT_TEMP, 0, _done
    GoToSubscript BATTLE_SUBSCRIPT_EJECT_PACK_SWITCH

_done:
    End
