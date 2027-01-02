
    .ramsection "ZP" slot "RAM" orga $0000

    zR00            db ; 0000
    zR01            db ; 0001
    zR02            db ; 0002
    zR03            db ; 0003
    zR04            db ; 0004
    zR05            db ; 0005
    zR06            db ; 0006
    zR07            db ; 0007
    zR08            db ; 0008
    zR09            db ; 0009
    zR0A            db ; 000A
    zR0B            db ; 000B
    zSwitchPtr      dw ; 000C
    zSwitchX        db ; 000E
    zSwitchY        db ; 000F
    zUnk10          db ; 0010
    zUnk11          db ; 0011
    zUnk12          db ; 0012
    zUnk13          db ; 0013
    zInputNew       db ; 0014
    .               db ; 0015
    zInputHeld      db ; 0016
    .               db ; 0017
    zInputRepeat    db ; 0018
    .               db ; 0019
    zInputRepeatCnt db ; 001A
    .               db ; 001B
    zUnk1C          db ; 001C
    zUnk1D          db ; 001D
    zUnk1E          db ; 001E
    zUnk1F          db ; 001F
    zFrameEnded     db ; 0020
    zTransferEnable db ; 0021
    zPpuScriptRequest db ; 0022 ; 0 idle, $01-$7F bank script, $80-$FF RAM script
    zSceneDispatchEnabled          db ; 0023 Zero selects gameplay, nonzero selects the scene table.
    zGameplayStep          db ; 0024 Bank $06:$8400 step index.
    zSceneId          db ; 0025 Scene table index when scene dispatch is enabled.
    zUnk26          db ; 0026
    .               db ; 0027
    .               db ; 0028
    zBank29         db ; 0029
    .               db ; 002A
    .               db ; 002B
    zTimerDivider   db ; 002C ; reload 9 on underflow
    zFrameTimerA    db ; 002D
    zFrameTimerB    db ; 002E
    zSlowTimer      db ; 002F ; decremented every ten timer ticks
    zUnk30          db ; 0030
    zRngA           db ; 0031
    zRngB           db ; 0032
    .               db ; 0033
    zSpriteY        db ; 0034 ; some sprite y offset
    zSpriteX        db ; 0035 ; some sprite x offset
    zSpriteNum      db ; 0036
    zSpriteIt       db ; 0037
    zSpriteAttrOr          db ; 0038 OR into sprite attributes before masking.
    zSpriteAttrOverride          db ; 0039 OR after masking in PutSprite.
    zSpriteAttrClearMask          db ; 003A Bits cleared by PutSprite before override.
    zSpriteMirror          db ; 003B Nonzero mirrors X offsets and toggles horizontal flip.
    zSpriteGroup    db ; 003C
    zUnk3D          db ; 003D ; sprite write counter?
    zUnk3E          dw ; 003E
    zUnk40          dw ; 0040
    zUnk42          db ; 0042
    zUnk43          db ; 0043 ; scratch for sprite write?
    zFarFuncNum     db ; 0044
    zFarFuncPtr     dw ; 0045
    .               db ; 0047
    zDivLeft        dw ; 0048
    zDivRight       db ; 004A
    zDivResult      db ; 004B
    .               db ; 004C
    .               db ; 004D
    .               db ; 004E
    .               db ; 004F
    .               db ; 0050
    zBank51         db ; 0051
    zChrBankOrMask  db ; 0052 OR into each MMC4 CHR bank on swap
    .               db ; 0053
    zUnk54          db ; 0054
    .               db ; 0055
    .               db ; 0056
    zUnk57          db ; 0057
    zUnk58          db ; 0058
    zChr59          db ; 0059
    zChr5A          db ; 005A
    zChr5B          db ; 005B
    zChr5C          db ; 005C
    zHiChrOverrideOn db ; 005D ; nonzero writes the override pair every NMI
    zHiChrOverrideA  db ; 005E ; raw MMC4CHRHI1 value
    zHiChrOverrideB  db ; 005F ; raw MMC4CHRHI2 value
    zUnk60          db ; 0060
    zUnk61          db ; 0061
    zUnk62          db ; 0062
    zMapViewRow          db ; 0063 Top logical map row in cells.
    zMapViewColumn          db ; 0064 Left logical map column in cells.
    zUnk65          dw ; 0065
    zUnk67          db ; 0067
    zUnk68          dw ; 0068 ; map src ptr?
    zMapCellRowPtr  dw ; 006A ; map cell row in SRAM, stride 32
    zMapMovementRow dw ; 006C
    zUnk6E          dw ; 006E
    zUnk70          db ; 0070
    zUnk71          db ; 0072
    zUnitPtr72      dw ; 0072 ; bank 8 : unit deployment ptr (lo)
    zUnitLoadDst    dw ; 0074
    zUnitLoadSrc    dw ; 0076 ; also the bank $0A text stream pointer
    zUnk78          dw ; 0078
    zUnk7A          db ; 007A
    zUnk7B          db ; 007B ; y counter?

    .ends

    zUnk84       = $0084
    zMapScrollDirection = $0087 ; Right/down/left/up masks 1/4/2/8 during step 5.
    zMapScrollRemaining = $0088 ; Pixels left in the current 16-pixel move.

    zMapTileRecordsLeft    = $0089 ; 2 then 1 selects the first then second tile record
    zMapAttributesPending = $008A ; any nonzero value schedules both attribute records
    zUnk8B       = $008B
    zSpriteBlinkPhase = $008C ; $89EF toggles bit 0, $AA10 draws on nonzero.
    zMapPointRow    = $008E ; View row + 8 at $06:$85AB, also used for unit Y.
    zMapPointColumn = $008F ; View column + 8 at $06:$85A4, also used for unit X.

    zChrAnimPaused   = $0097 ; nonzero freezes the high CHR animation
    zChrAnimTimer    = $0098 ; remaining unpaused NMIs before the next step
    zChrAnimFrame    = $0099 ; index into the four bank and duration entries
    zMapPointSprite  = $009A ; Sprite selector read at $06:$AA19 when $8C != 0.

    zUnk9B       = $009B ; some map row ptr
    zUnitPtrRed  = $009D ; some unit ptr
    zUnitPtrBlue = $009F ; some unit ptr

    zUnkA1       = $00A1 ; some tmp?
    zUnkA2       = $00A2 ; some tmp?
    zUnkA3       = $00A3 ; some tmp?
    zUnkA4       = $00A4 ; some tmp?
    zUnkA5       = $00A5
    zUnkA6       = $00A6
    zUnkA7       = $00A7
    zUnkA8       = $00A8 ; some unit strength?
    zUnkA9       = $00A9
    zUnkAA       = $00AA
    zUnkAB       = $00AB
    zUnkAC       = $00AC
    zUnkAD       = $00AD
    zUnkAE       = $00AE
    zUnkAF       = $00AF
    zUnkB0       = $00B0
    zUnkB1       = $00B1 ; some unit defense
    zUnkB2       = $00B2 ; some map y
    zUnkB3       = $00B3 ; some map x

    zUnkB5       = $00B5 ; some unit strength

    zUnkB7       = $00B7
    zMapFloodAction = $00B8
    zUnkB9       = $00B9 ; best target some damage value?
    zUnkBA       = $00BA ; some damage value?
    zUnkBB       = $00BB ; some damage value
    zUnkBC       = $00BC ; best target priority?
    zUnkBD       = $00BD ; working target priority?
    zMapFloodRingNum = $00BE
    zMapFloodRingCount = $00BF
    zUnkC0       = $00C0 ; some map x
    zUnkC1       = $00C1 ; some map y
    zUnkC2       = $00C2 ; some map x
    zUnkC3       = $00C3 ; some map y
    zUnkC4       = $00C4

    zUnkC6       = $00C6 ; some map y?
    zUnkC7       = $00C7 ; some map x?
    zMirrorC8    = $00C8

    zPPUSCROLLV  = $00CA
    zPPUSCROLLH  = $00CB
    zPPUMASK     = $00CC
    zPPUCTRL     = $00CD

    zNmiSpriteZeroCheck = $00D0 ; $05:$8171 enables the NMI check during battle work.

    wOamBuf    = $0200 ; 0100

    wMapRenderRow      = $0300 ; logical cell row, zero based
    wMapTransferOffset = $0301 ; byte cursor, overlaps wFightResolved
    wMapTransferBuffer = $0302 ; map staging, overlaps battle state

    wFightResolved            = $0301 ; nonzero skips resolution, shared with map counter
    wFightFirstSlot           = $0302 ; first acting slot (0 or 1), shared with map storage
    wFightSkipExchangeCount   = $0303 ; item effects increment this to bypass the strike exchange
    wFightPid   = $0304
    wFightSlot1Pid            = $0305 ; second PID byte, also wFightPid+1
    wFightJid  = $0306 ; battle unit classes?
    wFightLevel   = $0308
    wFightStartHp = $030A ; battle unit cur hps?
    wFightMaxHp   = $030C ; battle unit max hps?
    wFightExp   = $030E
    wFightExpGained   = $030F
    wUnk0310   = $0310 ; battle terrain avoidance pair or tile rectangle header and payload
    wFightStrength = $0312 ; battle unit attacks?
    wFightSkill   = $0314 ; battle unit skills?
    wFightWeaponLevel         = $0316 ; two slots, Unit.wlv (+$09)
    wFightSpeed = $0318 ; battle unit speeds?
    wFightLuck   = $031A ; battle unit lucks?
    wFightDefense   = $031C ; battle unit defenses?
    wFightRanged              = $031E ; two slot bytes, either nonzero selects ranged checks
    wFightIid  = $0320 ; Item ids?
    wFightSpriteId            = $0322 ; two slot sprite IDs used by bank $05 at $96D9
    wFightSlot0Uses           = $0324 ; remaining uses, bit 7 inhibits decrement
    wFightSlot1Uses           = $0325 ; slot 1 uses, modified by effects $08 and $0D
    wFightResistance = $0326 ; battle unit reses?
    wUnk0328   = $0328
    wFightLevelAfter   = $0329
    wFightMaxHpAfter          = $032A ; slot 0 result, Unit.hp_max (+$04)
    wFightExpAfter = $032B
    wFightStrengthAfter       = $032C ; slot 0 result, Unit.str (+$07)
    wFightSkillAfter          = $032D ; slot 0 result, Unit.skl (+$08)
    wFightWeaponLevelAfter    = $032E ; slot 0 result, Unit.wlv (+$09)
    wFightSpeedAfter          = $032F ; slot 0 result, Unit.spd (+$0A)
    wFightLuckAfter           = $0330 ; slot 0 result, Unit.lck (+$0B)
    wFightDefenseAfter        = $0331 ; slot 0 result, Unit.def (+$0C)

    wFightCurrentHp     = $0334 ; battle unit new hps??
    wFightFirstRoundHp        = $0336 ; 2 bytes indexed by target, HP before follow-up
    wFightAttackSpeed   = $0338 ; battle unit attack speed?
    wFightAttackHit     = $033A
    wFightAttackDamage  = $033C ; battle unit attack?
    wFightAttackDefense = $033E ; battle unit defense?
    wFightAttackCrit    = $0340 ; battle unit attack crit?
    wFightAttackDodge   = $0342
    wFightHitsFirst     = $0344
    wFightHitsSecond    = $0346
    wFightFollowUp            = $0348 ; 0 = none, 1 = slot 0, 2 = slot 1
    wFightMight         = $0349 ; battle unit weapon might?
    wFightCritsFirst    = $034B
    wFightCritsSecond   = $034D

    wFightStrikeBlocked       = $034F ; two slot bytes, nonzero skips the strike
    wFightSlot1StrikeBlocked  = $0350 ; alias for wFightStrikeBlocked+1
    wFightFirstDamageTaken    = $0351 ; two target slots, damage on first hit phase
    wFightLastDamageTaken     = $0353 ; two target slots, last hit damage before HP clamp
    wFightDevilRecoil         = $0355 ; nonzero redirects slot 0's first strike to self
    wFightDevilDamage         = $0356 ; self damage when recoil is active
    wFightHpAfterRecoil       = $0357 ; slot 0 HP after devil recoil
    wFightUsesDepleted        = $0358 ; set when slot 0 uses reach zero, blocks its follow-up
    wUnk0359   = $0359
    wUnk035A   = $035A

    wFightPossibleStatGain   = $035E
    wFightTmpA = $035F
    wFightTmpB = $0360

    wFightStrikeDamage        = $0367 ; damage byte after critical adjustment

    wUnk0373_2 = $0373
    wUnk0374_2 = $0374

    wUnk0371   = $0371
    wUnk0372   = $0372
    wUnk0373   = $0373
    wFightCurrentBattlerId = $0374

    wUnk0389   = $0389 ; 3 bytes
    wUnk038C   = $038C ; 3 bytes
    wUnk038F   = $038F ; 3 bytes
    wUnk0392   = $0392 ; 3 bytes
    wUnk0395   = $0395 ; 3 bytes
    wSlotSpriteId   = $0398 ; Three base sprite IDs or transfer indices.
    wSpritePixelX = $039B ; three sprite slots, indexed by X
    wSpritePixelY = $039E ; three sprite slots, indexed by X
    wSlotMirror   = $03A1 ; Three mirror bytes. Slot 1 toggles bit 0.
    wSlotAttrOr   = $03A4 ; Three pre-mask sprite attribute bytes.
    wSlotRenderEnabled   = $03A7 ; Three nonzero render requests. Transfer path clears on queue.
    wSlotUseTransfer   = $03AA ; Three flags. Nonzero selects nametable transfer.
    wUnk03AD   = $03AD ; 3 bytes
    wUnk03B0   = $03B0 ; 3 bytes
    wUnk03B3   = $03B3 ; 3 bytes
    wUnk03B6   = $03B6 ; 3 bytes
    wUnk03B9   = $03B9 ; 3 bytes
    wUnk03BC   = $03BC ; 3 bytes

    wUnk03C2   = $03C2
    wUnk03C3   = $03C3

    wSlot0ExtraSpriteIds   = $03D2 ; Four IDs, bit 7 skips an entry.
    wSlot1ExtraSpriteIds   = $03D6 ; Four IDs, bit 7 skips an entry.
    wExtraSpriteWriteIndex   = $03DA ; Two extra ID list cursors.

    wSavedSlotGroup   = $03DC ; Original group before bank-local adjustment.

    wMarkedTileRows   = $03E1 ; Two 30-byte rows, base then upper marks, padded with $FF.

    wUnk0425   = $0425
    wUnk0426   = $0426 ; 6 bytes
    wUnk042C   = $042C ; 6 bytes
    wUnk0432   = $0432 ; 6 bytes
    wUnk0438   = $0438 ; 6 bytes

    wUnk0474   = $0474

    wFightItemEffectFailed    = $0477 ; set on rejected effects $08/$0D

    wFightExpHitCount         = $0479 ; slot 0 hits on the damage EXP path, zero if no HP lost
    wSpriteZeroMarkerEnabled   = $047A ; Nonzero stages sprite zero in shadow OAM.
    wSpriteZeroChrSwitchEnabled = $047B ; Gate the hit wait and CHR zero writes in NMI and PRG 5.

    wFightRemoveItem          = $047E ; nonzero requests removal of depleted item in bank $06

    wFightStarsphereCount     = $0482 ; Starspheres found in four inventory slots
    wFightForceCrit           = $0483 ; nonzero forces both slot 0 crit flags
    wSlotChrLo1   = $0484 ; Three values for MMC4CHRLO1.

    wSlotSpriteGroup   = $0487 ; Three sprite groups, temporarily bank-local.

    wFightXaneExpBlocked      = $048A ; set when Xane is not a Commando at the EXP check

    wPpuScriptBuffer = $04D8 ; RAM script selected by bit 7 of zPpuScriptRequest

    wUnk0500   = $0500 ; some x
    wUnk0501   = $0501 ; some y
    wScrollDirectionIndex = $0504 ; Step 5 only. Shared scratch outside the pan.

    wUnk050D   = $050D

    wUnk0520   = $0520 ; array

    wUnk052E   = $052E ; array (5)
    wUnk0533   = $0533 ; array (5), some jids?

    wUnk0538   = $0538 ; some unit x
    wUnk0539   = $0539 ; some unit y
    wUnk053A   = $053A

    wUnk053D   = $053D

    wUnk053F   = $053F

    wUnk0542   = $0542
    wUnk0543   = $0543
    wUnk0544   = $0544
    wUnk0545   = $0545

    wUnk0548   = $0548

    wUnk0550   = $0550 ; array[100]

    wUnk05C0   = $05C0 ; best target x
    wUnk05C1   = $05C1 ; best target y
    wUnk05C2   = $05C2 ; best target something
    wUnk05C3   = $05C3

    wUnk05C4   = $05C4

    wUnk05C6   = $05C6 ; a bank number (-1 for nothing)
    wUnk05C7   = $05C7 ; a bank number
    wUnk05C8   = $05C8 ; a sprite group

    wWindowState   = $05CC ; Pending window operation, zero idle.
    wWindowTargetDepth   = $05CD ; One-based target window depth.
    wWindowDepth   = $05CE ; Current window stack depth, normally 0..5.

    wWindowRestoreIndex   = $05D3 ; One-based restore request, zero when finished.
    wWindowRowsProcessed   = $05D4 ; Row progress during window drawing or restoration.

    wUnk05DB   = $05DB

    wWindowOperation   = $05DE ; Bank $0B operation selector, table at $9257.
    wFightRoundCounter        = $05DF ; 0 normal, 1..5 seen on the repeated-round path

    wWindowItemCheckPending = $05E2 ; Nonzero gates item scan at $0B:$871C.
    wUnitInfoIndex = $05E4 ; PID-derived index at $0A:$8744, $FF skips drawing.
    wWindowLayout   = $05E8 ; Bank $0B layout selector, table at $8006.

    wUnk05EA   = $05EA
    wBattleSceneState = $05ED ; Nonzero gates OAM clear and blink at $8957.
    wUnitRestoreStep = $05EE ; $0B:$9F16 selector during gameplay step 2. Reused elsewhere.

    wInputDelayCnt = $05F1
    wInputRaw = $05F2

    wUnk05F4   = $05F4

    ; PRG $0E:$8000 consumes and clears the ten request bytes at $06F0-$06F9.
    wAudioRequest0   = $06F0
    wAudioRequest1   = $06F1
    wAudioRequest2   = $06F2
    wAudioRequest3   = $06F3
    wAudioRequest4   = $06F4
    wAudioRequest5   = $06F5
    wAudioRequest6   = $06F6
    wAudioRequest7   = $06F7
    wAudioRequest8   = $06F8
    wAudioRequest9   = $06F9

    wUnk0700   = $0700 ; shared transfer workspace. Attribute rectangle header, payload at +1

    wTransferCnt   = $0780
    wTransferScr   = $0781 ; array
