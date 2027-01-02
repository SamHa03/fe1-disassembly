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
    /* 8411 BD 85    */ .dw dispatch_step_06_phase ; $06
    /* 8413 90 88    */ .dw deploy_roster_and_load_map_units ; $07
    /* 8415 23 89    */ .dw partition_excluded_units ; $08
    /* 8417 34 89    */ .dw render_map_and_center_point ; $09
    /* 8419 4C 89    */ .dw advance_gameplay_step ; $0A
    /* 841B 4F 89    */ .dw check_opening_map_events ; $0B
    /* 841D 57 89    */ .dw dispatch_step_0c_phase ; $0C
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
    /* 859C 4C B9 87    */ jmp stage_palette_and_advance_phase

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

; Purpose: Primary gameplay step $06. Prepare sprites and dispatch $84.
; Inputs: PRG $06 mapped, inherited $C14A, zUnk84=$00..$13,
; zUnk8B countdown and $8C phase (0/1). No register or flag inputs.
; Outputs: At target A=PC high byte, X unchanged. Y=0 unless $8B
; reached zero, then Y=old $8C. N/Z from Y, C=$84 bit 7, V unchanged.
; Side effects: Hide all OAM shadow sprites and reset zSpriteIt.
; $89EF decrements $8B, reloading from $8A01,Y and toggling $8C
; on zero. Both calls return normally. No window yield or bank write.
; Switch uses $0C..0F, pops $85CB and jumps. Handler inherits the
; frame return (ordinary RTS to $C14B), with no local continuation.
dispatch_step_06_phase:
    /* 85BD 20 88 C2    */ jsr ClearOamBuf
    /* 85C0 20 EF 89    */ jsr tick_sprite_blink
    /* 85C3 A9 00       */ lda #0
    /* 85C5 85 37       */ sta zSpriteIt
    /* 85C7 A5 84       */ lda zUnk84
    /* 85C9 20 4C C3    */ jsr Switch

; Unchecked LE words in PRG $06. $84 is shared with other steps.
GameplayStep06Phases:
    /* 85CC 92 8A       */ .dw LOC_06_8A92 ; $00
    /* 85CE 27 86       */ .dw prepare_unit_roster ; $01
    /* 85D0 F4 85       */ .dw dispatch_roster_text ; $02
    /* 85D2 7B 86       */ .dw update_roster_map_point ; $03
    /* 85D4 A8 86       */ .dw open_roster_layout_18 ; $04
    /* 85D6 BB 86       */ .dw wait_and_open_layout_16 ; $05
    /* 85D8 C5 86       */ .dw wait_and_open_layout_17 ; $06
    /* 85DA CF 86       */ .dw wait_and_draw_roster ; $07
    /* 85DC D5 86       */ .dw update_roster_selection ; $08
    /* 85DE E1 87       */ .dw finish_roster_fade ; $09
    /* 85E0 10 88       */ .dw wait_for_roster_detail_input ; $0A
    /* 85E2 66 AF       */ .dw LOC_06_AF66 ; $0B
    /* 85E4 24 88       */ .dw resume_roster_map_point ; $0C
    /* 85E6 29 88       */ .dw open_unit_layout_and_show_cell ; $0D
    /* 85E8 39 88       */ .dw wait_and_open_layout_0a ; $0E
    /* 85EA 46 88       */ .dw handle_unit_window_input ; $0F
    /* 85EC F6 AE       */ .dw LOC_06_AEF6 ; $10
    /* 85EE 1E AF       */ .dw LOC_06_AF1E ; $11
    /* 85F0 6F 88       */ .dw wait_for_unit_info_input ; $12
    /* 85F2 87 88       */ .dw restore_unit_cell_and_resume ; $13

; Purpose: Step 6 phase 2. Dispatch the layout / text sequence.
; Inputs: PRG and zBank29=6, wUnk05DB=0..2. No flag inputs. Window
; service may need Y=depth for op 6. Neither Switch sets up depth.
; Outputs: $05DB advances twice. $A122 waits for $7803 to copy
; zUnk26 to $84 and clear both $26 and $05DB.
; Side effects: Switch pops $85F9, uses $0C..0F, keeps X/Y/V,
; C=selector bit 7, N/Z from Y, A=target high. Tails inherit $C14A.
; Window calls use $44..46 and bank $0B. Treat A/X/Y/flags as volatile.
dispatch_roster_text:
    /* 85F4 AD DB 05    */ lda wUnk05DB
    /* 85F7 20 4C C3    */ jsr Switch

RosterTextHandlers:
    /* 85FA 00 86       */ .dw @open
    /* 85FC 08 86       */ .dw @prepare
    /* 85FE 22 A1       */ .dw LOC_06_A122

@open:
    /* 8600 EE DB 05    */ inc wUnk05DB
    /* 8603 A9 25       */ lda #$25
    /* 8605 4C 90 E6    */ jmp dispatch_window_layout

@prepare:
; Active window discards $860A and yields without advancing.
    /* 8608 20 5C E6    */ jsr service_window_or_return
    /* 860B A9 00       */ lda #0
    /* 860D 8D F0 77    */ sta sTextStreamSlot
    /* 8610 A9 B1       */ lda #$B1
    /* 8612 8D F4 77    */ sta sTextBankTable
    /* 8615 A9 01       */ lda #1
    /* 8617 8D F7 77    */ sta sUnk77F7
    /* 861A A9 04       */ lda #4
    /* 861C 85 26       */ sta zUnk26
    /* 861E A9 52       */ lda #$52
    /* 8620 8D F1 77    */ sta sTextEntryId
    /* 8623 EE DB 05    */ inc wUnk05DB
    /* 8626 60          */ rts

; Purpose: Step 6 phase 1. Compare the roster with the map limit.
; Inputs: PRG and zBank29=6, sMapNum, nonempty phase 0 roster,
; player units. No register or flag inputs. Slot 0 returns X=0.
; Outputs: Mark the first unit. If count > limit, leave limit-1
; slots in $05EA and enter phase 2. Otherwise mark by PID in reverse
; order and stage the palette via $87B9 (8 -> 9).
; Side effects: $00..05, $44..46, $72/73, unit +$12, roster status,
; and on the all-fit path $05F4 and script buffer. A/X/Y/flags vary.
; Bank 8 slot 0 returns through $CA19 to $8630. RTS or tail to frame.
prepare_unit_roster:
    /* 8627 A9 00       */ lda #0
    /* 8629 85 44       */ sta zFarFuncNum
    /* 862B A9 08       */ lda #8
    /* 862D 20 FA C9    */ jsr CallFarFunc ; $08:$BFA0 -> FN0_BA7A
    /* 8630 AD EA 05    */ lda wUnk05EA
    /* 8633 8D 6D 77    */ sta sRosterLimit
    /* 8636 CD 6C 77    */ cmp sRosterCount
    /* 8639 90 03       */ bcc @limit
    /* 863B AD 6C 77    */ lda sRosterCount
