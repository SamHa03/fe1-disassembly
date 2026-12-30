
; Purpose: Yield the calling update to a pending window operation.
; Inputs: wWindowState, JSR return above the update's return, zBank29
; matching the return bank. Operation 6 needs one-based depth in Y.
; Outputs: Idle RTS (SP +2), A=0, N=0,Z=1, X/Y/C/V and PRG intact.
; Active: A=restored bank, N/Z from A, X/Y/C/V handler-dependent.
; Side effects: Active sets zChrAnimPaused, pulls low/high (SP +2),
; reloads state and jumps to $E684. Store operation in $05DE and use
; $0B slot 0 via CallFarFunc ($44..46). $9251 dispatches via Switch
; ($0C..0F). On normal return restore $29/$51/$A000 and resume the
; outer caller (net SP +4). No selector check or flag input here.
service_window_or_return:
    /* E65C AD CC 05 */ lda wWindowState
    /* E65F F0 0C    */ beq @end

    /* E661 A9 01    */ lda #1
    /* E663 85 97    */ sta zChrAnimPaused

    ; discard return location
    /* E665 68       */ pla
    /* E666 68       */ pla

    /* E667 AD CC 05 */ lda wWindowState
    /* E66A 4C 84 E6 */ jmp dispatch_window_operation

@end:
    /* E66D 60       */ rts

; Purpose: Request removal of the top window if the stack is nonempty.
; Inputs: wWindowDepth, no register or flag inputs.
; Outputs: A=0 for empty (no writes), else A=3. N/Z from A.
; Side effects: Copy nonzero depth to target and restore index, reset
; row progress and set state 3. X/Y/C/V preserved. No bank switch.
request_window_close:
    /* E66E AD CE 05 */ lda wWindowDepth
    /* E671 F0 10    */ beq @end

    /* E673 8D CD 05 */ sta wWindowTargetDepth
    /* E676 8D D3 05 */ sta wWindowRestoreIndex

    /* E679 A9 00    */ lda #0
    /* E67B 8D D4 05 */ sta wWindowRowsProcessed

    /* E67E A9 03    */ lda #3
    /* E680 8D CC 05 */ sta wWindowState

@end:
    /* E683 60       */ rts

; Purpose: Dispatch A through bank $0B:$9251 (far slot 0).
; Inputs: A=operation 0..6, Y=one-based window for operation 6.
; No flag input to dispatch. zBank29 must identify the return bank.
; Outputs: A=restored bank, N/Z from A. Operation 6 sets $6E/6F to
; the descriptor. Other outputs and X/Y/C/V depend on the operation.
; Side effects: Write wWindowOperation and far-call scratch. Tail-call
; CallFarFunc, switching PRG and restoring via SwapBank. No bounds check.
dispatch_window_operation:
    /* E684 8D DE 05 */ sta wWindowOperation

    /* E687 A9 00    */ lda #$0
    /* E689 85 44    */ sta zFarFuncNum
    /* E68B A9 0B    */ lda #$B
    /* E68D 4C FA C9 */ jmp CallFarFunc

; Purpose: Dispatch a window layout through bank $0B:$8000 (far slot 1).
; Inputs: A=layout selector, layout-specific RAM, zBank29=return bank.
; No flag input to dispatch. The table lookup is unchecked.
; Outputs: A=restored bank, N/Z from A. Treat X/Y/C/V as clobbered.
; Side effects: Write wWindowLayout and far-call scratch. Tail-call
; CallFarFunc. Selected handlers can build window content and dimensions.
dispatch_window_layout:
    /* E690 8D E8 05 */ sta wWindowLayout
    /* E693 A9 01    */ lda #$1
    /* E695 85 44    */ sta zFarFuncNum
    /* E697 A9 0B    */ lda #$B
    /* E699 4C FA C9 */ jmp CallFarFunc

; Purpose: Fetch one byte for the bank $0A text stream reader.
; Inputs: zUnitLoadSrc ($76/77 shared as stream pointer), unsigned Y,
; sTextSourceBank (zero keeps current mapping). No input flags.
; Outputs: A=sTextStreamByte, N/Z from A. X/Y/C/V preserved.
; Side effects: Optional PRG switch, then force $0A via MMC4BANK.
; No pointer advance, bank shadow update or command interpretation.
read_banked_text_byte:
    /* E69C AD F2 77 */ lda sTextSourceBank
    /* E69F F0 03    */ beq +

    /* E6A1 8D 00 A0 */ sta MMC4BANK

+:
    /* E6A4 B1 76    */ lda (zUnitLoadSrc), Y
    /* E6A6 8D 34 79 */ sta sTextStreamByte

    /* E6A9 A9 0A    */ lda #$A
    /* E6AB 8D 00 A0 */ sta MMC4BANK

    /* E6AE AD 34 79 */ lda sTextStreamByte
    /* E6B1 60       */ rts

; Purpose: Resolve a bank-local text table entry for a stream slot.
; Inputs: sTextSourceBank (0 keeps mapping), sTextBankTable low nibble,
; sTextEntryId (0..255), sTextStreamSlot (0/1). No flag inputs.
; Outputs: zR04/05=word[$BFE0+2*table]+2*ID modulo 65536. Store the
; entry's low/high bytes in sTextPtrLo/Hi[X]. X=slot, Y=1, A=$0A,
; N=Z=0. C/V from low-byte ADC, independent of high-byte increments.
; Side effects: No table or slot checks. Force bank $0A via MMC4BANK
; without updating shadows. Slot >=2 can overwrite neighboring fields.
resolve_banked_text_pointer:
    /* E6B2 AD F2 77 */ lda sTextSourceBank
    /* E6B5 F0 06    */ beq +

    /* E6B7 AD F2 77 */ lda sTextSourceBank
    /* E6BA 8D 00 A0 */ sta MMC4BANK

+:
    /* E6BD AD F4 77 */ lda sTextBankTable
    /* E6C0 29 0F    */ and #$F
    /* E6C2 0A       */ asl A
    /* E6C3 A8       */ tay

    /* E6C4 B9 E0 BF */ lda EVERYBANK_BFE0, Y
    /* E6C7 85 04    */ sta zR04
    /* E6C9 B9 E1 BF */ lda EVERYBANK_BFE0+1, Y
    /* E6CC 85 05    */ sta zR04+1

    /* E6CE AD F1 77 */ lda sTextEntryId
    /* E6D1 0A       */ asl A
    /* E6D2 90 02    */ bcc +

    /* E6D4 E6 05    */ inc zR04+1

+:
    /* E6D6 18       */ clc
    /* E6D7 65 04    */ adc zR04
    /* E6D9 85 04    */ sta zR04
    /* E6DB 90 02    */ bcc +

    /* E6DD E6 05    */ inc zR04+1

+:
    /* E6DF A0 00    */ ldy #0
    /* E6E1 B1 04    */ lda (zR04), Y

    /* E6E3 AE F0 77 */ ldx sTextStreamSlot

    /* E6E6 9D 12 78 */ sta sTextPtrLo, X

    /* E6E9 C8       */ iny

    /* E6EA B1 04    */ lda (zR04), Y
    /* E6EC 9D 14 78 */ sta sTextPtrHi, X

    /* E6EF A9 0A    */ lda #$A
    /* E6F1 8D 00 A0 */ sta MMC4BANK

    /* E6F4 60       */ rts
