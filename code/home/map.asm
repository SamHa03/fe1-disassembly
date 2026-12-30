
; Purpose: Move up one 32-tile row, wrapping within NT0 or NT1.
; Inputs: zR00/01 = PPU tile address (little endian). No flag inputs.
; Outputs: Subtract 32 modulo 65536 in place. Add $03C0 once if the
; result is below $2000 or in $23C0..$23FF. No NT2/NT3 wrap.
; Side effects: Clobbers A and N/Z/C/V. Preserves X/Y. No PPU access.
retreat_nametable_row:
    /* D358 A5 00    */ lda zR00

    /* D35A 38       */ sec
    /* D35B E9 20    */ sbc #SCREEN_TILE_W

    /* D35D 85 00    */ sta zR00
    /* D35F B0 02    */ bcs @LOC_D363

    /* D361 C6 01    */ dec zR00+1

@LOC_D363:
    /* D363 A5 01    */ lda zR00+1

    /* D365 C9 20    */ cmp #>PPU_NT0
    /* D367 90 0E    */ bcc @LOC_D377

    /* D369 C9 24    */ cmp #>PPU_NT1
    /* D36B B0 17    */ bcs @LOC_D384

    /* D36D C9 23    */ cmp #$23
    /* D36F 90 13    */ bcc @LOC_D384

    /* D371 A5 00    */ lda zR00
    /* D373 C9 C0    */ cmp #$C0
    /* D375 90 0D    */ bcc @LOC_D384

@LOC_D377:
    /* D377 18       */ clc
    /* D378 A5 00    */ lda zR00
    /* D37A 69 C0    */ adc #$C0
    /* D37C 85 00    */ sta zR00
    /* D37E A5 01    */ lda zR00+1
    /* D380 69 03    */ adc #$03
    /* D382 85 01    */ sta zR00+1

@LOC_D384:
    /* D384 60       */ rts

UnpackMap:
    /* D385 A5 51    */ lda zBank51
    /* D387 85 08    */ sta zR08

    /* D389 A0 02    */ ldy #2
    /* D38B AD 74 76 */ lda sMapNum
    /* D38E C9 0E    */ cmp #$0E
    /* D390 90 04    */ bcc +

    /* D392 E9 0D    */ sbc #$0D
    /* D394 A0 09    */ ldy #9

+:
    /* D396 84 01    */ sty zR01 ; map bank
    /* D398 85 00    */ sta zR00 ; map number

    /* D39A A5 01    */ lda zR01
    /* D39C 20 A6 C9 */ jsr SwapBank

    /* D39F A4 00    */ ldy zR00
    /* D3A1 88       */ dey
    /* D3A2 98       */ tya
    /* D3A3 0A       */ asl A
    /* D3A4 A8       */ tay

    /* D3A5 B9 00 80 */ lda $8000, Y
    /* D3A8 85 68    */ sta zUnk68
    /* D3AA B9 01 80 */ lda $8000+1, Y
    /* D3AD 85 69    */ sta zUnk68+1

    /* D3AF A9 AF    */ lda #<sMapCell
    /* D3B1 85 6A    */ sta zMapCellRowPtr
    /* D3B3 A9 72    */ lda #>sMapCell
    /* D3B5 85 6B    */ sta zMapCellRowPtr+1

    /* D3B7 A0 00    */ ldy #0
    /* D3B9 B1 68    */ lda (zUnk68), Y

    /* D3BB 8D 76 76 */ sta sMapHeight
    /* D3BE 85 7B    */ sta zUnk7B
    /* D3C0 E6 7B    */ inc zUnk7B

    /* D3C2 C8       */ iny

    /* D3C3 B1 68    */ lda (zUnk68), Y
    /* D3C5 8D 77 76 */ sta sMapWidth

    /* D3C8 C8       */ iny

    /* D3C9 B1 68    */ lda (zUnk68), Y
    /* D3CB 85 63    */ sta zMapViewRow

    /* D3CD C8       */ iny

    /* D3CE B1 68    */ lda (zUnk68), Y
    /* D3D0 85 64    */ sta zMapViewColumn

    /* D3D2 C8       */ iny

    /* D3D3 20 F5 D3 */ jsr @inc_scr_ptr

@lop_y:
    /* D3D6 A0 00    */ ldy #0