@limit:
    /* 863E 8D EA 05    */ sta wUnk05EA
    /* 8641 20 11 F1    */ jsr GetPlayerUnitsInR00
    /* 8644 A0 12       */ ldy #Unit.unk_12
    /* 8646 A9 01       */ lda #1
    /* 8648 91 00       */ sta (zR00), Y
    /* 864A 9D 70 77    */ sta sRosterStatus, X
    /* 864D AD 6C 77    */ lda sRosterCount
    /* 8650 CD 6D 77    */ cmp sRosterLimit
    /* 8653 90 08       */ bcc @mark
    /* 8655 F0 06       */ beq @mark
    /* 8657 CE EA 05    */ dec wUnk05EA
    /* 865A E6 84       */ inc zUnk84
    /* 865C 60          */ rts

@mark:
    /* 865D 20 11 F1    */ jsr GetPlayerUnitsInR00
    /* 8660 AE EA 05    */ ldx wUnk05EA
    /* 8663 BD 30 77    */ lda sUnk7730, X ; X=count..1, PIDs start at $7731
    /* 8666 20 9E F0    */ jsr FindUnitByPid ; No carry check before the write
    /* 8669 A0 12       */ ldy #Unit.unk_12
    /* 866B A9 01       */ lda #1
    /* 866D 91 00       */ sta (zR00), Y
    /* 866F CE EA 05    */ dec wUnk05EA
    /* 8672 D0 E9       */ bne @mark
    /* 8674 A9 08       */ lda #8
    /* 8676 85 84       */ sta zUnk84
    /* 8678 4C B9 87    */ jmp stage_palette_and_advance_phase

; Purpose: Step 6 phase 3. Draw and move the point, test new A.
; Inputs: PRG and zBank29=6, point $8E/$8F, view, $8C, $87/$88,
; sprite group $05C8, repeat and new input. No register or flag inputs.
; Outputs: Hold without A. Empty point -> 4. Unit -> $0D, script 1.
; Side effects: CHR animation and sprite state, scroll and map buffers.
; When $8C != 0, $A9BC tails to PutFarSprite using PRG 8, then
; restores PRG 6. Movement and unit hits can write wAudioRequest1.
; $A311 checks both sides, copies a hit to sUnitBuf and sets $0504.
; A/X/Y/flags and scratch volatile. RTS to frame. If $88 != 0,
; $AA6B pops $868F and skips the input test even on the last tick.
update_roster_map_point:
    /* 867B A9 00       */ lda #0
    /* 867D 85 97       */ sta zChrAnimPaused
    /* 867F A9 03       */ lda #3
    /* 8681 85 39       */ sta zSpriteAttrOverride
    /* 8683 A9 00       */ lda #0
    /* 8685 85 9A       */ sta zMapPointSprite
    /* 8687 20 BC A9    */ jsr LOC_06_A9BC
    /* 868A 20 33 A9    */ jsr LOC_06_A933
    /* 868D 20 6B AA    */ jsr LOC_06_AA6B
    /* 8690 A5 14       */ lda zInputNew
    /* 8692 29 80       */ and #$80
    /* 8694 F0 11       */ beq @done
    /* 8696 20 11 A3    */ jsr LOC_06_A311
    /* 8699 B0 0A       */ bcs @advance
    /* 869B A9 01       */ lda #1
    /* 869D 85 22       */ sta zPpuScriptRequest
    /* 869F A9 0D       */ lda #$0D
    /* 86A1 85 84       */ sta zUnk84
    /* 86A3 D0 02       */ bne @done
@advance:
    /* 86A5 E6 84       */ inc zUnk84
@done:
    /* 86A7 60          */ rts

; Purpose: Step 6 phase 4. Request script 8 and open layout $18.
; Inputs: PRG and zBank29=6, zChrBankOrMask. No register/flag inputs.
; Outputs: Phase 5. $59=$18, $5A=$18 OR mask (A reused).
; Side effects: MMC4 $B000/$C000, window state and $44..46.
; Tail through bank $0B slot 1, RTS via $CA19 to frame. A/X/Y/flags vary.
open_roster_layout_18:
    /* 86A8 E6 84       */ inc zUnk84
    /* 86AA A9 08       */ lda #8
    /* 86AC 85 22       */ sta zPpuScriptRequest
    /* 86AE A9 18       */ lda #$18
    /* 86B0 20 AE C9    */ jsr SwapLoChrBankA
    /* 86B3 20 B6 C9    */ jsr SwapLoChrBankB
    /* 86B6 A9 18       */ lda #$18
    /* 86B8 4C 90 E6    */ jmp dispatch_window_layout

; Purpose: Step 6 phase 5. Wait for idle, then open layout $16.
; Inputs: PRG and zBank29=6, window state. Op 6 needs Y=depth.
; Outputs: Active holds phase. Idle increments to 6.
; Side effects: Active drops $86BD. Both paths tail via bank $0B
; to frame. Window state, $97, $44..46 and A/X/Y/flags may change.
wait_and_open_layout_16:
    /* 86BB 20 5C E6    */ jsr service_window_or_return
    /* 86BE E6 84       */ inc zUnk84
    /* 86C0 A9 16       */ lda #$16
    /* 86C2 4C 90 E6    */ jmp dispatch_window_layout

; Purpose: Step 6 phase 6. Wait for idle, then open layout $17.
; Inputs: PRG and zBank29=6, window state. Op 6 needs Y=depth.
; Outputs: Active holds phase. Idle increments to 7.
; Side effects: Active drops $86C7. Both paths tail via bank $0B
; to frame. Window state, $97, $44..46 and A/X/Y/flags may change.
wait_and_open_layout_17:
    /* 86C5 20 5C E6    */ jsr service_window_or_return
    /* 86C8 E6 84       */ inc zUnk84
    /* 86CA A9 17       */ lda #$17
    /* 86CC 4C 90 E6    */ jmp dispatch_window_layout

; Purpose: Step 6 phase 7. Wait for idle, then enter shared roster code.
; Inputs: PRG and zBank29=6, window state. Op 6 needs Y=depth.
; Outputs: Active holds phase. Idle tail increments to 8 at $8AEB
; after $8AEE returns.
; Side effects: Active drops $86D1 and tails via bank $0B to frame.
; Window and sprite work, $97, $44..46 and A/X/Y/flags may change.
wait_and_draw_roster:
    /* 86CF 20 5C E6    */ jsr service_window_or_return
    /* 86D2 4C E8 8A    */ jmp LOC_06_8AE8

