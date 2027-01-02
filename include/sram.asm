
    sBlueUnits   = $6A90 ; dat[081F]
    sRedUnits    = $7078 ; dat[0237]
    sMapCell     = $72AF ; map data
    sSavedMapViewRow    = $766F ; Saved at $06:$8532, restored at $87EF.
    sSavedMapViewColumn = $7670 ; Saved at $06:$8537, restored at $87F4.
    sMapNum      = $7674 ; map number
    sTurnNumber  = $7675 ; turn number
    sMapHeight   = $7676 ; map y size
    sMapWidth    = $7677 ; map x size
    sUnk767A     = $767A
    sUnk767F     = $767F
    sUnk7681     = $7681 ; Start of the $6D-byte clear at $06:$8480.
    sUnk76ED     = $76ED ; orred to class of unit then written to map
    sUnitBuf     = $76F4 ; unit load buf
    sUnitBuf2                 = $7715 ; second unit buffer, selected for slot 0 if $76ED is nonzero

    sMapMovement = $7730

    ; ???
    sUnk7730     = $7730 ; BF bytes

    ; Step 6 roster aliases within shared $7730 storage (PRG $06:$8A92).
    sRosterPids   = $7731 ; Compacted PID list indexed by page start plus row.
    sRosterCount  = $776C ; Number of PIDs copied to $7731 onward.
    sRosterLimit  = $776D ; Phase 1 map limit. Reused as row index at $8B20.
    sRosterCursorRow = $776F ; Visible row 0..7, separate from page start $7730.
    sRosterStatus = $7770 ; Unit +$12 bytes in roster order.

    ; ???
    sTextStreamSlot     = $77F0 ; Stream pointer slot 0/1.
    sTextEntryId     = $77F1 ; Unsigned entry in selected text pointer table.
    sTextSourceBank     = $77F2 ; Source PRG bank, zero keeps current mapping.
    sTextBankTable     = $77F4 ; Source bank in high nibble, table index in low nibble.
    sUnk77F7     = $77F7
    sTextPtrLo     = $7812 ; Two stream pointer low bytes.
    sTextPtrHi     = $7814 ; Two stream pointer high bytes.
    sTextStreamByte     = $7934 ; Last byte fetched by read_banked_text_byte.

    sMapData2    = $7AF0