@lop_x:
    /* D3D8 B1 68    */ lda (zUnk68), Y
    /* D3DA 91 6A    */ sta (zMapCellRowPtr), Y
    /* D3DC C8       */ iny
    /* D3DD CC 77 76 */ cpy sMapWidth
    /* D3E0 90 F6    */ bcc @lop_x

    /* D3E2 F0 F4    */ beq @lop_x

    /* D3E4 20 F5 D3 */ jsr @inc_scr_ptr

    /* D3E7 A0 20    */ ldy #$20
    /* D3E9 20 00 D4 */ jsr @inc_dst_ptr

    /* D3EC C6 7B    */ dec zUnk7B
    /* D3EE D0 E6    */ bne @lop_y

    /* D3F0 A5 08    */ lda zR08
    /* D3F2 4C A6 C9 */ jmp SwapBank

@inc_scr_ptr:
    /* D3F5 98       */ tya
    /* D3F6 18       */ clc
    /* D3F7 65 68    */ adc zUnk68
    /* D3F9 85 68    */ sta zUnk68
    /* D3FB 90 02    */ bcc +

    /* D3FD E6 69    */ inc zUnk68+1

+:
    /* D3FF 60       */ rts

@inc_dst_ptr:
    /* D400 98       */ tya
    /* D401 18       */ clc
    /* D402 65 6A    */ adc zMapCellRowPtr
    /* D404 85 6A    */ sta zMapCellRowPtr
    /* D406 90 02    */ bcc +

    /* D408 E6 6B    */ inc zMapCellRowPtr+1

+:
    /* D40A 60       */ rts

    /* D40B 84 0A    */ sty zR0A
    /* D40D 38       */ sec
    /* D40E A5 68    */ lda zUnk68
    /* D410 E5 0A    */ sbc zR0A
    /* D412 85 68    */ sta zUnk68
    /* D414 B0 02    */ bcs +

    /* D416 C6 69    */ dec zUnk68+1

+:
    /* D418 60       */ rts

; Purpose: Expand one tile scan row across two nametables in WRAM.
; Inputs: A = map row 0..29, zUnk13 = upper (0) or lower (1),
; zR04/05 = NT0 row address, bank $06 mapped. No flag inputs.
; Outputs: wMapTransferBuffer holds two [high, low, 32 tiles] records
; then zero. A=0, X=wMapTransferOffset=$44, Y=2*zUnk13+1 (byte).
; Side effects: Clears address bit 10 after setting it for record two.
; Sets zMapCellRowPtr, zUnk11=0, zUnk12=32, zR02/03=last tile pointer.
; N=V=0, Z=1, C=selector bit 7. Reads all 32 cells without clipping.
build_map_tile_row:

    /* D419 20 A0 D4 */ jsr GetMapRowIn6A

    /* D41C A9 00    */ lda #0
    /* D41E 85 12    */ sta zUnk12
    /* D420 8D 01 03 */ sta wMapTransferOffset

    ; nametable 0 : cells 0-15

    /* D423 20 44 D4 */ jsr append_map_ppu_address

    /* D426 20 57 D4 */ jsr append_map_half_row

    /* D429 A5 05    */ lda zR05
    /* D42B 09 04    */ ora #%00000100
    /* D42D 85 05    */ sta zR05

    ; nametable 1 : cells 16-31

    /* D42F 20 44 D4 */ jsr append_map_ppu_address

    /* D432 20 57 D4 */ jsr append_map_half_row

    /* D435 A5 05    */ lda zR05
    /* D437 29 FB    */ and #%11111011
    /* D439 85 05    */ sta zR05

    ; Trailing zero at $0346, excluded from the byte count.

    /* D43B AE 01 03 */ ldx wMapTransferOffset

    /* D43E A9 00    */ lda #0
    /* D440 9D 02 03 */ sta wMapTransferBuffer, X

    /* D443 60       */ rts

; Purpose: Append the PPU address high byte first to wMapTransferBuffer.
; Inputs: zR04/05 = little-endian destination, wMapTransferOffset = cursor.
; Outputs: A=low byte, X=updated cursor (+2), N/Z from X.
; Side effects: Two unchecked writes with byte cursor wrap. Preserves Y,
; C and V. No PPU access.
append_map_ppu_address:
    /* D444 AE 01 03 */ ldx wMapTransferOffset

    /* D447 A5 05    */ lda zR05
    /* D449 9D 02 03 */ sta wMapTransferBuffer, X

    /* D44C E8       */ inx

    /* D44D A5 04    */ lda zR04
    /* D44F 9D 02 03 */ sta wMapTransferBuffer, X

    /* D452 E8       */ inx

    /* D453 8E 01 03 */ stx wMapTransferOffset

    /* D456 60       */ rts

