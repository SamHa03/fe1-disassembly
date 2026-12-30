
FindUnitByPid:
    ; Input: zR00 = unit array to look through, A = pid
    ; Output: zR00 = address of unit, C cleared if found

    /* F09E 85 02    */ sta zR02
    /* F0A0 4C A8 F0 */ jmp @begin

@lop:
    /* F0A3 A9 1B    */ lda #_sizeof_Unit
    /* F0A5 20 79 C3 */ jsr IncR00ByA

@begin:
    /* F0A8 A0 00    */ ldy #Unit.pid
    /* F0AA B1 00    */ lda (zR00), Y

    /* F0AC C9 00    */ cmp #0
    /* F0AE F0 15    */ beq @end

    /* F0B0 A0 12    */ ldy #Unit.unk_12
    /* F0B2 B1 00    */ lda (zR00), Y

    /* F0B4 C9 FF    */ cmp #$FF
    /* F0B6 F0 EB    */ beq @lop

    /* F0B8 C9 F0    */ cmp #$F0
    /* F0BA F0 E7    */ beq @lop

    /* F0BC A0 00    */ ldy #Unit.pid
    /* F0BE B1 00    */ lda (zR00), Y

    /* F0C0 C5 02    */ cmp zR02
    /* F0C2 D0 DF    */ bne @lop

    /* F0C4 18       */ clc

@end:
    /* F0C5 60       */ rts

FindPlayerUnitAt:
    ; Input:
    ; - zR02 = y position
    ; - zR03 = x position
    ; Output:
    ; - zR00 = address of unit
    ; - C = cleared if found

    /* F0C6 98       */ tya
    /* F0C7 48       */ pha
    /* F0C8 8A       */ txa
    /* F0C9 48       */ pha

    /* F0CA 20 11 F1 */ jsr GetPlayerUnitsInR00

    /* F0CD A2 36    */ ldx #$36
    /* F0CF D0 09    */ bne BeginUnitSearchAt

FindEnemyUnitAt:
    ; Input:
    ; - zR02 = y position
    ; - zR03 = x position
    ; Output:
    ; - zR00 = address of unit
    ; - C = cleared if found

    /* F0D1 98       */ tya
    /* F0D2 48       */ pha
    /* F0D3 8A       */ txa
    /* F0D4 48       */ pha

    /* F0D5 20 1A F1 */ jsr GetEnemyUnitsInR00

    /* F0D8 A2 14    */ ldx #$14

BeginUnitSearchAt:
    /* F0DA 4C E7 F0 */ jmp @begin

@lop:
    /* F0DD CA       */ dex

    /* F0DE E0 00    */ cpx #0
    /* F0E0 F0 2A    */ beq @end

    /* F0E2 A9 1B    */ lda #_sizeof_Unit
    /* F0E4 20 79 C3 */ jsr IncR00ByA

@begin:
    /* F0E7 A0 00    */ ldy #Unit.pid
    /* F0E9 B1 00    */ lda (zR00), Y

    /* F0EB C9 00    */ cmp #0
    /* F0ED F0 1D    */ beq @end

    /* F0EF A0 12    */ ldy #Unit.unk_12
    /* F0F1 B1 00    */ lda (zR00), Y

    /* F0F3 C9 FF    */ cmp #$FF
    /* F0F5 F0 E6    */ beq @lop

    /* F0F7 C9 F0    */ cmp #$F0
    /* F0F9 F0 E2    */ beq @lop

    /* F0FB A0 10    */ ldy #Unit.y
    /* F0FD B1 00    */ lda (zR00), Y

    /* F0FF C5 02    */ cmp zR02
    /* F101 D0 DA    */ bne @lop

    /* F103 A0 11    */ ldy #Unit.x
    /* F105 B1 00    */ lda (zR00), Y

    /* F107 C5 03    */ cmp zR03
    /* F109 D0 D2    */ bne @lop

    /* F10B 18       */ clc

@end:
    /* F10C 68       */ pla
    /* F10D AA       */ tax
    /* F10E 68       */ pla
    /* F10F A8       */ tay

    /* F110 60       */ rts

GetPlayerUnitsInR00:
    /* F111 A9 90    */ lda #<sBlueUnits
    /* F113 85 00    */ sta zR00
    /* F115 A9 6A    */ lda #>sBlueUnits
    /* F117 85 01    */ sta zR00+1

    /* F119 60       */ rts

