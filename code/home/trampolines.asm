
; SwapBank sets A, zBank29, zBank51 and MMC4BANK to the target bank.
; X/Y pass through to the callee. No register arguments are known.
; The final JMP forces bank $06 and leaves X/Y as returned by the callee.

; Purpose: $05:$BFA0 -> $8161. Step the battle scene while $05ED is nonzero.
; Inputs: $05ED, $047D and battle state (wFightJid, wFightIid).
; Outputs: Callers poll $05ED for completion. A = $06, N/Z clear.
; Side effects: May update OAM, sprites and CHR state. Returns in PRG $06.
far_call_battle_scene:
    /* C000 A9 05    */ lda #$05
    /* C002 20 A6 C9 */ jsr SwapBank

    /* C005 20 A0 BF */ jsr $BFA0

    /* C008 A9 06    */ lda #$06
    /* C00A 4C A6 C9 */ jmp SwapBank

; Purpose: $03:$8000 -> $800C. Dispatch turn phases including healing and enemy actions.
; Inputs: wUnk053F selects the phase. Handlers use map and unit state.
; Outputs: May advance wUnk053F or reset it and set zUnk84 to $20. A = $06, N/Z clear.
; Side effects: May update HP, movement data and unit state. Returns in PRG $06.
far_call_turn_phase:
    /* C00D A9 03    */ lda #:CODE_03_8000
    /* C00F 20 A6 C9 */ jsr SwapBank

    /* C012 20 00 80 */ jsr CODE_03_8000

    /* C015 A9 06    */ lda #$06
    /* C017 4C A6 C9 */ jmp SwapBank

; Purpose: $03:$8003 -> $82BD. Process thief terrain effects, then resume enemy actions.
; Inputs: zUnitPtrRed points to the acting unit. wUnk0542 selects the action.
; Outputs: May advance the active unit index or phase. A = $06, N/Z clear.
; Side effects: May alter village/chest cells and queue audio. Returns in PRG $06.
far_call_enemy_action:
    /* C01A A9 03    */ lda #:CODE_03_8003
    /* C01C 20 A6 C9 */ jsr SwapBank

    /* C01F 20 03 80 */ jsr CODE_03_8003

    /* C022 A9 06    */ lda #$06
    /* C024 4C A6 C9 */ jmp SwapBank

; Purpose: $03:$8006 -> $99E6. Dispatch turn-one or map-cell events.
; Inputs: zGameplayStep, sTurnNumber, sMapNum and event step $053E.
; Outputs: May advance $053E or zGameplayStep. A = $06, N/Z clear.
; Side effects: May stage map event data and audio requests. Returns in PRG $06.
far_call_map_events:
    /* C027 A9 03    */ lda #:CODE_03_8006
    /* C029 20 A6 C9 */ jsr SwapBank

    /* C02C 20 06 80 */ jsr CODE_03_8006

    /* C02F A9 06    */ lda #$06
    /* C031 4C A6 C9 */ jmp SwapBank

; Purpose: $0D:$8000 -> $A5D4. Run the initial scene loop selected by zSceneId case zero.
; Inputs: zSceneDispatchEnabled and zSceneId control the loop after scene setup.
; Outputs: Returns on scene change. Clearing zSceneDispatchEnabled selects zSceneId = 5. A = $06, N/Z clear.
; Side effects: Reinitializes display state and waits for frames. Returns in PRG $06.
far_call_opening_scene:
    /* C034 A9 0D    */ lda #$0D
    /* C036 20 A6 C9 */ jsr SwapBank

    /* C039 20 00 80 */ jsr $8000

    /* C03C A9 06    */ lda #$06
    /* C03E 4C A6 C9 */ jmp SwapBank

; Purpose: $03:$8009 -> $9EEE. Look up and process a map event at the supplied coordinates.
; Inputs: $053E selects the step. Step zero uses sMapNum and X/Y in $0501/$0500.
; Outputs: A match stages $053B-$053D. Completion resets $053E and sets zUnk84 to $19. A = $06, N/Z clear.
; Side effects: May queue audio and write event parameters. Returns in PRG $06.
far_call_map_event_at_xy:
    /* C041 A9 03    */ lda #:CODE_03_8009
    /* C043 20 A6 C9 */ jsr SwapBank

    /* C046 20 09 80 */ jsr CODE_03_8009

    /* C049 A9 06    */ lda #$06
    /* C04B 4C A6 C9 */ jmp SwapBank