; Purpose: Step 6 phase 8. Draw roster sprites and process repeat input.
; Inputs: PRG and zBank29=6, inherited $C14A, zInputRepeat, nonempty
; roster, $7730 page start, cursor row 0..7 and $05EA slots remaining.
; No register or flag inputs. Index must be below sRosterCount.
; Outputs: Start with no slots -> 9. B -> $0B with continuation $0C.
; Select/left/right mask -> $0A. Toggle or page change -> 7.
; Otherwise retain 8. A/X/Y/flags volatile. RTS or tail to frame.
; Side effects: Unit +$12 and status mirror, sUnitBuf, sprite state,
; audio requests, $0310 rectangle and transfer queue. Uses $00..09,
; division scratch, $7B and temporary PRG 8 for sprites. Layout $0B
; uses bank $0B. No local window-service or scroll unwind.
update_roster_selection:
    /* 86D5 20 E9 8C    */ jsr LOC_06_8CE9
    /* 86D8 AD EA 05    */ lda wUnk05EA
    /* 86DB D0 09       */ bne @buttons
    /* 86DD A5 18       */ lda zInputRepeat
    /* 86DF C9 10       */ cmp #$10
    /* 86E1 D0 03       */ bne @buttons
    /* 86E3 4C B9 87    */ jmp stage_palette_and_advance_phase

@buttons:
    /* 86E6 A5 18       */ lda zInputRepeat
    /* 86E8 C9 80       */ cmp #$80
    /* 86EA F0 58       */ beq @toggle
    /* 86EC C9 08       */ cmp #$08
    /* 86EE F0 4E       */ beq @up
    /* 86F0 C9 04       */ cmp #$04
    /* 86F2 F0 44       */ beq @down
    /* 86F4 C9 40       */ cmp #$40
    /* 86F6 F0 07       */ beq @back
    ; After the exact matches, combinations with any masked bit qualify.
    /* 86F8 29 23       */ and #$23
    /* 86FA D0 0F       */ bne @details
    /* 86FC 4C 84 87    */ jmp @draw_remaining

@back:
    /* 86FF 20 99 F1    */ jsr request_audio_slot_1_bit_1
    /* 8702 A9 0C       */ lda #$0C
    /* 8704 85 26       */ sta zUnk26
    /* 8706 A9 0B       */ lda #$0B
    /* 8708 85 84       */ sta zUnk84
    /* 870A 60          */ rts

@details:
    /* 870B A9 0A       */ lda #$0A
    /* 870D 85 84       */ sta zUnk84

; Alternate entry: $8BB7 jumps here with phase 6 already set.
; Both paths inherit the frame return. No live register, flag or
; pointer needed. Copy the selected record and tail to layout $0B.
; FindUnitByPid carry is ignored here and on the toggle path.
@open_unit_layout:
    /* 870F AD 30 77    */ lda sUnk7730
    /* 8712 18          */ clc
    /* 8713 6D 6F 77    */ adc sRosterCursorRow
    /* 8716 A8          */ tay
    /* 8717 20 11 F1    */ jsr GetPlayerUnitsInR00
    /* 871A B9 31 77    */ lda sRosterPids, Y
    /* 871D 20 9E F0    */ jsr FindUnitByPid
    /* 8720 A9 F4       */ lda #<sUnitBuf
    /* 8722 85 02       */ sta zR02
    /* 8724 A9 76       */ lda #>sUnitBuf
    /* 8726 85 03       */ sta zR03
    /* 8728 A9 1B       */ lda #<_sizeof_Unit
    /* 872A 85 04       */ sta zR04
    /* 872C A9 00       */ lda #>_sizeof_Unit
    /* 872E 85 05       */ sta zR05
    /* 8730 20 09 C2    */ jsr MemCopy
    /* 8733 A9 0B       */ lda #$0B
    /* 8735 4C 90 E6    */ jmp dispatch_window_layout

@down:
    /* 8738 20 BA 8B    */ jsr LOC_06_8BBA
    /* 873B 4C 23 8D    */ jmp LOC_06_8D23

@up:
    /* 873E 20 C3 8B    */ jsr LOC_06_8BC3
    /* 8741 4C 23 8D    */ jmp LOC_06_8D23

@toggle:
    /* 8744 AD 30 77    */ lda sUnk7730
    /* 8747 18          */ clc
    /* 8748 6D 6F 77    */ adc sRosterCursorRow
    /* 874B A8          */ tay
    /* 874C 20 11 F1    */ jsr GetPlayerUnitsInR00
    /* 874F B9 31 77    */ lda sRosterPids, Y
    /* 8752 C9 01       */ cmp #$01
    ; PID 1 bypasses both the toggle and the count display.
    /* 8754 F0 59       */ beq @cursor
    /* 8756 20 9E F0    */ jsr FindUnitByPid
    /* 8759 AD 30 77    */ lda sUnk7730
    /* 875C 18          */ clc
    /* 875D 6D 6F 77    */ adc sRosterCursorRow
    /* 8760 AA          */ tax
    /* 8761 A0 12       */ ldy #Unit.unk_12
    /* 8763 B1 00       */ lda (zR00), Y
    ; Flip bit 0, then test the entire byte for zero.
    /* 8765 49 01       */ eor #$01
    /* 8767 91 00       */ sta (zR00), Y
    /* 8769 9D 70 77    */ sta sRosterStatus, X
    /* 876C F0 11       */ beq @release
    /* 876E AD EA 05    */ lda wUnk05EA
    /* 8771 D0 07       */ bne @consume
    ; No slots. A is zero, so clear both copies.
    /* 8773 91 00       */ sta (zR00), Y
    /* 8775 9D 70 77    */ sta sRosterStatus, X
    /* 8778 F0 08       */ beq @refresh

@consume:
    /* 877A CE EA 05    */ dec wUnk05EA
    ; If the decremented count has bit 7 set, undo the decrement.
    /* 877D 10 03       */ bpl @refresh

@release:
    /* 877F EE EA 05    */ inc wUnk05EA

@refresh:
    /* 8782 C6 84       */ dec zUnk84

@draw_remaining:
    /* 8784 AD EA 05    */ lda wUnk05EA
    /* 8787 85 00       */ sta zR00
    /* 8789 A9 02       */ lda #$02
    /* 878B 85 01       */ sta zR01
    /* 878D A9 11       */ lda #<(wUnk0310+1)
    /* 878F 85 08       */ sta zR08
    /* 8791 A9 03       */ lda #>(wUnk0310+1)
    /* 8793 85 09       */ sta zR09
    ; Two decimal tiles at $0311, then one row at pixel offsets Y=$20, X=$B8.
    /* 8795 20 EA C7    */ jsr format_u8_decimal_tiles
    /* 8798 A9 20       */ lda #$20
    /* 879A 85 00       */ sta zR00
    /* 879C A9 B8       */ lda #$B8
    /* 879E 85 01       */ sta zR01
    /* 87A0 20 17 C5    */ jsr GetScreenTilePPUAddr
    /* 87A3 A6 04       */ ldx zR04
    /* 87A5 A4 05       */ ldy zR05
    /* 87A7 A9 22       */ lda #$22
    /* 87A9 8D 10 03    */ sta wUnk0310
    ; On overflow EndTransfer drops the queue's inner return, resuming at $87AF.
    /* 87AC 20 42 C8    */ jsr queue_nametable_rectangle

@cursor:
    /* 87AF A9 02       */ lda #$02
    /* 87B1 85 39       */ sta zSpriteAttrOverride
    /* 87B3 20 1B 8C    */ jsr LOC_06_8C1B
    /* 87B6 4C 23 8D    */ jmp LOC_06_8D23

; Purpose: Stage the palette and advance $84, shared by the JMPs
; at $859C, $8678 and $86E3. Only the phase changes here.
; Inputs: PRG 6, phase 8 on known paths. No register or flag inputs.
; Outputs: Phase 9, A=0, X=Y=$24, N=Z=0, C/V preserved.
; Side effects: $B58C sets $05F4=6 and copies $24 bytes from $BA2F
; to wPpuScriptBuffer via MemCopy ($00..05). RTS to inherited frame.
stage_palette_and_advance_phase:
    /* 87B9 20 8C B5    */ jsr LOC_06_B58C
    /* 87BC E6 84       */ inc zUnk84
    /* 87BE 60          */ rts

; Purpose: Clear player unit +$12 unless it is $FF. Standalone
; code after RTS. No caller identified, runtime use unknown.
; Inputs: PRG 6, PID-zero terminated sBlueUnits. No register/flag inputs.
; Outputs: zR02 points to terminator, A=Y=0, Z=1, N=0, X unchanged.
; C/V from last pointer addition, unchanged if empty.
; Side effects: Clears even $F0. No count guard or roster mirror write.
; Balanced JSRs to IncR02ByA. Ordinary RTS to supplied return.
clear_non_ff_player_status:
    /* 87BF A9 90       */ lda #<sBlueUnits
    /* 87C1 85 02       */ sta zR02
    /* 87C3 A9 6A       */ lda #>sBlueUnits
    /* 87C5 85 03       */ sta zR03
    /* 87C7 D0 11       */ bne @test

@unit:
    /* 87C9 A0 12       */ ldy #Unit.unk_12
    /* 87CB B1 02       */ lda (zR02), Y
    /* 87CD C9 FF       */ cmp #$FF
    /* 87CF F0 04       */ beq @next
    /* 87D1 A9 00       */ lda #$00
    /* 87D3 91 02       */ sta (zR02), Y

@next:
    /* 87D5 A9 1B       */ lda #_sizeof_Unit
    /* 87D7 20 84 C3    */ jsr IncR02ByA

@test:
    /* 87DA A0 00       */ ldy #Unit.pid
    /* 87DC B1 02       */ lda (zR02), Y
    /* 87DE D0 E9       */ bne @unit
    /* 87E0 60          */ rts

; Purpose: Step 6 phase 9. Tick the fade or restore view and start step 7.
; Inputs: PRG and zBank29=6, $05F4, saved view, CHR mask. No register
; or flag inputs. Inherit the frame return through both Switch calls.
; Outputs: Nonzero countdown tails to bank 4 slot 2 even on its last
; tick. At zero clear depth and phase, advance $24, A=0, N=Z=0, X/Y/C/V intact.
; Side effects: Fade uses $44..46, $04D8 script and $22. Far RTS via
; $CA19, A=6, X/Y/flags volatile. Restore writes $63/64, $59/5A, MMC4
; low CHR registers and audio request 0, then RTS to frame.
finish_roster_fade:
    /* 87E1 AD F4 05    */ lda wUnk05F4
    /* 87E4 F0 09       */ beq @restore
    /* 87E6 A9 02       */ lda #$02
    /* 87E8 85 44       */ sta zFarFuncNum
    /* 87EA A9 04       */ lda #$04
    /* 87EC 4C FA C9    */ jmp CallFarFunc

@restore:
    /* 87EF AD 6F 76    */ lda sSavedMapViewRow
    /* 87F2 85 63       */ sta zMapViewRow
    /* 87F4 AD 70 76    */ lda sSavedMapViewColumn
    /* 87F7 85 64       */ sta zMapViewColumn
    /* 87F9 A9 1A       */ lda #$1A
    /* 87FB 20 AE C9    */ jsr SwapLoChrBankA
    ; A already includes zChrBankOrMask.
    /* 87FE 20 B6 C9    */ jsr SwapLoChrBankB
    /* 8801 A9 01       */ lda #$01
    /* 8803 8D F0 06    */ sta wAudioRequest0
    /* 8806 A9 00       */ lda #$00
    /* 8808 8D CE 05    */ sta wWindowDepth
    /* 880B 85 84       */ sta zUnk84
    /* 880D E6 24       */ inc zGameplayStep
    /* 880F 60          */ rts

; Purpose: Step 6 phase $0A. Draw markers, wait and test repeat input.
; Inputs: PRG and zBank29=6, roster, depth, $18. Op 6 requires Y=depth
; at service after drawing. No register or flag inputs to selection.
; Outputs: Idle plus input selects 7 and decrements depth without a guard.
; Side effects: $8D23 and $8C1B use sprites in bank 8. Active window
; drops $8815 and yields through bank $0B. Otherwise tail to cursor.
; Inherited frame return, $97/$44..46 and A/X/Y/flags volatile.
wait_for_roster_detail_input:
    /* 8810 20 23 8D    */ jsr LOC_06_8D23
    /* 8813 20 5C E6    */ jsr service_window_or_return
    /* 8816 A5 18       */ lda zInputRepeat
    /* 8818 F0 07       */ beq @cursor
    /* 881A A9 07       */ lda #$07
    /* 881C 85 84       */ sta zUnk84
    /* 881E CE CE 05    */ dec wWindowDepth

@cursor:
    /* 8821 4C 1B 8C    */ jmp LOC_06_8C1B

; Purpose: Step 6 phase $0C. Resume the map point after window close.
; Inputs: PRG 6, inherited frame return. No register or flag inputs.
; Outputs: A=3, N=Z=0. X/Y/C/V preserved.
; Side effects: Write $84 only. RTS to frame.
resume_roster_map_point:
    /* 8824 A9 03       */ lda #$03
    /* 8826 85 84       */ sta zUnk84
    /* 8828 60          */ rts