GetEnemyUnitsInR00:
    /* F11A A9 78    */ lda #<sRedUnits
    /* F11C 85 00    */ sta zR00
    /* F11E A9 70    */ lda #>sRedUnits
    /* F120 85 01    */ sta zR00+1

    /* F122 60       */ rts

; Purpose: Find the next nonzero +$12 byte other than $FF or $F0.
; Inputs: zUnitLoadDst points one Unit before the first candidate.
; Outputs: Advance pointer by $1B modulo 65536 before each test. PID
; zero ends search (A=Y=0, C=Z=1, N=0). Match returns C=Z=0, Y=$12,
; A=field, N from A-$F0. X preserved. V from last low-byte addition.
; Side effects: Updates pointer only. No bounds check or input flags.
; Unmarked here means only that neither excluded byte was seen.
next_unit_with_nonzero_unmarked_status:
@lop:
    /* F123 A9 1B    */ lda #_sizeof_Unit
    /* F125 18       */ clc
    /* F126 65 74    */ adc zUnitLoadDst
    /* F128 85 74    */ sta zUnitLoadDst
    /* F12A 90 02    */ bcc +

    /* F12C E6 75    */ inc zUnitLoadDst+1

+:
    /* F12E A0 00    */ ldy #Unit.pid
    /* F130 B1 74    */ lda (zUnitLoadDst), Y

    /* F132 C9 00    */ cmp #0
    /* F134 F0 0F    */ beq @end

    /* F136 A0 12    */ ldy #Unit.unk_12
    /* F138 B1 74    */ lda (zUnitLoadDst), Y
    /* F13A F0 E7    */ beq @lop

    /* F13C C9 FF    */ cmp #$FF
    /* F13E F0 E3    */ beq @lop

    /* F140 C9 F0    */ cmp #$F0
    /* F142 F0 DF    */ beq @lop

    /* F144 18       */ clc

@end:
    /* F145 60       */ rts

; Purpose: Find the next record with $FF or $F0 at +$12.
; Inputs: zUnitPtr72 points one Unit before the first candidate.
; Outputs: Advance by $1B modulo 65536 before testing PID at +0.
; PID zero returns C=1, A=Y=0. Match returns C=0, Y=$12, A=field.
; Both return N=0, Z=1. X preserved. V from last low-byte addition.
; Side effects: Updates pointer only. No count limit or input flags.
next_unit_with_ff_or_f0_status:
@lop:
    /* F146 A9 1B    */ lda #_sizeof_Unit
    /* F148 18       */ clc
    /* F149 65 72    */ adc zUnitPtr72
    /* F14B 85 72    */ sta zUnitPtr72
    /* F14D 90 02    */ bcc @check_current_unit

    /* F14F E6 73    */ inc zUnitPtr72+1

; Bank $02 also calls here with the first candidate already in zUnitPtr72.
; Same return contract. V is unchanged if the first test returns.
@check_current_unit:
    /* F151 A0 00    */ ldy #Unit.pid
    /* F153 B1 72    */ lda (zUnitPtr72), Y

    /* F155 C9 00    */ cmp #0
    /* F157 F0 0D    */ beq @end

    /* F159 A0 12    */ ldy #Unit.unk_12
    /* F15B B1 72    */ lda (zUnitPtr72), Y

    /* F15D C9 FF    */ cmp #$FF
    /* F15F F0 04    */ beq @ret

    /* F161 C9 F0    */ cmp #$F0
    /* F163 D0 E1    */ bne @lop

@ret:
    /* F165 18       */ clc

@end:
    /* F166 60       */ rts

; Purpose: Compare up to 54 PID bytes, including empty slots.
; Inputs: A=PID (zero allowed), zR00/01=first Unit. No flag inputs.
; Outputs: C=0 on match, X=index. C=1 on exhaustion, X=54 with
; pointer still at index 53. A=last tested PID, Y=0, Z=1, N=0.
; V from last low-byte addition, unchanged for a first-slot match.
; Side effects: Save key in zR08. Advance zR00/01 by $1B per step
; modulo 65536. No +$12 filter, early zero stop or record writes.
find_pid_in_54_unit_slots:
    /* F167 85 08    */ sta zR08

    /* F169 A2 00    */ ldx #0

    /* F16B F0 0A    */ beq @begin

