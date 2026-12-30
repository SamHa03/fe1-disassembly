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
    /* 8405 25 84    */ .dw stage_palette_and_advance ; $00
    /* 8407 2B 84    */ .dw wait_for_fade_and_initialize ; $01
    /* 8409 9D 84    */ .dw dispatch_unit_restore ; $02
    /* 840B 0B 85    */ .dw unpack_map_and_advance ; $03
    /* 840D 11 85    */ .dw load_enemy_units_and_advance ; $04
    /* 840F 27 85    */ .dw dispatch_map_pan ; $05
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

; Purpose: Step $00. Stage the $BA2F palette script and advance to $01.
; Inputs: GameplayStepHandlers[0], PRG $06 and inherited $C14A.
; No register or flag inputs. Outputs: $24++, A=0, X=Y=$24 (36),
; N/Z from step, C/V preserved. RTS to $C14B.
; Side effects: $B58C sets $05F4=6 and tail-copies 36 bytes into
; wPpuScriptBuffer via MemCopy. Uses zR00..05. No direct PPU write.
stage_palette_and_advance:
    /* 8425 20 8C B5    */ jsr LOC_06_B58C
    /* 8428 E6 24       */ inc zGameplayStep
    /* 842A 60          */ rts

; Purpose: Step $01. Poll the palette fade, then select setup or step 9.
; Inputs: PRG $06, zBank29=6, $05F4, $60, sMapNum, working frame signal.
; No register or flag inputs. Inherited return $C14A.
; Outputs: Hold during fade, else $24++ or ($24,$84)=(9,0) if $60=2.
; N/Z from bank, increment or zero respectively. A/X/Y/C/V path-dependent.
; Side effects: $04 slot 2 via CallFarFunc tail returns through $CA19.
; Otherwise mask display, possibly request audio via $B97F, or on
; $60=0/map 1 gate NMI around SRAM clears. Uses $00..03 and $44..46.
; Normal exits resume $C14B. No scene-selector write.
wait_for_fade_and_initialize:
    /* 842B AD F4 05    */ lda wUnk05F4
    /* 842E F0 09       */ beq @disable_display
    /* 8430 A9 02       */ lda #$02
    /* 8432 85 44       */ sta zFarFuncNum
    /* 8434 A9 04       */ lda #$04
    /* 8436 4C FA C9    */ jmp CallFarFunc

@disable_display:
    /* 8439 20 1F C7    */ jsr SetApplyDisableDisplay
    /* 843C A5 60       */ lda zUnk60
    /* 843E F0 11       */ beq @check_map
    /* 8440 C9 02       */ cmp #$02
    /* 8442 D0 56       */ bne @advance
    /* 8444 20 7F B9    */ jsr LOC_06_B97F
    /* 8447 A9 09       */ lda #$09
    /* 8449 85 24       */ sta zGameplayStep
    /* 844B A9 00       */ lda #$00
    /* 844D 85 84       */ sta zUnk84
    /* 844F F0 4B       */ beq @done

@check_map:
    /* 8451 AD 74 76    */ lda sMapNum
    /* 8454 C9 01       */ cmp #$01
    /* 8456 D0 42       */ bne @advance

    ; Clear both unit arrays ($6A90..$72AE), stopping before sMapCell.
    /* 8458 20 73 C7    */ jsr SetApplyDisableNmi
    /* 845B A9 90       */ lda #<sBlueUnits
    /* 845D 85 00       */ sta zR00
    /* 845F A9 6A       */ lda #>sBlueUnits
    /* 8461 85 01       */ sta zR01
    /* 8463 A9 1F       */ lda #$1F
    /* 8465 85 02       */ sta zR02
    /* 8467 A9 08       */ lda #$08
    /* 8469 85 03       */ sta zR03
    /* 846B A9 00       */ lda #$00
    /* 846D 20 25 C2    */ jsr MemFill

    ; Clear $7681..$76ED inclusive, then six individual bytes. Skip $767C.
    /* 8470 A9 81       */ lda #<sUnk7681
    /* 8472 85 00       */ sta zR00
    /* 8474 A9 76       */ lda #>sUnk7681
    /* 8476 85 01       */ sta zR01
    /* 8478 A9 6D       */ lda #$6D
    /* 847A 85 02       */ sta zR02
    /* 847C A9 00       */ lda #$00
    /* 847E 85 03       */ sta zR03
    /* 8480 20 25 C2    */ jsr MemFill
    /* 8483 A9 00       */ lda #$00
    /* 8485 8D 7A 76    */ sta sUnk767A
    /* 8488 8D 7B 76    */ sta $767B
    /* 848B 8D 7D 76    */ sta $767D
    /* 848E 8D 7E 76    */ sta $767E
    /* 8491 8D 7F 76    */ sta sUnk767F
    /* 8494 8D 80 76    */ sta $7680
    /* 8497 20 7D C7    */ jsr SetApplyEnableNmi

@advance:
    /* 849A E6 24       */ inc zGameplayStep

@done:
    /* 849C 60          */ rts

; Purpose: Step $02. Skip or run the bank $0B unit restore sequence.
; Inputs: PRG $06, $29=6, $84=0/1, $60, $05F4, $05EE and $62.
; No register or flag inputs. Switch consumes $84A1, leaving $C14A.
; Outputs: $60=0 on begin advances to 3. Otherwise wait in phase 1
; until restore finishes, then tail to $B757 (step 1) or restart.
; A/X/Y/N/Z/C/V vary. Normal RTS resumes $C14B. Reset abandons it.
; Side effects: $0C..0F, OAM shadow, unit SRAM, $62/$61, $76ED,
; palette staging, $44..46, PRG swaps and audio request 0.
dispatch_unit_restore:
    /* 849D A5 84       */ lda zUnk84
    /* 849F 20 4C C3    */ jsr Switch

@RestoreHandlers:
    /* 84A2 A6 84       */ .dw @begin
    /* 84A4 C6 84       */ .dw @poll

@begin:
    /* 84A6 20 88 C2    */ jsr ClearOamBuf
    /* 84A9 A5 60       */ lda zUnk60
    /* 84AB F0 16       */ beq @advance
    /* 84AD 20 F6 84    */ jsr clear_unit_storage
    /* 84B0 A9 00       */ lda #$00
    /* 84B2 85 62       */ sta zUnk62
    /* 84B4 8D ED 76    */ sta sUnk76ED
    /* 84B7 A9 01       */ lda #$01
    /* 84B9 8D EE 05    */ sta wUnitRestoreStep
    /* 84BC 20 8C B5    */ jsr LOC_06_B58C
    /* 84BF E6 84       */ inc zUnk84
    /* 84C1 D0 02       */ bne @return

@advance:
    /* 84C3 E6 24       */ inc zGameplayStep

@return:
    /* 84C5 60          */ rts

@poll:
    /* 84C6 AD F4 05    */ lda wUnk05F4
    /* 84C9 F0 09       */ beq @restore
    /* 84CB A9 02       */ lda #$02
    /* 84CD 85 44       */ sta zFarFuncNum
    /* 84CF A9 04       */ lda #$04
    /* 84D1 4C FA C9    */ jmp CallFarFunc

    ; $0B:$BFAC -> $9F16 dispatches $05EE. Poll again while nonzero.
@restore:
    /* 84D4 A9 06       */ lda #$06
    /* 84D6 85 44       */ sta zFarFuncNum
    /* 84D8 A9 0B       */ lda #$0B
    /* 84DA 20 FA C9    */ jsr CallFarFunc
    /* 84DD AD EE 05    */ lda wUnitRestoreStep
    /* 84E0 D0 13       */ bne @done
    /* 84E2 A5 62       */ lda zUnk62
    /* 84E4 F0 07       */ beq @resume
    /* 84E6 A9 00       */ lda #$00
    /* 84E8 85 61       */ sta zUnk61
    /* 84EA 4C 75 C0    */ jmp ENTRY_RESET

@resume:
    /* 84ED A9 01       */ lda #$01
    /* 84EF 8D F0 06    */ sta wAudioRequest0
    /* 84F2 4C 57 B7    */ jmp LOC_06_B757

@done:
    /* 84F5 60          */ rts