; Purpose: Append one nametable width of 32 tile IDs from 16 cells.
; Inputs: zMapCellRowPtr, zUnk12 = column, zUnk13 = tile row (0/1),
; wMapTransferOffset and bank $06 mapped. No flag inputs.
; Outputs: A=last right tile, X=new cursor (+32), Y=last pair offset+1.
; Side effects: Writes wMapTransferBuffer, advances column by 16 (both
; indices wrap at 256), leaves zUnk11=0 and zR02/03 at last metatile.
; N=V=0, Z=1, C=zUnk13 bit 7.
append_map_half_row:
    /* D457 A9 10    */ lda #16
    /* D459 85 11    */ sta zUnk11

@lop_cells:
    /* D45B A4 12    */ ldy zUnk12
    /* D45D B1 6A    */ lda (zMapCellRowPtr), Y

    /* D45F 20 69 D4 */ jsr append_metatile_tile_pair

    /* D462 E6 12    */ inc zUnk12

    /* D464 C6 11    */ dec zUnk11
    /* D466 D0 F3    */ bne @lop_cells

    /* D468 60       */ rts

; Purpose: Append two horizontal tile IDs from a bank $06 metatile.
; Inputs: A=cell ID, zUnk13=0 top or 1 bottom, wMapTransferOffset.
; Bank $06 must be mapped. No flag inputs.
; Outputs: zR02/03=record pointer, Y=(2*zUnk13+1) mod 256, A=right
; tile, X=updated cursor (+2). N/Z from X, C=zUnk13 bit 7, V=0.
; Side effects: Writes offsets Y-1 and Y to wMapTransferBuffer in order.
; Cursor wraps per byte. Unchecked selectors can read outside the record.
append_metatile_tile_pair:

    /* D469 20 84 D4 */ jsr get_metatile_pointer

    /* D46C AE 01 03 */ ldx wMapTransferOffset

    /* D46F A5 13    */ lda zUnk13
    /* D471 0A       */ asl A
    /* D472 A8       */ tay

    /* D473 B1 02    */ lda (zR02), Y
    /* D475 9D 02 03 */ sta wMapTransferBuffer, X

    /* D478 C8       */ iny
    /* D479 E8       */ inx

    /* D47A B1 02    */ lda (zR02), Y
    /* D47C 9D 02 03 */ sta wMapTransferBuffer, X

    /* D47F E8       */ inx

    /* D480 8E 01 03 */ stx wMapTransferOffset

    /* D483 60       */ rts

; Purpose: Compute the address of a four-byte MapMetatileTiles record.
; Inputs: A=unsigned cell ID. No flag inputs or bank requirement.
; Outputs: zR02/03=$8000+4*A ($8000..$83FC), A=high byte, N=1, Z=C=V=0.
; Side effects: Preserves X/Y. No bounds check or bank switch. Map bank
; $06 before dereferencing the pointer.
get_metatile_pointer:

    ; zR02 = A*4
    /* D484 85 02    */ sta zR02
    /* D486 A9 00    */ lda #0
    /* D488 85 03    */ sta zR02+1
    /* D48A 06 02    */ asl zR02
    /* D48C 26 03    */ rol zR02+1
    /* D48E 06 02    */ asl zR02
    /* D490 26 03    */ rol zR02+1

    ; zR02 = MapMetatileTiles + A*4
    /* D492 18       */ clc
    /* D493 A9 00    */ lda #<MapMetatileTiles
    /* D495 65 02    */ adc zR02
    /* D497 85 02    */ sta zR02
    /* D499 A9 80    */ lda #>MapMetatileTiles
    /* D49B 65 03    */ adc zR02+1
    /* D49D 85 03    */ sta zR02+1

    /* D49F 60       */ rts

GetMapRowIn6A:
    ; Input: A = Row number
    ; Output: zMapCellRowPtr = Row pointer

    /* D4A0 0A       */ asl A
    /* D4A1 A8       */ tay

    /* D4A2 B9 3D ED */ lda MapCellRows.w, Y
    /* D4A5 85 6A    */ sta zMapCellRowPtr
    /* D4A7 B9 3E ED */ lda MapCellRows.w+1, Y
    /* D4AA 85 6B    */ sta zMapCellRowPtr+1

    /* D4AC 60       */ rts

; Purpose: Service one tile record or, if none pending, both attribute records.
; Inputs: zMapTileRecordsLeft (0..2), zMapAttributesPending (nonzero requests
; both), wMapTransferBuffer and PPU shadows. No register or flag inputs.
; Outputs: Tile path decrements count before lookup, returns A=zPPUSCROLLV,
; Y=$22 then $44 for counts 2 then 1. Attribute path clears pending, A=0,
; Y=20. Both leave X=0. Idle returns A=0 with X/Y unchanged. N/Z from A.
; Side effects: Active paths set shared $1C/1D and write PPU via
; write_map_ppu_record. C/V preserved. Direct entries bypass pending tests.
service_map_transfers:
    /* D4AD A5 89    */ lda zMapTileRecordsLeft
    /* D4AF D0 05    */ bne @write_tile_record

    /* D4B1 A5 8A    */ lda zMapAttributesPending
    /* D4B3 D0 19    */ bne @write_attributes

    /* D4B5 60       */ rts

; Bank $06 also enters here directly. Count 0 underflows to $FF.
@write_tile_record:
    /* D4B6 A9 02    */ lda #<wMapTransferBuffer
    /* D4B8 85 1C    */ sta zUnk1C
    /* D4BA A9 03    */ lda #>wMapTransferBuffer
    /* D4BC 85 1D    */ sta zUnk1C+1

    /* D4BE C6 89    */ dec zMapTileRecordsLeft

    /* D4C0 A4 89    */ ldy zMapTileRecordsLeft
    /* D4C2 B9 CC D4 */ lda @MapTileRecordOffsets.w, Y

    /* D4C5 A8       */ tay

    /* D4C6 A2 20    */ ldx #$20
    /* D4C8 4C E7 D4 */ jmp write_map_ppu_record

    /* D4CB 60       */ rts

; Index by remaining count after DEC. Larger indices read beyond the table.
@MapTileRecordOffsets:
    /* D4CC ...      */ .db $20+2, $00

; Bank $06 also enters here directly with two 10-byte records.
@write_attributes:
    /* D4CE A9 02    */ lda #<wMapTransferBuffer
    /* D4D0 85 1C    */ sta zUnk1C
    /* D4D2 A9 03    */ lda #>wMapTransferBuffer
    /* D4D4 85 1D    */ sta zUnk1C+1

    /* D4D6 A0 00    */ ldy #0

    /* D4D8 A2 08    */ ldx #8
    /* D4DA 20 E7 D4 */ jsr write_map_ppu_record

    /* D4DD A2 08    */ ldx #8
    /* D4DF 20 E7 D4 */ jsr write_map_ppu_record

    /* D4E2 A9 00    */ lda #0
    /* D4E4 85 8A    */ sta zMapAttributesPending

    /* D4E6 60       */ rts

; Purpose: Stream one [PPU high, low, payload] record horizontally.
; Inputs: ($1C),Y = header, X = payload bytes (0 means 256), zPPUCTRL
; and scroll shadows. Requires safe PPU access. No flag inputs.
; Outputs: X=0, Y advances by 2+length modulo 256 without advancing the
; base pointer. A=zPPUSCROLLV, N/Z from A. Preserves C/V.
; Side effects: Read PPUSTATUS to reset latch, write PPUADDR, clear bit 2
; in PPUCTRL and its shadow, write PPUDATA. Tail-call ApplyPPUScroll
; for another status read and both scroll writes. No terminator check.
write_map_ppu_record:
    /* D4E7 AD 02 20 */ lda PPUSTATUS

    /* D4EA B1 1C    */ lda (zUnk1C), Y
    /* D4EC 8D 06 20 */ sta PPUADDR

    /* D4EF C8       */ iny

    /* D4F0 B1 1C    */ lda (zUnk1C), Y
    /* D4F2 8D 06 20 */ sta PPUADDR

    /* D4F5 C8       */ iny

    ; set ppu write increment to 1
    /* D4F6 A5 CD    */ lda zPPUCTRL
    /* D4F8 29 FB    */ and #$FB
    /* D4FA 8D 00 20 */ sta PPUCTRL
    /* D4FD 85 CD    */ sta zPPUCTRL

@lop:
    /* D4FF B1 1C    */ lda (zUnk1C), Y
    /* D501 8D 07 20 */ sta PPUDATA

    /* D504 C8       */ iny

    /* D505 CA       */ dex
    /* D506 D0 F7    */ bne @lop

    /* D508 4C 6A C3 */ jmp ApplyPPUScroll

; Purpose: Build two nametable attribute records from adjacent cell rows.
; Inputs: A=upper logical row (0..28 for two stored rows), zR04/05=left
; attribute address, bit 10 clear. No flag inputs needed for the data.
; Outputs: Two [high, low, 8 attributes] records and an uncounted zero
; at $0316. A=X=0, Y=wMapTransferOffset=20, Z=1, N=0.
; Side effects: Sets zMapCellRowPtr, reads offsets 0..63 without clipping.
; Leaves $12=32, $13=64, zR02=last attribute. Sets address bit 10 for
; record two then clears it. C from packing, V preserved. No PPU writes.
build_map_attribute_row:
    /* D50B 20 A0 D4 */ jsr GetMapRowIn6A

    /* D50E A9 00    */ lda #0
    /* D510 8D 01 03 */ sta wMapTransferOffset
    /* D513 85 12    */ sta zUnk12

    /* D515 A9 20    */ lda #$20
    /* D517 85 13    */ sta zUnk13

    /* D519 20 58 D5 */ jsr append_map_attribute_address

    /* D51C 20 3A D5 */ jsr append_map_attribute_half_row

    /* D51F A5 05    */ lda zR05
    /* D521 09 04    */ ora #%00000100
    /* D523 85 05    */ sta zR05

    /* D525 20 58 D5 */ jsr append_map_attribute_address

    /* D528 20 3A D5 */ jsr append_map_attribute_half_row

    /* D52B A5 05    */ lda zR05
    /* D52D 29 FB    */ and #%11111011
    /* D52F 85 05    */ sta zR05

    /* D531 AC 01 03 */ ldy wMapTransferOffset
    /* D534 A9 00    */ lda #0
    /* D536 99 02 03 */ sta wMapTransferBuffer, Y

    /* D539 60       */ rts

; Purpose: Pack 16 columns of two cell rows into eight attribute bytes.
; Inputs: zMapCellRowPtr, $12/$13 = upper/lower byte offsets, WRAM cursor.
; No flag or initial zR02 value needed for the packed data.
; Outputs: A=zR02=last byte, X=0, Y=new cursor (+8), N=0, Z=1.
; Each byte holds TL, TR, BL, BR in bits 1:0, 3:2, 5:4, 7:6 respectively.
; Side effects: Appends to wMapTransferBuffer, advances both offsets by 16.
; All cursors wrap at 256. C=penultimate attribute bit 7, V preserved.
append_map_attribute_half_row:
    /* D53A A2 08    */ ldx #8

@lop:
    /* D53C 20 6B D5 */ jsr pack_upper_cell_palette

    /* D53F 20 6B D5 */ jsr pack_upper_cell_palette

    /* D542 20 73 D5 */ jsr pack_lower_cell_palette

    /* D545 20 73 D5 */ jsr pack_lower_cell_palette

    /* D548 AC 01 03 */ ldy wMapTransferOffset
    /* D54B A5 02    */ lda zR02
    /* D54D 99 02 03 */ sta wMapTransferBuffer, Y

    /* D550 C8       */ iny

    /* D551 8C 01 03 */ sty wMapTransferOffset

    /* D554 CA       */ dex
    /* D555 D0 E5    */ bne @lop

    /* D557 60       */ rts

; Purpose: Append the high then low PPU address for an attribute record.
; Inputs: zR04/05 = little-endian address, wMapTransferOffset = cursor.
; Outputs: A=low byte, Y=new cursor (+2 modulo 256), N/Z from Y.
; Side effects: Two unchecked wMapTransferBuffer writes with byte cursor
; wrap. X, C and V preserved. No hardware access.
append_map_attribute_address:
    /* D558 AC 01 03 */ ldy wMapTransferOffset

    /* D55B A5 05    */ lda zR05
    /* D55D 99 02 03 */ sta wMapTransferBuffer, Y

    /* D560 C8       */ iny

    /* D561 A5 04    */ lda zR04
    /* D563 99 02 03 */ sta wMapTransferBuffer, Y

    /* D566 C8       */ iny

    /* D567 8C 01 03 */ sty wMapTransferOffset

    /* D56A 60       */ rts

; Purpose: Shift one upper-row palette into the attribute accumulator.
; Inputs: zMapCellRowPtr, $12=byte offset, zR02=partial attribute.
; Outputs: Y=cell ID, zR02=(old >> 2) | ((MapCellPalettes[Y] & 3) << 6).
; C=old bit 1. A holds old bit 0 in bit 7 and incoming C in bit 6.
; Side effects: Increments $12 modulo 256, setting N/Z. X/V preserved.
; No bounds checks. Incoming C does not affect the packed byte.
pack_upper_cell_palette:
    /* D56B A4 12    */ ldy zUnk12
    /* D56D 20 48 D6 */ jsr pack_map_palette_at_offset

    /* D570 E6 12    */ inc zUnk12
    /* D572 60       */ rts

; Purpose: Shift one lower-row palette into the attribute accumulator.
; Inputs: zMapCellRowPtr, $13=byte offset, zR02=partial attribute.
; Outputs: Y=cell ID, zR02=(old >> 2) | ((MapCellPalettes[Y] & 3) << 6).
; C=old bit 1. A holds old bit 0 in bit 7 and incoming C in bit 6.
; Side effects: Increments $13 modulo 256, setting N/Z. X/V preserved.
; No bounds checks. Incoming C does not affect the packed byte.
pack_lower_cell_palette:
    /* D573 A4 13    */ ldy zUnk13
    /* D575 20 48 D6 */ jsr pack_map_palette_at_offset

    /* D578 E6 13    */ inc zUnk13
    /* D57A 60       */ rts

; Purpose: Pair the last and first rows of a 15-cell-high window for
; two nametable attribute records via map_attribute_pair_tail.
; Inputs: wMapRenderRow=r (0..15 for 30 stored rows), zR04/05=left
; attribute address with bit 10 clear. No register or flag inputs.
; Outputs: zMapCellRowPtr=row r+14 (upper quadrants), zR06/07=row r
; (lower). Row addition and doubled pointer indices wrap at 8 bits.
; A=zR05 with address bit 10 cleared, N/Z from A, X=0, Y=cursor=20.
; Side effects: Writes two 10-byte records without a terminator or PPU
; access. $12=32, zR02=last byte, C=previous byte bit 7, V from r+14.
; No clipping. Caller $06:$AC59 branches on Z clear.
build_wrapped_map_attribute_row:
    /* D57B AD 00 03 */ lda wMapRenderRow
    /* D57E 20 A0 D4 */ jsr GetMapRowIn6A

    /* D581 A5 6A    */ lda zMapCellRowPtr
    /* D583 85 06    */ sta zR06
    /* D585 A5 6B    */ lda zMapCellRowPtr+1
    /* D587 85 07    */ sta zR06+1

    /* D589 AD 00 03 */ lda wMapRenderRow
    /* D58C 18       */ clc
    /* D58D 69 0E    */ adc #14
    /* D58F 20 A0 D4 */ jsr GetMapRowIn6A

    /* D592 4C E3 D5 */ jmp map_attribute_pair_tail

; Purpose: Build attributes for the bottom pair of a 15-row window.
; Inputs: wMapRenderRow=r (0..15 for stored rows), zR04/05=left
; attribute address with bit 10 clear. No register or flag inputs.
; Outputs: zMapCellRowPtr=upper row r+13, zR06/07=lower row r+14.
; A=final zR05, N/Z from A, X=0, Y=wMapTransferOffset=20, zUnk12=32.
; C=penultimate attribute bit 7, V from r+13. zR02=last attribute.
; Side effects: Row arithmetic and doubled indices wrap at 8 bits.
; No clipping. Jump to map_attribute_pair_tail
; for two WRAM records. Clears address bit 10. No PPU or SRAM writes.
build_bottom_pair_attributes:
    /* D595 AD 00 03 */ lda wMapRenderRow
    /* D598 18       */ clc
    /* D599 69 0E    */ adc #14
    /* D59B 20 A0 D4 */ jsr GetMapRowIn6A

    /* D59E A5 6A    */ lda zMapCellRowPtr
    /* D5A0 85 06    */ sta zR06
    /* D5A2 A5 6B    */ lda zMapCellRowPtr+1
    /* D5A4 85 07    */ sta zR06+1

    /* D5A6 AD 00 03 */ lda wMapRenderRow
    /* D5A9 18       */ clc
    /* D5AA 69 0D    */ adc #13
    /* D5AC 20 A0 D4 */ jsr GetMapRowIn6A

    /* D5AF 4C E3 D5 */ jmp map_attribute_pair_tail