@lop:
    /* F16D E8       */ inx
    /* F16E E0 36    */ cpx #$36
    /* F170 B0 0E    */ bcs @end

    /* F172 A9 1B    */ lda #_sizeof_Unit
    /* F174 20 79 C3 */ jsr IncR00ByA

@begin:
    /* F177 A0 00    */ ldy #Unit.pid
    /* F179 B1 00    */ lda (zR00), Y

    /* F17B C5 08    */ cmp zR08
    /* F17D D0 EE    */ bne @lop

    /* F17F 18       */ clc

@end:
    /* F180 60       */ rts

; Purpose: Request audio slot 1, bit 2 (mask $04).
; Inputs: None. Independent entry with its own RTS.
; Outputs: A=$04, N=Z=0. X/Y/C/V preserved.
; Side effects: Replace wAudioRequest1. No merge or direct APU write.
request_audio_slot_1_bit_2:
    /* F181 A9 04    */ lda #$04
    /* F183 8D F1 06 */ sta wAudioRequest1
    /* F186 60       */ rts

; Purpose: Request audio slot 1, bit 0 (mask $01).
; Inputs: None. Independent entry with its own RTS.
; Outputs: A=$01, N=Z=0. X/Y/C/V preserved.
; Side effects: Replace wAudioRequest1. No merge or direct APU write.
request_audio_slot_1_bit_0:
    /* F187 A9 01    */ lda #$01
    /* F189 8D F1 06 */ sta wAudioRequest1
    /* F18C 60       */ rts

; Purpose: Request audio slot 1, bit 3 (mask $08).
; Inputs: None. Independent entry with its own RTS.
; Outputs: A=$08, N=Z=0. X/Y/C/V preserved.
; Side effects: Replace wAudioRequest1. No merge or direct APU write.
request_audio_slot_1_bit_3:
    /* F18D A9 08    */ lda #$08
    /* F18F 8D F1 06 */ sta wAudioRequest1
    /* F192 60       */ rts

; Purpose: Request audio slot 8, bit 4 (mask $10).
; Inputs: None. Independent entry with its own RTS.
; Outputs: A=$10, N=Z=0. X/Y/C/V preserved.
; Side effects: Replace wAudioRequest8. No merge or direct APU write.
request_audio_slot_8_bit_4:
    /* F193 A9 10    */ lda #$10
    /* F195 8D F8 06 */ sta wAudioRequest8
    /* F198 60       */ rts

; Purpose: Request audio slot 1, bit 1 (mask $02).
; Inputs: None. Independent entry with its own RTS.
; Outputs: A=$02, N=Z=0. X/Y/C/V preserved.
; Side effects: Replace wAudioRequest1. No merge or direct APU write.
request_audio_slot_1_bit_1:
    /* F199 A9 02    */ lda #$02
    /* F19B 8D F1 06 */ sta wAudioRequest1
    /* F19E 60       */ rts

; Purpose: Decode A as request slot (high nibble) and bit (low).
; Inputs: A=packed selector. Nonzero sUnk767A inhibits this path.
; Outputs: If inhibited, X=gate, N/Z from X, A/Y/C/V preserved.
; Else X=low nibble, Y=high nibble, A=mask, N/Z from A, C=0,
; V preserved. Balanced PHA/PLA keeps the selector for the shifts.
; Side effects: Replace $06F0+Y. No direct APU write. X>=8 reads
; past the masks into MapCellPalettes. Y>=10 exceeds the ten slots.
request_packed_audio:
    /* F19F AE 7A 76 */ ldx sUnk767A
    /* F1A2 D0 12    */ bne @end

    /* F1A4 48       */ pha

    /* F1A5 29 0F    */ and #$0F
    /* F1A7 AA       */ tax
    /* F1A8 68       */ pla
    /* F1A9 29 F0    */ and #$F0
    /* F1AB 4A       */ lsr A
    /* F1AC 4A       */ lsr A
    /* F1AD 4A       */ lsr A
    /* F1AE 4A       */ lsr A
    /* F1AF A8       */ tay
    /* F1B0 BD B7 F1 */ lda AudioRequestMasks.w, X
    /* F1B3 99 F0 06 */ sta wAudioRequest0, Y

@end:
    /* F1B6 60       */ rts

; One-hot masks for bit indices 0..7. The following bytes belong to MapCellPalettes.
AudioRequestMasks:
    /* F1B7 ...      */ .db $01, $02, $04, $08, $10, $20, $40, $80