; Purpose: Zero both unit arrays with a tail call to MemFill.
; Inputs: JSR at $84AD, PRG $06. No register or flag inputs.
; Outputs: A=0, X=Y=$1F, Z=1, N=0, C/V preserved. RTS to $84B0.
; Side effects: Overwrite $6A90..$72AE and zR00..03. No mapper I/O.
clear_unit_storage:
    /* 84F6 A9 90       */ lda #<sBlueUnits
    /* 84F8 85 00       */ sta zR00
    /* 84FA A9 6A       */ lda #>sBlueUnits
    /* 84FC 85 01       */ sta zR01
    /* 84FE A9 1F       */ lda #$1F
    /* 8500 85 02       */ sta zR02
    /* 8502 A9 08       */ lda #$08
    /* 8504 85 03       */ sta zR03
    /* 8506 A9 00       */ lda #$00
    /* 8508 4C 25 C2    */ jmp MemFill

; Purpose: Step $03. Unpack the selected map and advance to $04.
; Inputs: sMapNum and PRG $06 with zBank51=6. No register/flag inputs.
; Outputs: A=saved bank, X preserved, Y=$20, N/Z from $24++,
; C/V from last row pointer addition. RTS via $C14A to $C14B.
; Side effects: UnpackMap maps $02 or $09, writes sMapCell rows,
; dimensions and view, then restores PRG from saved $51.
; Scratch $00/$01/$08/$68..6B/$7B.
unpack_map_and_advance:
    /* 850B 20 85 D3    */ jsr UnpackMap
    /* 850E E6 24       */ inc zGameplayStep
    /* 8510 60          */ rts

; Purpose: Step $04. Load enemy units with map-cell tag bit 0 set.
; Inputs: PRG $06, $29=6, sMapNum and unpacked map. No register/flag inputs.
; Outputs: $76ED=0, A=0, $24++ to 5, N/Z from step. X/Y/C/V from
; LoadMapEnemyUnits. RTS through inherited $C14A.
; Side effects: $08 slot 3 via CallFarFunc ($44..46, saved bank,
; synthetic return $CA18). Writes red units, unit buffers and map cells.
; $08:$BB78 combines $76ED with the shifted class ID.
load_enemy_units_and_advance:
    /* 8511 A9 01       */ lda #$01
    /* 8513 8D ED 76    */ sta sUnk76ED
    /* 8516 A9 03       */ lda #$03
    /* 8518 85 44       */ sta zFarFuncNum
    /* 851A A9 08       */ lda #$08
    /* 851C 20 FA C9    */ jsr CallFarFunc
    /* 851F A9 00       */ lda #$00
    /* 8521 8D ED 76    */ sta sUnk76ED
    /* 8524 E6 24       */ inc zGameplayStep
    /* 8526 60          */ rts

; Purpose: Step $05. Set up the map view, then pan around its edges.
; Inputs: PRG $06, $84=0/1, view, map bounds, sMapNum, zSlowTimer,
; scroll state and frame signal. No register or flag inputs.
; Outputs: Hold step 5 until timer expires and view reaches (0,0)
; at the origin test. Then step 6 with $84=9 on map 1, else $84=0.
; A/X/Y/N/Z/C/V path-dependent. Inherited RTS resumes at $C14B.
; Side effects: Switch consumes $852B ($0C..0F). Save view, initialize
; rendering via $A78B (PPU/CHR/NMI), request audio, update scroll
; and map transfers. Active $AA6B discards the return to $85B8.
dispatch_map_pan:
    /* 8527 A5 84       */ lda zUnk84
    /* 8529 20 4C C3    */ jsr Switch

@PanHandlers:
    /* 852C 30 85       */ .dw @begin
    /* 852E 57 85       */ .dw @update

@begin:
    /* 8530 A5 63       */ lda zMapViewRow
    /* 8532 8D 6F 76    */ sta sSavedMapViewRow
    /* 8535 A5 64       */ lda zMapViewColumn
    /* 8537 8D 70 76    */ sta sSavedMapViewColumn
    /* 853A A0 00       */ ldy #$00
    /* 853C 84 63       */ sty zMapViewRow
    /* 853E 84 64       */ sty zMapViewColumn
    /* 8540 8C 04 05    */ sty wScrollDirectionIndex
    /* 8543 A9 03       */ lda #$03
    /* 8545 85 2F       */ sta zSlowTimer
    /* 8547 A9 00       */ lda #$00
    /* 8549 8D E1 05    */ sta $05E1
    /* 854C 20 8B A7    */ jsr LOC_06_A78B
    /* 854F A9 01       */ lda #$01
    /* 8551 8D F5 06    */ sta wAudioRequest5
    /* 8554 E6 84       */ inc zUnk84
    /* 8556 60          */ rts

    ; The slow timer counts down every ten timer ticks. Wait through 3 and 2.
