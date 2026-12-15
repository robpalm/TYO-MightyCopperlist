BuildShape:
    ; a1: Copper output, a3: horizontal positions, a4: palette, d2: raster line.
    ; d5 counts profile bytes; each packed dc.w supplies one start/end HPOS pair.
    ; Emit WAIT, COLOR00-on, WAIT, COLOR00-off for every interval on each scanline.
    ; Repeat each profile over 24 lines, advancing the palette and wrapping at zero.
  move.l     #24,d4
BuildShapeLine:
  move.b     d5,d0
  move.l     a3,a0
BuildShapeWaits:
    ; Copper WAIT encodes vertical and horizontal beam positions in its first word.
  move.b     d2,(a1)+
  move.b     (a0)+,(a1)+
  move.w     #$fffe,(a1)+
    ; COLOR00 takes the current row color until the end of this interval.
  move.w     #$180,(a1)+
  move.w     (a4),(a1)+
  move.b     d2,(a1)+
  move.b     (a0)+,(a1)+
  move.w     #$fffe,(a1)+
  move.w     #$180,(a1)+
  move.w     #0,(a1)+
  subi.b     #2,d0
  bne.w      BuildShapeWaits
    ; One palette word is shared by this line's intervals; wrap at the zero sentinel.
  adda.l     #2,a4
  cmpi.w     #0,(a4)
  bne.w      NextShapeLine
  move.l     #ColorTable,a4
NextShapeLine:
    ; Advance to the next physical scanline and repeat the same horizontal spans.
  addi.b     #1,d2
  subi.b     #1,d4
  bne.w      BuildShapeLine
  rts
WaitRaster:
    ; VHPOSR's high byte reports VPOS; wait for line $9E and one field phase.
  move.b     $dff006.l,d0
  cmp.b      #$9e,d0
  bne.w      WaitRaster
  btst       #0,$dff005.l
  bne.w      WaitRaster
  rts
DecreaseWaitY:
    ; Reverse the VPOS step in the first word of each Copper WAIT.
  subi.w     #$200,d0
  bra.w      StoreWaitWord
DecreaseWaitX:
    ; Reverse the HPOS step; bit 0 remains reserved for the WAIT instruction.
  subi.b     #2,d0
  bra.w      AdjustWaitY
ReverseWaitY:
    ; Start another 60-update vertical leg and reverse only the Y direction.
  move.w     #$3c,VerticalLegCounter.l
  bchg       #1,MotionDirection.l
  bra.w      CountFrameDelay