; Purpose: Step 6 phase $0D. Open layout 4 and expose the underlying cell.
; Inputs: PRG and zBank29=6, sUnitBuf, map view, transfer state.
; No register or flag inputs. Layout 4 selects sUnitBuf via $74/75.
; Outputs: Advance to $0E. $B85B calculates $0503/02 from unit and view.
; Side effects: Bank $0B slot 1, window state, $44..46, unit position
; scratch, map cell and transfer queue. A/X/Y/flags volatile.
; Tail RTS to frame. Layout JSR returns locally through $CA19.
open_unit_layout_and_show_cell:
    /* 8829 E6 84       */ inc zUnk84
    /* 882B A9 04       */ lda #$04
    /* 882D 20 90 E6    */ jsr dispatch_window_layout
    /* 8830 20 FF BA    */ jsr LOC_06_BAFF
    /* 8833 20 78 B8    */ jsr LOC_06_B878
    /* 8836 4C 5B B8    */ jmp LOC_06_B85B

; Purpose: Step 6 phase $0E. Wait, enable item checks and open layout $0A.
; Inputs: PRG and zBank29=6, window state, unit. Op 6 needs Y=depth.
; Outputs: Busy holds. Idle advances to $0F and increments $05E2.
; Side effects: Busy drops $883B. Both paths tail through bank $0B
; to frame. Window state, $97, $44..46 and A/X/Y/flags volatile.
wait_and_open_layout_0a:
    /* 8839 20 5C E6    */ jsr service_window_or_return
    /* 883C E6 84       */ inc zUnk84
    /* 883E EE E2 05    */ inc wWindowItemCheckPending
    /* 8841 A9 0A       */ lda #$0A
    /* 8843 4C 90 E6    */ jmp dispatch_window_layout

; Purpose: Step 6 phase $0F. Poll unit window and handle repeat input.
; Inputs: PRG and zBank29=6, $18, window and unit sprite state.
; Op 6 needs Y=depth. No input flags. Active service drops $8848.
; Outputs: Idle A/Select mask -> $10, else B/directions -> $0B
; with continuation $13. Otherwise hold. Inherit frame return.
; Side effects: $B971 uses $05DD=0 and bank $0B slot 3. Window
; close or audio and script requests. $97/$44..46 and A/X/Y/flags
; volatile. Ordinary RTS or window yield to frame.
handle_unit_window_input:
    /* 8846 20 5C E6    */ jsr service_window_or_return
    /* 8849 20 71 B9    */ jsr LOC_06_B971
    /* 884C A5 18       */ lda zInputRepeat
    /* 884E 29 A0       */ and #$A0
    /* 8850 F0 07       */ beq @other_buttons
    ; An empty stack makes the close request a no-op, still advance.
    /* 8852 20 6E E6    */ jsr request_window_close
    /* 8855 E6 84       */ inc zUnk84
    /* 8857 D0 15       */ bne @done

@other_buttons:
    /* 8859 A5 18       */ lda zInputRepeat
    /* 885B 29 4F       */ and #$4F
    /* 885D F0 0F       */ beq @done

; Shared tail: $8884 branches here on new input, bypassing
; the repeat tests. No incoming register or flag dependency.
@return_via_windows:
    /* 885F 20 99 F1    */ jsr request_audio_slot_1_bit_1
    /* 8862 A9 01       */ lda #$01
    /* 8864 85 22       */ sta zPpuScriptRequest
    /* 8866 A9 13       */ lda #$13
    /* 8868 85 26       */ sta zUnk26
    /* 886A A9 0B       */ lda #$0B
    /* 886C 85 84       */ sta zUnk84

@done:
    /* 886E 60          */ rts

; Purpose: Step 6 phase $12. Draw optional unit info and test new input.
; Inputs: PRG and zBank29=6, window state, $05E4, $14. Op 6 needs
; Y=depth. No input flags. Active service drops $8871 and yields.
; Outputs: Idle holds without new input, else branch to $885F.
; Side effects: Unless $05E4=$FF, bank $0A slot 1 draws sprites
; and returns via $CA19. Window state, $97, $44..46, A/X/Y/flags
; volatile. Shared audio/script path or ordinary RTS to frame.
wait_for_unit_info_input:
    /* 886F 20 5C E6    */ jsr service_window_or_return
    /* 8872 AD E4 05    */ lda wUnitInfoIndex
    /* 8875 C9 FF       */ cmp #$FF
    ; The sentinel skips drawing but still permits the new-input test.
    /* 8877 F0 09       */ beq @input
    /* 8879 A9 01       */ lda #$01
    /* 887B 85 44       */ sta zFarFuncNum
    /* 887D A9 0A       */ lda #$0A
    /* 887F 20 FA C9    */ jsr CallFarFunc

@input:
    /* 8882 A5 14       */ lda zInputNew
    /* 8884 D0 D9       */ bne handle_unit_window_input@return_via_windows
    /* 8886 60          */ rts

; Purpose: Step 6 phase $13. Restore the unit cell and resume the point.
; Inputs: PRG 6, $74/75 unit, $0500/01 coordinates, map and queue.
; No register or flag inputs. Inherited frame return.
; Outputs: A=3, N=Z=0, X/Y/C/V volatile. Set $84=3.
; Side effects: $B89A updates unit +$06/+$10/+$11, map and
; tile/attribute transfers. RTS to frame.
restore_unit_cell_and_resume:
    /* 8887 20 9A B8    */ jsr LOC_06_B89A
    /* 888A A9 03       */ lda #$03
    /* 888C 85 84       */ sta zUnk84
    /* 888E 60          */ rts

; $888F remains in BASE_BANK. No proven owner for the isolated $60.
    .orga $8890

; Purpose: Step 7. Deploy the selected roster in place, then load map units.
; Inputs: PRG and zBank29=6, working frame signal, sMapNum, blue records,
; PID-zero terminated roster and enough coordinate pairs outside map 1.
; No register or flag inputs. Inherit $C14A through the primary Switch.
; Outputs: $05EA counts $FF plus $F0, $66=0, step 8. A=zPPUCTRL,
; X=$1B, Y=0, N=Z=0, C/V from the sum. Ordinary RTS to $0F:$C14B.
; Side effects: Blank display, clear nametables, OAM and scroll shadows.
; Disable NMI, then enable it with rendering still off. Far calls via
; $CA19 restore PRG 6. Uses $00..05, $12, $44..46, $72..77, sUnitBuf,
; $7730, blue records and map cells. No input, window or scroll service.
deploy_roster_and_load_map_units:
    /* 8890 20 3E C7    */ jsr ClearDisableDisplay
    /* 8893 20 73 C7    */ jsr SetApplyDisableNmi
    /* 8896 AD 74 76    */ lda sMapNum
    /* 8899 C9 01       */ cmp #$01
    ; Map 1 bypasses the roster and its coordinate stream.
    /* 889B F0 68       */ beq @load_map_units
    /* 889D A9 00       */ lda #$00
    /* 889F 85 44       */ sta zFarFuncNum
    /* 88A1 A9 08       */ lda #$08
    ; Bank 8 slot 0 (FN0_BA7A). Skip the limit byte at $72/73.
    /* 88A3 20 FA C9    */ jsr CallFarFunc
    /* 88A6 A5 72       */ lda zUnitPtr72
    /* 88A8 18          */ clc
    /* 88A9 69 01       */ adc #$01
    /* 88AB 85 72       */ sta zUnitPtr72
    /* 88AD 90 02       */ bcc @begin
    /* 88AF E6 73       */ inc zUnitPtr72+1

@begin:
    /* 88B1 A0 00       */ ldy #$00

@next_pid:
    /* 88B3 8C 30 77    */ sty sUnk7730
    /* 88B6 20 11 F1    */ jsr GetPlayerUnitsInR00
    /* 88B9 B9 31 77    */ lda sRosterPids, Y
    /* 88BC F0 47       */ beq @load_map_units
    ; Assumes a match. Carry ignored even if $00 points to the terminator.
    /* 88BE 20 9E F0    */ jsr FindUnitByPid
    /* 88C1 A0 12       */ ldy #Unit.unk_12
    /* 88C3 B1 00       */ lda (zR00), Y
    /* 88C5 D0 06       */ bne @place
    ; Zero becomes $F0. Skip placement without consuming a coordinate.
    /* 88C7 A9 F0       */ lda #$F0
    /* 88C9 91 00       */ sta (zR00), Y
    /* 88CB D0 32       */ bne @advance

    ; Any nonzero result qualifies. Clear the entire deployment byte.
@place:
    /* 88CD A5 00       */ lda zR00
    /* 88CF 85 74       */ sta zUnitLoadDst
    /* 88D1 A5 01       */ lda zR01
    /* 88D3 85 75       */ sta zUnitLoadDst+1
    /* 88D5 A0 12       */ ldy #Unit.unk_12
    /* 88D7 A9 00       */ lda #$00
    /* 88D9 91 74       */ sta (zUnitLoadDst), Y
    /* 88DB A9 01       */ lda #$01
    /* 88DD 85 44       */ sta zFarFuncNum
    /* 88DF A9 08       */ lda #$08
    ; Bank 8 slot 1 (FN1_BA93). Y/X to unit and $04/05.
    /* 88E1 20 FA C9    */ jsr CallFarFunc
    ; Get old cell in A and its address in $00/01. Replace with JID*2.
    /* 88E4 20 1B A9    */ jsr LOC_06_A91B
    /* 88E7 A0 06       */ ldy #Unit.cell
    /* 88E9 91 74       */ sta (zUnitLoadDst), Y
    /* 88EB A0 01       */ ldy #Unit.jid
    /* 88ED B1 74       */ lda (zUnitLoadDst), Y
    /* 88EF 0A          */ asl A
    /* 88F0 A0 00       */ ldy #$00
    /* 88F2 91 00       */ sta (zR00), Y
    /* 88F4 A5 72       */ lda zUnitPtr72
    /* 88F6 18          */ clc
    /* 88F7 69 02       */ adc #$02
    /* 88F9 85 72       */ sta zUnitPtr72
    /* 88FB 90 02       */ bcc @advance
    /* 88FD E6 73       */ inc zUnitPtr72+1

@advance:
    /* 88FF AC 30 77    */ ldy sUnk7730
    /* 8902 C8          */ iny
    /* 8903 10 AE       */ bpl @next_pid

    ; Bank 8 slot 2 (LoadMapPlayerUnits) also runs on map 1.
@load_map_units:
    /* 8905 A9 02       */ lda #$02
    /* 8907 85 44       */ sta zFarFuncNum
    /* 8909 A9 08       */ lda #$08
    /* 890B 20 FA C9    */ jsr CallFarFunc
    ; Counts include the PID-zero record. $02 counts $FF and $04 counts $F0.
    /* 890E 20 B3 B8    */ jsr LOC_06_B8B3
    /* 8911 A5 02       */ lda zR02
    /* 8913 18          */ clc
    /* 8914 65 04       */ adc zR04
    /* 8916 8D EA 05    */ sta wUnk05EA
    /* 8919 A9 00       */ lda #$00
    /* 891B 85 66       */ sta zUnk65+1

    ; Shared tail. Step 8 branches here from $8929 when $05EA is zero.
@enable_nmi_and_advance:
    /* 891D 20 7D C7    */ jsr SetApplyEnableNmi
    /* 8920 E6 24       */ inc zGameplayStep
    /* 8922 60          */ rts

; Purpose: Step 8. Move $FF/$F0 records behind the active units.
; Inputs: PRG and zBank29=6, terminated blue array, $05EA marker count.
; No register or flag inputs. Inherit the main-loop return at $C14A.
; Outputs: Step 9, NMI enabled. Zero count returns via $891D with
; A=zPPUCTRL, X/Y/C/V intact. Far path returns A=6, X/Y/C/V volatile.
; N=Z=0 on either return. Rendering stays off.
; Side effects: $2000/$2002, $CD. Bank 2 slot 0 ($A9BF) uses $00..05,
; $44..46, $65/66, $72/73, $78/79, sUnitBuf and $05EA. It rotates
; marked records, processes the boundary and advances $24 itself.
; Tail JMP via $CA19 restores PRG 6 and returns directly to $C14B.
partition_excluded_units:
    /* 8923 20 73 C7    */ jsr SetApplyDisableNmi
    /* 8926 AD EA 05    */ lda wUnk05EA
    /* 8929 F0 F2       */ beq deploy_roster_and_load_map_units@enable_nmi_and_advance
    /* 892B A9 00       */ lda #$00
    /* 892D 85 44       */ sta zFarFuncNum
    /* 892F A9 02       */ lda #$02
    /* 8931 4C FA C9    */ jmp CallFarFunc

; Purpose: Step 9. Set up map rendering and center the map point.
; Inputs: PRG 6, view row/column, map, PPU and frame state.
; No register or flag inputs. Inherit $C14A.
; Outputs: Point = post-setup view + 8 per axis, phase 0, step $0A.
; A=0, N=Z=0, C/V from row addition, X/Y volatile. RTS to frame.
; Side effects: $A78B prepares nametables, scroll, CHR and display,
; may clamp the view column to 16, requests script 1 and pauses CHR
; animation. Uses rendering scratch and waits on frame signals.
render_map_and_center_point:
    /* 8934 20 8B A7    */ jsr LOC_06_A78B
    /* 8937 A5 64       */ lda zMapViewColumn
    /* 8939 18          */ clc
    /* 893A 69 08       */ adc #$08
    /* 893C 85 8F       */ sta zMapPointColumn
    /* 893E A5 63       */ lda zMapViewRow
    /* 8940 18          */ clc
    /* 8941 69 08       */ adc #$08
    /* 8943 85 8E       */ sta zMapPointRow
    /* 8945 A9 00       */ lda #$00
    /* 8947 85 84       */ sta zUnk84
    /* 8949 E6 24       */ inc zGameplayStep
    /* 894B 60          */ rts

; Purpose: Step $0A and shared advance path for step $0B.
; Inputs: PRG 6, $24, inherited frame. No register or flag inputs.
; Outputs: Next step, N/Z from INC. A/X/Y/C/V unchanged.
; Side effects: Write only $24. RTS to frame in both cases.
advance_gameplay_step:
    /* 894C E6 24       */ inc zGameplayStep
    /* 894E 60          */ rts

; Purpose: Step $0B. Bypass or service opening map events.
; Inputs: PRG 6, $60, turn, map and event phase $053E. No incoming
; registers or flags required. Inherit $C14A.
; Outputs: Nonzero $60 branches to $894C with A=$60. Otherwise
; $03:$99E6 may hold or advance to $0C. A=6, N=Z=0 after $C027.
; Side effects: Event path uses unit, text, sprite and audio state.
; X/Y/C/V volatile there. The trampoline forces PRG 6, RTS to frame.
check_opening_map_events:
    /* 894F A5 60       */ lda zUnk60
    /* 8951 D0 F9       */ bne advance_gameplay_step
    /* 8953 20 27 C0    */ jsr far_call_map_events
    /* 8956 60          */ rts

; Purpose: Step $0C. Tail-dispatch a gameplay phase via $84.
; Inputs: PRG 6, $05ED, $8B/$8C, phase normally $00..$43.
; No register or flag inputs to selection. Preserve inherited $C14A.
; Outputs: A=target high, X unchanged. Y=$05ED if nonzero, else
; zero or old blink phase on reload. N/Z from Y, C=phase bit 7,
; V unchanged. Ordinary target RTS resumes at $0F:$C14B.
; Side effects: Hide OAM sprites and tick blink only outside the
; battle scene. Switch consumes $8966, uses $0C..0F and jumps via
; the inline words. No bounds check or local return after Switch.
dispatch_step_0c_phase:
    /* 8957 AC ED 05    */ ldy wBattleSceneState
    /* 895A D0 06       */ bne @dispatch
    /* 895C 20 88 C2    */ jsr ClearOamBuf
    /* 895F 20 EF 89    */ jsr tick_sprite_blink

@dispatch:
    /* 8962 A5 84       */ lda zUnk84
    /* 8964 20 4C C3    */ jsr Switch

; $00..$43 physical slots, 62 distinct overlay targets in PRG 6.
; $2F..$34 repeat $13..$18. Reachability varies by phase.
GameplayStep0CPhases:
    /* 8967 03 8A       */ .dw LOC_06_8A03 ; $00
    /* 8969 24 8A       */ .dw LOC_06_8A24 ; $01
    /* 896B 67 8A       */ .dw LOC_06_8A67 ; $02
    /* 896D E8 8A       */ .dw LOC_06_8AE8 ; $03
    /* 896F 95 8B       */ .dw LOC_06_8B95 ; $04
    /* 8971 B8 8C       */ .dw LOC_06_8CB8 ; $05
    /* 8973 D8 8C       */ .dw LOC_06_8CD8 ; $06
    /* 8975 61 8D       */ .dw LOC_06_8D61 ; $07
    /* 8977 72 8E       */ .dw LOC_06_8E72 ; $08
    /* 8979 0B 8F       */ .dw LOC_06_8F0B ; $09
    /* 897B 63 8F       */ .dw LOC_06_8F63 ; $0A
    /* 897D A2 8F       */ .dw LOC_06_8FA2 ; $0B
    /* 897F E4 8F       */ .dw LOC_06_8FE4 ; $0C
    /* 8981 17 90       */ .dw LOC_06_9017 ; $0D
    /* 8983 23 90       */ .dw LOC_06_9023 ; $0E
    /* 8985 42 90       */ .dw LOC_06_9042 ; $0F
    /* 8987 5D 90       */ .dw LOC_06_905D ; $10
    /* 8989 06 91       */ .dw LOC_06_9106 ; $11
    /* 898B 42 91       */ .dw LOC_06_9142 ; $12
    /* 898D D7 91       */ .dw LOC_06_91D7 ; $13
    /* 898F E1 92       */ .dw LOC_06_92E1 ; $14
    /* 8991 EA 92       */ .dw LOC_06_92EA ; $15
    /* 8993 0B 93       */ .dw LOC_06_930B ; $16
    /* 8995 16 93       */ .dw LOC_06_9316 ; $17
    /* 8997 0A B1       */ .dw LOC_06_B10A ; $18
    /* 8999 97 93       */ .dw LOC_06_9397 ; $19
    /* 899B D4 93       */ .dw LOC_06_93D4 ; $1A
    /* 899D E5 93       */ .dw LOC_06_93E5 ; $1B
    /* 899F 25 94       */ .dw LOC_06_9425 ; $1C
    /* 89A1 4C 94       */ .dw LOC_06_944C ; $1D
    /* 89A3 79 95       */ .dw LOC_06_9579 ; $1E
    /* 89A5 9A 99       */ .dw LOC_06_999A ; $1F
    /* 89A7 5F A1       */ .dw LOC_06_A15F ; $20
    /* 89A9 8D A1       */ .dw LOC_06_A18D ; $21
    /* 89AB C8 AE       */ .dw LOC_06_AEC8 ; $22
    /* 89AD F6 AE       */ .dw LOC_06_AEF6 ; $23
    /* 89AF 1E AF       */ .dw LOC_06_AF1E ; $24
    /* 89B1 30 AF       */ .dw LOC_06_AF30 ; $25
    /* 89B3 66 AF       */ .dw LOC_06_AF66 ; $26
    /* 89B5 88 AF       */ .dw LOC_06_AF88 ; $27
    /* 89B7 92 AF       */ .dw LOC_06_AF92 ; $28
    /* 89B9 B8 AF       */ .dw LOC_06_AFB8 ; $29
    /* 89BB FA AF       */ .dw LOC_06_AFFA ; $2A
    /* 89BD 08 B0       */ .dw LOC_06_B008 ; $2B
    /* 89BF 38 B0       */ .dw LOC_06_B038 ; $2C
    /* 89C1 4E B0       */ .dw LOC_06_B04E ; $2D
    /* 89C3 EA B0       */ .dw LOC_06_B0EA ; $2E
    /* 89C5 D7 91       */ .dw LOC_06_91D7 ; $2F
    /* 89C7 E1 92       */ .dw LOC_06_92E1 ; $30
    /* 89C9 EA 92       */ .dw LOC_06_92EA ; $31
    /* 89CB 0B 93       */ .dw LOC_06_930B ; $32
    /* 89CD 16 93       */ .dw LOC_06_9316 ; $33
    /* 89CF 0A B1       */ .dw LOC_06_B10A ; $34
    /* 89D1 F3 B0       */ .dw LOC_06_B0F3 ; $35
    /* 89D3 F7 B3       */ .dw LOC_06_B3F7 ; $36
    /* 89D5 C2 B2       */ .dw LOC_06_B2C2 ; $37
    /* 89D7 49 B3       */ .dw LOC_06_B349 ; $38
    /* 89D9 DC 8F       */ .dw LOC_06_8FDC ; $39
    /* 89DB C5 B2       */ .dw LOC_06_B2C5 ; $3A
    /* 89DD CE B2       */ .dw LOC_06_B2CE ; $3B
    /* 89DF 90 93       */ .dw LOC_06_9390 ; $3C
    /* 89E1 F7 A5       */ .dw LOC_06_A5F7 ; $3D
    /* 89E3 BE A6       */ .dw LOC_06_A6BE ; $3E
    /* 89E5 C4 A6       */ .dw LOC_06_A6C4 ; $3F
    /* 89E7 03 A7       */ .dw LOC_06_A703 ; $40
    /* 89E9 C8 90       */ .dw LOC_06_90C8 ; $41
    /* 89EB 14 A7       */ .dw LOC_06_A714 ; $42
    /* 89ED 0C 90       */ .dw LOC_06_900C ; $43