@update:
    /* 8557 A5 2F       */ lda zSlowTimer
    /* 8559 C9 02       */ cmp #$02
    /* 855B B0 5B       */ bcs @done
    /* 855D A9 00       */ lda #$00
    /* 855F 85 97       */ sta zChrAnimPaused
    /* 8561 A5 88       */ lda zMapScrollRemaining
    /* 8563 D0 50       */ bne @scroll

    ; $AA61 starts a 16-pixel move if permitted. Rotate only if blocked.
    /* 8565 AC 04 05    */ ldy wScrollDirectionIndex
    /* 8568 B9 B9 85    */ lda @PanDirections, Y
    /* 856B 85 87       */ sta zMapScrollDirection
    /* 856D 20 61 AA    */ jsr LOC_06_AA61
    /* 8570 A5 88       */ lda zMapScrollRemaining
    /* 8572 D0 0D       */ bne @check_origin
    /* 8574 AC 04 05    */ ldy wScrollDirectionIndex
    /* 8577 C8          */ iny
    /* 8578 C0 04       */ cpy #$04
    /* 857A 90 02       */ bcc @store_index
    /* 857C A0 00       */ ldy #$00

@store_index:
    /* 857E 8C 04 05    */ sty wScrollDirectionIndex

@check_origin:
    /* 8581 A5 2F       */ lda zSlowTimer
    /* 8583 D0 30       */ bne @scroll
    /* 8585 A5 63       */ lda zMapViewRow
    /* 8587 D0 2C       */ bne @scroll
    /* 8589 A5 64       */ lda zMapViewColumn
    /* 858B D0 28       */ bne @scroll
    /* 858D AD 74 76    */ lda sMapNum
    /* 8590 C9 01       */ cmp #$01
    /* 8592 D0 0B       */ bne @set_target

    ; $87B9 stages the palette, increments $84 once more, then returns.
    /* 8594 A9 06       */ lda #$06
    /* 8596 85 24       */ sta zGameplayStep
    /* 8598 A9 08       */ lda #$08
    /* 859A 85 84       */ sta zUnk84
    /* 859C 4C B9 87    */ jmp LOC_06_87B9

@set_target:
    /* 859F A5 64       */ lda zMapViewColumn
    /* 85A1 18          */ clc
    /* 85A2 69 08       */ adc #$08
    /* 85A4 85 8F       */ sta zMapPointColumn
    /* 85A6 A5 63       */ lda zMapViewRow
    /* 85A8 18          */ clc
    /* 85A9 69 08       */ adc #$08
    /* 85AB 85 8E       */ sta zMapPointRow
    /* 85AD A9 00       */ lda #$00
    /* 85AF 85 84       */ sta zUnk84
    /* 85B1 E6 24       */ inc zGameplayStep
    /* 85B3 D0 03       */ bne @done

    ; $88=0 returns locally. Otherwise two PLAs remove $85B7.
@scroll:
    /* 85B5 20 6B AA    */ jsr LOC_06_AA6B

@done:
    /* 85B8 60          */ rts

; Direction masks for $AA1F, in right, down, left, up order.
@PanDirections:
    /* 85B9 01 04 02 08 */ .db $01, $04, $02, $08

; Address-only anchors in PRG $06. Their bytes remain in BASE_BANK.
    .orga $85BD
LOC_06_85BD:
    .orga $87B9
LOC_06_87B9:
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
    .orga $A78B
LOC_06_A78B:
    .orga $AA61
LOC_06_AA61:
    .orga $AA6B
LOC_06_AA6B:
    .orga $B58C
LOC_06_B58C:
    .orga $B5AC
LOC_06_B5AC:
    .orga $B757
LOC_06_B757:
    .orga $B771
LOC_06_B771:
    .orga $B7EE
LOC_06_B7EE:
    .orga $B97F
LOC_06_B97F:
