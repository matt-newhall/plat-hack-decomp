#include "macros/btlcmd.inc"


_000:
    CompareVarToValue OPCODE_EQU, BTLVAR_MULTI_HIT_LOOP, TRUE, _004
    CalcNaturalGiftParams _006
    CalcCrit 
    CalcDamage 
    RemoveItem BTLSCR_ATTACKER
    End 

_004:
    CalcCrit
    CalcDamage
    End

_006:
    UpdateVar OPCODE_FLAG_ON, BTLVAR_MOVE_STATUS_FLAGS, MOVE_STATUS_FAILED
    End 
