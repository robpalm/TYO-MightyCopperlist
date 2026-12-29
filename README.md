# The Mighty Copperlist

**The Young Ones · Stockholm, 21 September 1987 · Amiga OCS / Motorola 68000**

I made this full-screen Copper effect as Mr Magoo, my first handle in The Young Ones, before switching to Fenzie. In 2026 I restored and adapted it from the original executable.

![The Young Ones title over the moving Copper colours](assets/preview/refined-screenshot.png)

*Refined running in Copperline 1.4.0, A500 / Kickstart 1.3, PAL. The capture shows the 2026 artwork.*

## Historical Background

The original title screen dates the demo to Stockholm, 21 September 1987. [Demozoo](https://demozoo.org/productions/208800/) records the same date, and [Janeway](https://janeway.exotica.org.uk/author.php?id=5437) places the release in September 1987. The executable was recovered from menu entry 7 of Vortex 42's *Swedish Demos* compilation. That is the preservation source, not a claim that Vortex 42 made the demo or that the compilation marks its original release.

## The Original Production

A large, moving TYO shape is drawn in rainbow bands behind a still title graphic. A looping sample accompanies the effect. The picture greets “all Amiga freaks” and identifies both The Young Ones and Mr Magoo. The Refined edition keeps the effect but intentionally uses updated artwork and a different audio asset.

| Version | Where |
|---|---|
| Original | [Unchanged 1987 executable](original/TYO-MightyCopperlist-1987) |
| Refined | [Maintained assembly entry point](src/main.s), built as `build/TYO-MightyCopperlist-2026` |

## Original Scrolltext

There is no separate scroller in the recovered production. The greeting, title, credit and date are part of the [original title bitmap](assets/preview/bitmap-1987.png), not text encoded for a scroll routine.

## Technical Overview

The CPU builds a Copper program in Chip RAM. Four horizontal profiles, each repeated over 24 lines, describe where the Copper changes `COLOR00` as the raster advances. The animation updates the coordinates of 720 WAIT/MOVE blocks. The CPU changes `COLOR01` separately from a palette table. No Blitter is required for the asset copies or the Copper animation.

The bitmap uses two 320 × 170 bitplanes, with a 6,800-byte plane stride. The original copies 13,280 bytes into a cleared 13,600-byte buffer; Refined retains that behavior. Paula channels 0 and 1 play the same signed 8-bit PCM data after a four-byte header, using period `$166`, length `$5430` words and volume `$40`.

| Dynamic Chip RAM allocation | Bytes |
|---|---:|
| Copper list | 10,000 |
| Audio | 43,112 |
| Bitmap | 13,600 |
| **Total** | **66,712** |

The executable retains a single CODE hunk. Only the buffers used by the custom chips must be in Chip RAM; the CPU copies the embedded assets to those buffers before starting DMA.

## Restoration Journey

1. Recover and preserve the executable from the compilation. Reconstruct the fixed historical behavior in [archival assembly](analysis/main-1987.asm); this is not the 1987 source code.
2. Replace the original fixed `$2230` Copper-list address with the `gb_LOFlist` field of a dynamically opened `graphics.library`. The library is opened normally; field offset 50 relies on the structure layout, not a dedicated API.
3. Check allocation failures, free each allocation at its matching size and restore the old Copper pointer at exit. Refined waits two frame boundaries before freeing its DMA buffers.
4. Retain the recovered Copper effect and incorporate my motion corrections. The current source uses a horizontal countdown of `$10` initially and `$14` thereafter, and vertical legs of `$3C` updates with a two-line step. The changed artwork and audio remain separate from the original assets.

The archival comparison provides a reference point, not a requirement for building Refined.

## Recovered Assets

| Resource | Original | Refined |
|---|---|---|
| Title bitmap | [1987 PNG](assets/preview/bitmap-1987.png) | [2026 PNG](assets/preview/bitmap-2026.png) |
| PCM sample | [1987 WAV](assets/preview/audio-1987.wav) | [2026 WAV](assets/preview/audio-2026.wav) |

The PNGs decode the planar bitmaps and are not captures of the moving Copper effect. The WAV previews use 9,908 Hz. The actual build inputs are the `.bin` files in [assets/](assets/).

## Project Structure

| Location | Purpose |
|---|---|
| [original/](original/) | Unmodified 1987 executable |
| [analysis/](analysis/) | Archival reconstruction |
| [src/](src/) | Maintained Refined assembly, split into demo, Copper, system and asset code |
| [assets/](assets/) | Original and Refined bitmap and PCM data, with PNG/WAV previews |
| [tools/](tools/) | HUNK verification |
| [.vscode/](.vscode/) | Shared build, ADF and emulator configurations |
| `build/` | Generated output, ignored by Git |

## Build & Run

Install vasm (`vasmm68k_mot`) and vlink on PATH. For emulation, point VS Code user settings `amiga.baseDir`, `amiga.copperlineBin`, `amiga.copperlineCtl` and the relevant `amiga.kickstart*` settings at your local setup. The FS-UAE presets additionally use `amiga.fsUaeBin`; A1000 presets may require `amiga.bootstrapRom` and `amiga.kickstartDisk1.2`. Other than `amiga.baseDir`, the configured paths are relative to that base directory. Use legally obtained firmware; no ROMs or emulator binaries are supplied. The debugger requires the Amiga Assembly extension.

- **Cmd+Shift+B** builds Refined from `src/` and `assets/`, without the original executable or private template.
- In VS Code, choose **CL 1.3** to run directly. **Amiga: ADF Refined** builds a bootable disk for the disk-launch profiles. To run the historical A1000 Copperline compatibility profile manually, boot Kickstart from its disk and then swap to the demo ADF.
- **Left click** to exit Refined.

From the repository root, the equivalent build is:

```sh
mkdir -p build
vasmm68k_mot -m68000 -Fhunk -linedebug -no-opt -o build/TYO-MightyCopperlist-2026.o src/main.s
vlink -bamigahunk -Bstatic -Z -kick1 -o build/TYO-MightyCopperlist-2026 build/TYO-MightyCopperlist-2026.o
```

The `-Z` linker option retains all initialized zero bytes at the end of the CODE hunk. Without it, vlink omits 2,004 bytes from the tail of the bitmap; when AmigaDOS loads the demo into previously used memory, those bytes are not guaranteed to be zero. The bitmap copy would then pick up unrelated data in the second plane, corrupting the lower part of the title including its Stockholm/date line. The original bitmap and copy length are unchanged.

The local vlink build warns that it does not recognize `-kick1`; its output nevertheless ran on the Kickstart 1.3 configuration below.

## Compatibility & Validation

| Configuration | Observed result |
|---|---|
| Copperline 1.4.0, A500 / Kickstart 1.3, PAL, Refined direct launch | Fresh build launched, title and Copper colours visible; left click returned DOS code 0 |
| Historical assembly, vasm + HUNK verifier | 57,748 identical code/data bytes, 46 matching relocations and matching allocation size |
| Other profiles | Presets exist; ADF, A1000, integrated debugger, newer Kickstart versions and real hardware were not re-tested for this documentation pass |

The demo is a classic direct-hardware program that uses Forbid/Permit. Compatibility with concurrent sound applications is not established.

Run `python3 -B -m unittest discover -s tests` to verify the VS Code build retains the complete bitmap in the executable.

## Preservation & Checksums

The 57,984-byte Original is preserved unchanged. SHA-256:

```text
0ddd249164ec6ba04849a2ca0d5c84c0e24ce88d623f5204fe82a8d2b7a9f176
```

The optional archival check compares executable content, allocation size and relocation records, rather than linker metadata or debug information:

```sh
mkdir -p build
vasmm68k_mot -m68000 -Fhunkexe -no-opt -o build/TYO-MightyCopperlist-1987 analysis/main-1987.asm
python3 tools/verify_hunk.py original/TYO-MightyCopperlist-1987 build/TYO-MightyCopperlist-1987
```

## Acknowledgements & References

- I restored and refined the demo in 2026, with assistance from ChatGPT.
- [Demozoo production entry](https://demozoo.org/productions/208800/) and [Janeway's The Young Ones archive](https://janeway.exotica.org.uk/author.php?id=5437).
- [Copperline](https://copperline.dev/), [FS-UAE](https://fs-uae.net/), [vasm](https://sun.hasenbraten.de/vasm/), [vlink](https://sun.hasenbraten.de/vlink/) and [Amiga Assembly for VS Code](https://github.com/prb28/vscode-amiga-assembly).

No new licence is asserted for historical material. The original compilation disk, ROMs, emulator binaries and generated builds are not part of this repository.

## Original Credits

- **Code and graphics:** Mr Magoo / Fenzie (Robert Palmqvist), The Young Ones. The title bitmap credits Mr Magoo; Demozoo lists code and graphics.
- **Audio:** The original PCM sample is preserved; no verified attribution is recorded here.
