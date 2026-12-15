; Packed WAIT start/end H positions; BuildShape consumes each word as two bytes.
RasterProfileA:
  dc.w       $4165,$717d,$8995,$a1c5
RasterProfileB:
  dc.w       $4d59,$7195,$a1ad,$b9c5
RasterProfileC:
  dc.w       $4d59,$7d89,$a1ad,$b9c5
RasterProfileD:
  dc.w       $4d59,$7d89,$a1c5
; Palette values used by the Copper and CPU; zero marks the end of the table.
ColorTable:
  dc.w       $055f,$065e,$075d,$085c,$095b,$0a5a,$0b59,$0c58
  dc.w       $0d57,$0e56,$0f55,$0f65,$0f75,$0f85,$0f95,$0fa5
  dc.w       $0fb5,$0fc5,$0fd5,$0fe5,$0ff5,$0ee6,$0dd7,$0cc8
  dc.w       $0bb9,$0aaa,$099b,$088c,$077d,$066e,$0000
