Start:
    ; Save caller state before using registers and taking over the display.
  movem.l    d0-d7/a0-a6,-(sp)

    ; ExecBase is at address 4; OpenLibrary returns the graphics.library base.
  move.l     $4.l,a6
  lea        GraphicsName(pc),a1
  moveq      #0,d0
  jsr        -552(a6)    ; Exec OpenLibrary
  tst.l      d0
  beq.w      FailWithoutGraphics
  move.l     d0,GraphicsBase.l

    ; Custom-chip DMA reads these buffers directly, so they need Chip RAM.
    ; MEMF_CLEAR also leaves any uncopied bitmap bytes safely zeroed.
  move.l     #10000,d0
  move.l     #$10002,d1
  jsr        -198(a6)
  tst.l      d0
  beq.w      FailCopperAllocation
  move.l     d0,CopperBuffer.l
  move.l     #$a868,d0
  move.l     #$10002,d1
  jsr        -198(a6)
  tst.l      d0
  beq.w      FailAudioAllocation
  move.l     d0,AudioBuffer.l
  move.l     #$3520,d0
  move.l     #$10002,d1
  jsr        -198(a6)
  tst.l      d0
  beq.w      FailBitmapAllocation
  move.l     d0,BitmapBuffer.l

    ; Copy $33E0 bytes; the rest of the larger cleared bitmap allocation stays zeroed.
  move.l     #BitmapData,a0
  move.l     BitmapBuffer.l,a1
  move.w     #$33e0,d0

CopyBitmapLoop:
  move.b     (a0)+,(a1)+
  subi.w     #1,d0
  bne.w      CopyBitmapLoop

    ; Copy the Paula source header and sample; DMA starts four bytes past it.
  move.l     #AudioData,a0
  move.l     AudioBuffer.l,a1
  move.w     #$a866,d0

CopyAudioLoop:
  move.b     (a0)+,(a1)+
  subi.w     #1,d0
  bne.w      CopyAudioLoop
    ; Paula channels 0 and 1 play the same signed 8-bit sample for centered stereo.
    ; AUDxLC points past the 4-byte header; length is in words, period sets pitch.
    ; Period $166 gives about 9.9 kHz on PAL; volume $40 is Paula's maximum.
  move.l     AudioBuffer.l,a0
  adda.l     #4,a0
  move.l     a0,$dff0a0.l
  move.w     #$5430,$dff0a4.l
  move.w     #$166,$dff0a6.l
  move.w     #$40,$dff0a8.l
  move.l     a0,$dff0b0.l
  move.w     #$5430,$dff0b4.l
  move.w     #$166,$dff0b6.l
  move.w     #$40,$dff0b8.l
  move.l     $4.l,a6
    ; Forbid task switching while this demo owns and reconfigures the display.
  jsr        -132(a6)    ; Exec Forbid
    ; COLOR01 is initialized before the Copper starts changing COLOR00.
  move.w     #$5f5,$dff182.l
  move.l     CopperBuffer.l,a1
  move.l     a1,AnimatedCopperStart.l
    ; Skip the fixed display setup, bitplane pointers, and initial COLOR00 MOVE.
  addi.l     #$34,AnimatedCopperStart.l
    ; Copper MOVE pairs configure BPLCON0/1/2, BPL1MOD and the display windows.
    ; DDFSTRT/STOP select the DMA fetch window; DIWSTRT/STOP select visible bounds.
  move.l     #$01002200,(a1)+
  move.l     #$01080000,(a1)+
  move.l     #$01020000,(a1)+
  move.l     #$01040024,(a1)+
  move.l     #$00920038,(a1)+
  move.l     #$009400d0,(a1)+
  move.l     #$008e6981,(a1)+
  move.l     #$009014c1,(a1)+
    ; BPL1PTH/PTL are $E0/$E2 and BPL2PTH/PTL are $E4/$E6.
    ; Each Copper MOVE writes register then value; SWAP emits pointer high/low words.
    ; The two bitplanes are separated by $1A90 bytes.
  move.w     #$e0,(a1)+
  move.l     BitmapBuffer.l,d0
  swap       d0
  move.w     d0,(a1)+
  swap       d0
  move.w     #$e2,(a1)+
  move.w     d0,(a1)+
  move.w     #$e4,(a1)+
  move.l     BitmapBuffer.l,d0
  addi.l     #$1a90,d0
  swap       d0
  move.w     d0,(a1)+
  swap       d0
  move.w     #$e6,(a1)+
  move.w     d0,(a1)+
    ; Copper WAIT vertical position starts at line $25; profiles add 4 bands of 24 lines.
  move.l     #$25,d2
  move.l     #ColorTable,a4
    ; Initialize COLOR00, then append the four raster-position profiles.
  move.l     #$01800000,(a1)+
  clr.l      d5
  move.b     #8,d5
  lea        RasterProfileA.l,a3
  jsr        BuildShape.l
  move.b     #8,d5
  lea        RasterProfileB.l,a3
  jsr        BuildShape.l
  move.b     #8,d5
  lea        RasterProfileC.l,a3
  jsr        BuildShape.l
  move.b     #6,d5
  lea        RasterProfileD.l,a3
  jsr        BuildShape.l
    ; Reset COLOR02/COLOR03, then terminate the Copper list with $FFFF,$FFFE.
  move.l     #$01840000,(a1)+
  move.l     #$01860000,(a1)+
  move.l     #$fffffffe,(a1)
    ; Prevent the vertical-blank interrupt from reading a half-written pointer.
  jsr        -120(a6)    ; Exec Disable
  move.l     GraphicsBase.l,a0
  move.l     GFX_LOFLIST(a0),OldCopper.l
    ; Stop Copper DMA while replacing graphics.library's active long-frame list.
  move.w     #$a0,$dff096.l
  move.l     CopperBuffer.l,GFX_LOFLIST(a0)
    ; Enable Copper and Paula DMA channels 0/1 after installing the list.
  move.w     #$8083,$dff096.l
  jsr        -126(a6)    ; Exec Enable
  move.w     #$3c,VerticalLegCounter.l
  move.l     #ColorTable,ColorPointer.l
    ; d2 now counts frames to the next X reversal: 16 initially, 20 on each subsequent leg.
  move.b     #$10,d2
  bra.w      AnimateFrame
