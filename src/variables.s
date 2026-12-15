; CPU-side pointers and animation state; Copper DMA reads CopperBuffer in Chip RAM.
GraphicsBase:
  dc.l       0
GraphicsName:
  dc.b       "graphics.library",0
  even
AudioBuffer:
  dc.b       $00,$00,$00,$00
; Points at the first animated WAIT instruction, after the fixed Copper setup.
AnimatedCopperStart:
  dc.b       $00,$00,$00,$00,$00,$00,$00,$00
BitmapBuffer:
  dc.b       $00,$00,$00,$00
OldCopper:
  dc.b       $00,$00,$00,$00
CopperBuffer:
  dc.b       $00,$00,$00,$00
; Bit 0 selects horizontal motion; bit 1 selects vertical motion.
MotionDirection:
  dc.b       $00,$00
; Frames remaining before the vertical direction toggles.
VerticalLegCounter:
  dc.b       $00,$00
ColorPointer:
  dc.b       $00,$00,$00,$00
; Frames remaining before the COLOR01 palette pointer wraps to its first entry.
ColorCounter:
  dc.b       $00,$1e
; Number of eight-byte WAIT/MOVE blocks; each WAIT position is adjusted per frame.
WaitCount:
  dc.b       $02,$d0
