# The Mighty Copperlist – 1987–2026

**Mr Magoo (later Fenzie) / The Young Ones · Amiga · Motorola 68000**

A preserved Amiga demo from 1987, reconstructed from its original executable and adapted in 2026. The original bitmap carries the date Stockholm, 21 September 1987. The adapted artwork carries the additional date Refined, 29 November 2026.

![Original bitmap](assets/preview/bitmap-1987.png)

*Original bitmap preview, not a screenshot of the animated demo.*

## Preservation and restoration

The original executable is retained unchanged in `original/`. The archival assembly in `analysis/` is a manual reconstruction, not the historical source. A previously rebuilt executable from the supplied project was verified against the original: **57,748 identical HUNK_CODE bytes, 46 matching relocation entries, and matching allocation size**. The verifier compares executable content, not linker metadata or debug information.

The 2026 adaptation replaces the original fixed `$2230` Copper pointer with the `gb_LOFlist` field of an opened graphics.library (offset 50). This is an internal structure detail, not a public API. The adaptation checks allocation failures, frees matching allocation sizes, restores the old Copper pointer on exit and waits for two frame boundaries before freeing DMA buffers. The author subsequently corrected the motion and confirmed it works. The current source initializes the horizontal countdown to `$10`, then `$14` for subsequent legs; vertical legs last `$3C` updates with a step of two raster lines. These are the current source values, not the outdated values in the former README.

The 2026 bitmap and audio are intentional refinements; the original versions remain available separately. The repository reorganization preserves the actual assembly statements and data in their original order, with no new animation or memory-management changes.

## Technical architecture

The CPU builds a Copper program in dynamically allocated Chip RAM. Four horizontal raster profiles, each repeated over 24 lines, describe intervals in which the Copper changes COLOR00. The main loop adjusts the WAIT coordinates of 720 WAIT/MOVE blocks to animate the shape. COLOR01 is changed separately by the CPU using a palette table. The bitmap uses two 320 × 170 bitplanes, with a plane stride of 6,800 bytes. The original bitmap copy is 13,280 bytes into a cleared 13,600-byte allocation; this behavior is preserved.

Paula channels 0 and 1 play the same signed 8-bit sample, starting after its four-byte header. The period is `$166`, the DMA length `$5430` words and the volume `$40`. The supplied WAV previews use 9,908 Hz. No blitter is required for these CPU-side copies or the Copper animation.

| Dynamic Chip RAM allocation | Bytes |
|---|---:|
| Copper buffer | 10,000 |
| Audio buffer | 43,112 |
| Bitmap buffer | 13,600 |
| Total | 66,712 |

The executable retains its single CODE hunk; the CPU copies the embedded assets into Chip RAM before DMA starts. This avoids requiring the source assets themselves to be loaded in Chip RAM. The demo uses direct hardware access and Forbid/Permit; full compatibility with other OS versions and concurrent audio software is not established.

![2026 bitmap](assets/preview/bitmap-2026.png)

## Project layout

```text
original/    Unchanged original executable
analysis/    Archival reconstruction
assets/      Original and refined binary graphics/audio
  preview/     PNG bitmap previews and WAV audio previews
src/         Maintained 2026 source, split by purpose
  main.s       Entry assembly and include order
  demo.s       Initialization and main animation loop
  system.s     Exit and allocation failure paths
  copper.s     Shape construction and raster helpers
  variables.s Runtime state
  tables.s     Raster profiles and palette
  assets.s     Embedded 2026 resources
tools/       HUNK verification
.vscode/     Build tasks and emulator launch configurations
build/       Generated locally; ignored by Git
```

## Build and run

### Requirements

Install vasm (`vasmm68k_mot`) and vlink and make them available on PATH. VS Code, FS-UAE and Copperline are optional for building, but useful for running and debugging. Copperline's `copperline-ctl` is needed for ADF generation. Use legally obtained Kickstart images; no ROMs or emulator binaries are supplied.

From the repository root:

```sh
mkdir -p build
vasmm68k_mot -m68000 -Fhunk -linedebug -no-opt -o build/TYO-MightyCopperlist-2026.o src/main.s
vlink -bamigahunk -Bstatic -kick1 -o build/TYO-MightyCopperlist-2026 build/TYO-MightyCopperlist-2026.o
```

### Shared VS Code configuration

The project uses the same tasks and launch configurations as TYO-Arvika-Demo2. Project-specific settings are stored in `.vscode/settings.json`:

```jsonc
{
    "amiga.originalName": "TYO-MightyCopperlist-1987",
    "amiga.refinedName": "TYO-MightyCopperlist-2026",
    "amiga.originalDir": "original",
    "amiga.sourceDir": "src",
    "amiga.buildDir": "build",
    "amiga.entryFile": "main.s"
}
```

Configure the machine-specific paths in VS Code **user** settings. For example (adapt the paths and ROM filenames to your installation):

```jsonc
{
    "amiga.baseDir": "/Users/yourname/Developer/amiga",
    "amiga.copperlineBin": "emulators/Copperline.app/Contents/MacOS/copperline",
    "amiga.copperlineCtl": "emulators/Copperline.app/Contents/MacOS/copperline-ctl",
    "amiga.fsUaeBin": "emulators/FS-UAE.app/Contents/MacOS/fs-uae",
    "amiga.bootstrapRom": "firmwares/amiga-boot-a1000.rom",
    "amiga.kickstart1.2": "firmwares/kick33180.A500",
    "amiga.kickstart1.3": "firmwares/kick34005.A500",
    "amiga.kickstartDisk1.2": "firmwares/kickdisks/kickstart-1.2.adf"
}
```

All paths above except `amiga.baseDir` are relative to that base directory. Install the Amiga Assembly extension (`prb28.amiga-assembly`) for the debug launch.

### Build tasks

| Task | Purpose |
|---|---|
| Amiga: Prepare | Create the build directory |
| Amiga: Assemble | Assemble the refined source |
| Amiga: Build | Assemble and link (default build, Cmd+Shift+B on macOS) |
| Amiga: Clean | Remove the refined executable and object file |
| Amiga: ADF Original | Create a bootable ADF from the original executable |
| Amiga: ADF Refined | Build and create a bootable ADF from the refined executable |

### Launch configurations

| Emulator | Version | Machine | Launch method |
|---|---|---|---|
| FS-UAE | Original | A1000 / KS1.2 | Executable as virtual floppy |
| FS-UAE | Refined | A1000 / KS1.2 | Executable as virtual floppy |
| FS-UAE | Refined | A500 / KS1.3 | Executable as virtual floppy |
| Copperline | Original | A1000 / KS1.2 | Bootable ADF |
| Copperline | Refined | A1000 / KS1.2 | Bootable ADF |
| Copperline | Refined | A500 / KS1.3 | Direct `--run` |
| Copperline | Refined | A500 / KS1.3 | Bootable ADF |
| Copperline | Refined | A500 / KS1.3 | Amiga Assembly debugger |

For Copperline A1000 launches, boot Kickstart from its disk and then switch to the generated demo disk. Press the left mouse button to exit the refined demo.

The author has confirmed that the shared VS Code setup works with the refined demo. The original targets, individual debug configurations and renamed outputs have not all been independently retested in this cleanup.

### Asset previews

The `.bin` files in `assets/` are the actual embedded resources. The PNG and WAV files under `assets/preview/` are for browsing and listening, not build dependencies:

- [Original audio (1987)](assets/preview/audio-1987.wav)
- [Refined audio (2026)](assets/preview/audio-2026.wav)

## Verify the archival reconstruction

```sh
mkdir -p build
vasmm68k_mot -m68000 -Fhunkexe -no-opt -o build/TYO-MightyCopperlist-1987 analysis/main-1987.asm
python3 tools/verify_hunk.py original/TYO-MightyCopperlist-1987 build/TYO-MightyCopperlist-1987
```

Original SHA-256:

```text
0ddd249164ec6ba04849a2ca0d5c84c0e24ce88d623f5204fe82a8d2b7a9f176
```

## Credits and distribution

Original demo: Robert Palmqvist, then known as Mr Magoo / The Young Ones, 1987. Mr Magoo was his first, briefly used handle in TYO, before Fenzie (later DefJam). Reconstruction, restoration and refinements: Fenzie, 2026, with assistance from ChatGPT. No license is asserted for third-party audio or other material; confirm redistribution rights before publishing. The repository intentionally excludes the original compilation disk, ROMs, emulator binaries and generated build output.