; Purpose: Build attributes for the current and next rows.
; Inputs: wMapRenderRow=r (0..28 for stored rows), zR04/05=left
; attribute address with bit 10 clear. No register or flag inputs.
; Outputs: zMapCellRowPtr=upper row r, zR06/07=lower row r+1.
; A=final zR05, N/Z from A, X=0, Y=wMapTransferOffset=20, zUnk12=32.
; C=penultimate attribute bit 7, V from r+1. zR02=last attribute.
; Side effects: Row arithmetic and doubled indices wrap at 8 bits.
; No clipping. Jump to map_attribute_pair_tail
; for two WRAM records. Clears address bit 10. No PPU or SRAM writes.
build_current_next_row_attributes:
    /* D5B2 AD 00 03 */ lda wMapRenderRow
    /* D5B5 18       */ clc
    /* D5B6 69 01    */ adc #1
    /* D5B8 20 A0 D4 */ jsr GetMapRowIn6A

    /* D5BB A5 6A    */ lda zMapCellRowPtr
    /* D5BD 85 06    */ sta zR06
    /* D5BF A5 6B    */ lda zMapCellRowPtr+1
    /* D5C1 85 07    */ sta zR06+1

    /* D5C3 AD 00 03 */ lda wMapRenderRow
    /* D5C6 20 A0 D4 */ jsr GetMapRowIn6A

    /* D5C9 4C E3 D5 */ jmp map_attribute_pair_tail

; Purpose: Build attributes for the previous and current rows.
; Inputs: wMapRenderRow=r (1..29 for stored rows), zR04/05=left
; attribute address with bit 10 clear. No register or flag inputs.
; Outputs: zMapCellRowPtr=upper row r-1, zR06/07=lower row r.
; A=final zR05, N/Z from A, X=0, Y=wMapTransferOffset=20, zUnk12=32.
; C=penultimate attribute bit 7, V from r-1. zR02=last attribute.
; Side effects: Row arithmetic and doubled indices wrap at 8 bits.
; At r=0 the upper index becomes $FE. Fall through to map_attribute_pair_tail
; for two WRAM records. Clears address bit 10. No PPU or SRAM writes.
build_previous_current_row_attributes:
    /* D5CC AD 00 03 */ lda wMapRenderRow
    /* D5CF 20 A0 D4 */ jsr GetMapRowIn6A

    /* D5D2 A5 6A    */ lda zMapCellRowPtr
    /* D5D4 85 06    */ sta zR06
    /* D5D6 A5 6B    */ lda zMapCellRowPtr+1
    /* D5D8 85 07    */ sta zR06+1

    /* D5DA AD 00 03 */ lda wMapRenderRow
    /* D5DD 38       */ sec
    /* D5DE E9 01    */ sbc #1
    /* D5E0 20 A0 D4 */ jsr GetMapRowIn6A

; Shared tail for $D57B/$D595/$D5B2/$D5CC. Write columns 0..15 then
; 16..31 at the supplied address and address OR $0400. No terminator.
map_attribute_pair_tail:
    /* D5E3 A0 00    */ ldy #0
    /* D5E5 8C 01 03 */ sty wMapTransferOffset
    /* D5E8 84 12    */ sty zUnk12

    /* D5EA 20 35 D6 */ jsr append_paired_row_address

    /* D5ED 20 03 D6 */ jsr append_paired_row_attributes

    /* D5F0 A5 05    */ lda zR05
    /* D5F2 09 04    */ ora #$04
    /* D5F4 85 05    */ sta zR05

    /* D5F6 20 35 D6 */ jsr append_paired_row_address

    /* D5F9 20 03 D6 */ jsr append_paired_row_attributes

    /* D5FC A5 05    */ lda zR05
    /* D5FE 29 FB    */ and #$FB
    /* D600 85 05    */ sta zR05

    /* D602 60       */ rts

; Purpose: Append eight attribute bytes from two independently selected
; rows. Pack upper left/right then lower left/right, low bits first.
; Inputs: zMapCellRowPtr=upper, zR06/07=lower, zUnk12=column (0 or 16),
; wMapTransferOffset=cursor. No initial register, flag or zR02 required.
; Outputs: A=zR02=last byte, X=0, Y=new cursor (+8), zUnk12 advances 16.
; N=0, Z=1, C=bit 7 of the penultimate byte, V preserved.
; Side effects: Writes wMapTransferBuffer. Both indices wrap modulo 256.
; Reads 16 cells per row without clipping. No PPU or SRAM writes.
append_paired_row_attributes:
    /* D603 A2 08    */ ldx #8

@lop:
    /* D605 A4 12    */ ldy zUnk12
    /* D607 20 48 D6 */ jsr pack_map_palette_at_offset

    /* D60A A4 12    */ ldy zUnk12
    /* D60C C8       */ iny
    /* D60D 20 48 D6 */ jsr pack_map_palette_at_offset

    /* D610 A4 12    */ ldy zUnk12
    /* D612 B1 06    */ lda (zR06), Y
    /* D614 20 4A D6 */ jsr pack_map_palette_by_id

    /* D617 A4 12    */ ldy zUnk12
    /* D619 C8       */ iny
    /* D61A B1 06    */ lda (zR06), Y
    /* D61C 20 4A D6 */ jsr pack_map_palette_by_id

    /* D61F A4 12    */ ldy zUnk12
    /* D621 C8       */ iny
    /* D622 C8       */ iny
    /* D623 84 12    */ sty zUnk12

    /* D625 AC 01 03 */ ldy wMapTransferOffset

    /* D628 A5 02    */ lda zR02
    /* D62A 99 02 03 */ sta wMapTransferBuffer, Y

    /* D62D C8       */ iny

    /* D62E 8C 01 03 */ sty wMapTransferOffset

    /* D631 CA       */ dex
    /* D632 D0 D1    */ bne @lop

    /* D634 60       */ rts

; Purpose: Prefix a paired-row attribute payload with its PPU address.
; Inputs: zR04/05=little-endian address, wMapTransferOffset=byte cursor.
; Outputs: A=low byte, Y=new cursor (+2 modulo 256), N/Z from Y.
; Side effects: Writes high then low to wMapTransferBuffer, wrapping the
; cursor after each byte without checking capacity. Preserves X/C/V.
; No PPU access.
append_paired_row_address:
    /* D635 AC 01 03 */ ldy wMapTransferOffset

    /* D638 A5 05    */ lda zR05
    /* D63A 99 02 03 */ sta wMapTransferBuffer, Y

    /* D63D C8       */ iny

    /* D63E A5 04    */ lda zR04
    /* D640 99 02 03 */ sta wMapTransferBuffer, Y

    /* D643 C8       */ iny

    /* D644 8C 01 03 */ sty wMapTransferOffset

    /* D647 60       */ rts

; Purpose: Load a map cell and fall through to pack_map_palette_by_id.
; Inputs: zMapCellRowPtr plus unsigned Y byte offset, zR02 accumulator.
; Offsets 0..31 stay in one row. No row check. C affects returned A only.
; Outputs: Y=cell ID. Same A, zR02 and flags as direct entry below.
; Side effects: Reads the cell and palette, updates zR02. X/V preserved.
; No separate return. The shared RTS is at $D656.
pack_map_palette_at_offset:
    /* D648 B1 6A    */ lda (zMapCellRowPtr), Y

; Purpose: Insert one background palette into bits 7..6 of zR02.
; Inputs: A=cell ID, old=zR02. C affects returned A only. Direct entry
; skips the cell load. IDs >= $D0 index beyond MapCellPalettes.
; Outputs: Y=ID, zR02=(old >> 2) | ((MapCellPalettes[Y] & 3) << 6).
; A=(old bit 0 << 7) | (incoming C << 6), C=old bit 1, N/Z from zR02.
; Side effects: Replaces the accumulator byte. Preserves X/V. No PPU I/O.
pack_map_palette_by_id:
    /* D64A A8       */ tay
    /* D64B B9 BF F1 */ lda MapCellPalettes.w, Y

    /* D64E 29 03    */ and #$3

    /* D650 6A       */ ror A
    /* D651 66 02    */ ror zR02
    /* D653 6A       */ ror A
    /* D654 66 02    */ ror zR02

    /* D656 60       */ rts