AlternateFrameDelay:
  move.b     #$14,d2
AnimateFrame:
    ; Wait for the chosen raster line, then update all 720 Copper WAIT words.
    ; Bit 0 of MotionDirection selects X direction; bit 1 selects Y direction.
    ; Each WAIT is followed by a 4-byte MOVE, making an 8-byte animation step.
    ; The WAIT's first word contains VPOS and HPOS.
  move.w     WaitCount.l,d1
  move.l     AnimatedCopperStart.l,a0
  jsr        WaitRaster.l
AnimateWaitLoop:
  move.w     (a0),d0
    ; HPOS is the low byte; move by two so the WAIT instruction bit stays set.
  btst       #0,MotionDirection.l
  bne.w      DecreaseWaitX
  addi.b     #2,d0
AdjustWaitY:
    ; VPOS is the high byte, so adding $200 advances two scanlines.
  btst       #1,MotionDirection.l
  bne.w      DecreaseWaitY
  addi.w     #$200,d0
StoreWaitWord:
  move.w     d0,(a0)
    ; Skip this WAIT and its COLOR00 MOVE to reach the next WAIT instruction.
  adda.l     #8,a0
  subi.w     #1,d1
  bne.w      AnimateWaitLoop
  move.l     ColorPointer.l,a1
    ; Animate COLOR01 once per frame; the Copper independently animates COLOR00.
  move.w     (a1),$dff182.l
  adda.l     #2,a1
  subi.w     #1,ColorCounter.l
  bne.w      StoreColorPointer
    ; Wrap the COLOR01 palette pointer after 30 frame updates.
  move.w     #$1e,ColorCounter.l
  move.l     #ColorTable,a1
StoreColorPointer:
  move.l     a1,ColorPointer.l
    ; Reverse Y after 60 updates; X direction changes after each delay interval.
  subi.w     #1,VerticalLegCounter.l
  beq.w      ReverseWaitY
CountFrameDelay:
  subi.w     #1,d2
  bne.w      AnimateFrame
    ; CIA-A's left mouse button is active low: pressed means exit.
  btst       #6,$bfe001.l
  beq.w      ExitDemo
    ; Reverse the horizontal leg after its frame-delay counter expires.
  bchg       #0,MotionDirection.l
  bra.w      AlternateFrameDelay
