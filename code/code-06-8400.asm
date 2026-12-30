; Purpose: Tail-dispatch one gameplay update via the inline step table.
; Inputs: PRG $06 mapped, zGameplayStep ($24) normally $00..$0F.
; dispatch_frame jumps here at $0F:$F29A when $23=0, leaving $C14A
; stacked by $C148. No register or flag inputs needed for selection.
; Outputs: At handler entry A=target high, X/Y preserved, N/Z from Y,
; C=step bit 7, V unchanged. Ordinary handler RTS resumes at $C14B.
; Side effects: Switch consumes $8404, writes zSwitchPtr and zSwitchX/Y
; ($0C..$0F), then jumps indirectly. SP unchanged on handler entry.
; No bounds check, mapper write or hardware I/O. Handler exits vary.
dispatch_gameplay_step:
    /* 8400 A5 24    */ lda zGameplayStep
    /* 8402 20 4C C3 */ jsr Switch

; Switch reads two bytes relative to $8404. No fall-through here.
GameplayStepHandlers:
    /* 8405 25 84    */ .dw LOC_06_8425 ; $00
    /* 8407 2B 84    */ .dw LOC_06_842B ; $01
    /* 8409 9D 84    */ .dw LOC_06_849D ; $02
    /* 840B 0B 85    */ .dw LOC_06_850B ; $03
    /* 840D 11 85    */ .dw LOC_06_8511 ; $04
    /* 840F 27 85    */ .dw LOC_06_8527 ; $05
    /* 8411 BD 85    */ .dw LOC_06_85BD ; $06
    /* 8413 90 88    */ .dw LOC_06_8890 ; $07
    /* 8415 23 89    */ .dw LOC_06_8923 ; $08
    /* 8417 34 89    */ .dw LOC_06_8934 ; $09
    /* 8419 4C 89    */ .dw LOC_06_894C ; $0A
    /* 841B 4F 89    */ .dw LOC_06_894F ; $0B
    /* 841D 57 89    */ .dw LOC_06_8957 ; $0C
    /* 841F AC B5    */ .dw LOC_06_B5AC ; $0D
    /* 8421 71 B7    */ .dw LOC_06_B771 ; $0E
    /* 8423 EE B7    */ .dw LOC_06_B7EE ; $0F

; Address-only anchors in PRG $06. All handler bytes remain in BASE_BANK.
    .orga $8425
LOC_06_8425:
    .orga $842B
LOC_06_842B:
    .orga $849D
LOC_06_849D:
    .orga $850B
LOC_06_850B:
    .orga $8511
LOC_06_8511:
    .orga $8527
LOC_06_8527:
    .orga $85BD
LOC_06_85BD:
    .orga $8890
LOC_06_8890:
    .orga $8923
LOC_06_8923:
    .orga $8934
LOC_06_8934:
    .orga $894C
LOC_06_894C:
    .orga $894F
LOC_06_894F:
    .orga $8957
LOC_06_8957:
    .orga $B5AC
LOC_06_B5AC:
    .orga $B771
LOC_06_B771:
    .orga $B7EE
LOC_06_B7EE:
