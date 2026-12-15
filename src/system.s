ExitDemo:
    ; Disable interrupts before stopping DMA and restoring graphics.library state.
  move.l     $4.l,a6
  jsr        -120(a6)    ; Exec Disable
    ; DMACON clear bits 0, 1, and 7 to stop AUD0, AUD1, and the Copper.
  move.w     #$83,$dff096.l
  move.l     GraphicsBase.l,a0
  move.l     OldCopper.l,GFX_LOFLIST(a0)
    ; Restore Copper and sprite DMA after restoring the old list pointer.
  move.w     #$80a0,$dff096.l
  jsr        -126(a6)    ; Exec Enable
  jsr        -138(a6)    ; Exec Permit
    ; Let the system switch away from the demo list before freeing Chip RAM.
  move.l     GraphicsBase.l,a6
    ; Wait for two frame boundaries so no Copper fetch still uses our buffer.
  jsr        -270(a6)    ; graphics WaitTOF
  jsr        -270(a6)
    ; FreeMem sizes must match the earlier AllocMem requests.
  move.l     $4.l,a6
  move.l     #10000,d0
  move.l     CopperBuffer.l,a1
  jsr        -210(a6)
  move.l     #$3520,d0
  move.l     BitmapBuffer.l,a1
  jsr        -210(a6)
  move.l     #$a868,d0
  move.l     AudioBuffer.l,a1
  jsr        -210(a6)
  move.l     GraphicsBase.l,a1
  jsr        -414(a6)    ; Exec CloseLibrary
  movem.l    (sp)+,d0-d7/a0-a6
  moveq      #0,d0
  rts
    ; Failure paths fall through these labels to free successful allocations in reverse order.
FailBitmapAllocation:
  move.l     #$a868,d0
  move.l     AudioBuffer.l,a1
  jsr        -210(a6)
FailAudioAllocation:
  move.l     #10000,d0
  move.l     CopperBuffer.l,a1
  jsr        -210(a6)
FailCopperAllocation:
  move.l     GraphicsBase.l,a1
  jsr        -414(a6)    ; Exec CloseLibrary
FailWithoutGraphics:
  movem.l    (sp)+,d0-d7/a0-a6
  moveq      #20,d0
  rts