; Purpose: Tick sprite visibility timing for $85C0 and $895F.
; Inputs: PRG 6, $8B countdown and $8C phase (0/1, unchecked).
; Outputs: X/C/V unchanged. Nonzero DEC preserves A/Y, N/Z from DEC.
; On expiry Y=old phase, A=new phase, N/Z from EOR. Ordinary RTS.
; Side effects: Zero on entry wraps to $FF. On expiry reload from
; the old phase and toggle bit 0. $AA10 skips drawing when $8C=0.
tick_sprite_blink:
    /* 89EF C6 8B       */ dec zUnk8B
    /* 89F1 D0 0D       */ bne @done
    /* 89F3 A4 8C       */ ldy zSpriteBlinkPhase
    /* 89F5 B9 01 8A    */ lda SpriteBlinkReloads, Y
    /* 89F8 85 8B       */ sta zUnk8B
    /* 89FA A5 8C       */ lda zSpriteBlinkPhase
    /* 89FC 49 01       */ eor #$01
    /* 89FE 85 8C       */ sta zSpriteBlinkPhase

@done:
    /* 8A00 60          */ rts

SpriteBlinkReloads:
    /* 8A01 10 08       */ .db $10, $08

; Address-only anchors in PRG $06. Their bytes remain in BASE_BANK.
    .orga $8A03
LOC_06_8A03:
    .orga $8A24
LOC_06_8A24:
    .orga $8A67
LOC_06_8A67:
    .orga $8A92
LOC_06_8A92:
    .orga $8AE8
LOC_06_8AE8:
    .orga $8B95
LOC_06_8B95:
    .orga $8BBA
LOC_06_8BBA:
    .orga $8BC3
LOC_06_8BC3:
    .orga $8C1B
LOC_06_8C1B:
    .orga $8CB8
LOC_06_8CB8:
    .orga $8CD8
LOC_06_8CD8:
    .orga $8CE9
LOC_06_8CE9:
    .orga $8D23
LOC_06_8D23:
    .orga $8D61
LOC_06_8D61:
    .orga $8E72
LOC_06_8E72:
    .orga $8F0B
LOC_06_8F0B:
    .orga $8F63
LOC_06_8F63:
    .orga $8FA2
LOC_06_8FA2:
    .orga $8FDC
LOC_06_8FDC:
    .orga $8FE4
LOC_06_8FE4:
    .orga $900C
LOC_06_900C:
    .orga $9017
LOC_06_9017:
    .orga $9023
LOC_06_9023:
    .orga $9042
LOC_06_9042:
    .orga $905D
LOC_06_905D:
    .orga $90C8
LOC_06_90C8:
    .orga $9106
LOC_06_9106:
    .orga $9142
LOC_06_9142:
    .orga $91D7
LOC_06_91D7:
    .orga $92E1
LOC_06_92E1:
    .orga $92EA
LOC_06_92EA:
    .orga $930B
LOC_06_930B:
    .orga $9316
LOC_06_9316:
    .orga $9390
LOC_06_9390:
    .orga $9397
LOC_06_9397:
    .orga $93D4
LOC_06_93D4:
    .orga $93E5
LOC_06_93E5:
    .orga $9425
LOC_06_9425:
    .orga $944C
LOC_06_944C:
    .orga $9579
LOC_06_9579:
    .orga $999A
LOC_06_999A:
    .orga $A122
LOC_06_A122:
    .orga $A15F
LOC_06_A15F:
    .orga $A18D
LOC_06_A18D:
    .orga $A311
LOC_06_A311:
    .orga $A5F7
LOC_06_A5F7:
    .orga $A6BE
LOC_06_A6BE:
    .orga $A6C4
LOC_06_A6C4:
    .orga $A703
LOC_06_A703:
    .orga $A714
LOC_06_A714:
    .orga $A78B
LOC_06_A78B:
    .orga $A91B
LOC_06_A91B:
    .orga $A933
LOC_06_A933:
    .orga $A9BC
LOC_06_A9BC:
    .orga $AA61
LOC_06_AA61:
    .orga $AA6B
LOC_06_AA6B:
    .orga $AEC8
LOC_06_AEC8:
    .orga $AEF6
LOC_06_AEF6:
    .orga $AF1E
LOC_06_AF1E:
    .orga $AF30
LOC_06_AF30:
    .orga $AF66
LOC_06_AF66:
    .orga $AF88
LOC_06_AF88:
    .orga $AF92
LOC_06_AF92:
    .orga $AFB8
LOC_06_AFB8:
    .orga $AFFA
LOC_06_AFFA:
    .orga $B008
LOC_06_B008:
    .orga $B038
LOC_06_B038:
    .orga $B04E
LOC_06_B04E:
    .orga $B0EA
LOC_06_B0EA:
    .orga $B0F3
LOC_06_B0F3:
    .orga $B10A
LOC_06_B10A:
    .orga $B2C2
LOC_06_B2C2:
    .orga $B2C5
LOC_06_B2C5:
    .orga $B2CE
LOC_06_B2CE:
    .orga $B349
LOC_06_B349:
    .orga $B3F7
LOC_06_B3F7:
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
    .orga $B85B
LOC_06_B85B:
    .orga $B878
LOC_06_B878:
    .orga $B89A
LOC_06_B89A:
    .orga $B8B3
LOC_06_B8B3:
    .orga $B971
LOC_06_B971:
    .orga $B97F
LOC_06_B97F:
    .orga $BAFF
LOC_06_BAFF:
