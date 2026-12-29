# Fire Emblem: Shadow Dragon and the Blade of Light

A work-in-progress, byte-accurate 6502 disassembly of **Fire Emblem: Ankoku Ryū to Hikari no Tsurugi** (ファイアーエムブレム 暗黒竜と光の剣), originally released for the Nintendo Famicom in 1990.

This project builds upon the original disassembly by [StanHash](https://github.com/StanHash/fe1), extending it through systematic reverse engineering, semantic documentation, and source-level improvements intended to support fan translations, ROM hacking, and technical research.

## Project Goals

- Complete the disassembly of the original game ROM.
- Maintain 100% byte accuracy when building the unmodified source.
- Replace anonymous function labels and raw addresses with meaningful semantic symbols.
- Document subroutines, RAM variables, data structures, pointer tables, and hardware interactions.
- Establish shift-safe code and data references to facilitate future modifications.
- Organize the source code into logical gameplay systems while preserving the original ROM layout.
- Provide a maintainable foundation for fan translations and ROM hacks.

Byte accuracy and shift safety are separate objectives. A matching ROM does not necessarily guarantee that code or data can be safely relocated.

## ROM Verification

The unmodified project targets the following ROM:

| Property | Value |
|---|---|
| Game | Fire Emblem: Ankoku Ryū to Hikari no Tsurugi |
| Platform | Nintendo Famicom / NES |
| Architecture | 6502 (Ricoh 2A03) |
| Mapper | MMC4 (Mapper 10) |
| Output | `fe1.nes` |
| SHA-1 | `0179c550d424e0397496078789e7b116601d120c` |

All reverse-engineering and documentation changes must preserve the original ROM's byte sequence.

## Project Status

The disassembly is incomplete and under active development. Portions of the ROM remain represented by original ROM overlays, anonymous labels, and raw data.

### PRG Bank Coverage

The game contains 16 PRG ROM banks. Banks `$00`–`$0E` occupy the switchable `$8000`–`$BFFF` address range, while Bank `$0F` occupies the fixed `$C000`–`$FFFF` address range.

| Bank | CPU Address Range | Disassembly Status |
|---|---|---|
| `$00` | `$8000–$BFFF` | Partial |
| `$01` | `$8000–$BFFF` | Partial |
| `$02` | `$8000–$BFFF` | ROM overlay |
| `$03` | `$8000–$BFFF` | Partial |
| `$04` | `$8000–$BFFF` | ROM overlay |
| `$05` | `$8000–$BFFF` | ROM overlay |
| `$06` | `$8000–$BFFF` | ROM overlay |
| `$07` | `$8000–$BFFF` | ROM overlay |
| `$08` | `$8000–$BFFF` | Partial |
| `$09` | `$8000–$BFFF` | ROM overlay |
| `$0A` | `$8000–$BFFF` | ROM overlay |
| `$0B` | `$8000–$BFFF` | Partial |
| `$0C` | `$8000–$BFFF` | ROM overlay |
| `$0D` | `$8000–$BFFF` | ROM overlay |
| `$0E` | `$8000–$BFFF` | ROM overlay |
| `$0F` | `$C000–$FFFF` | Partial — active documentation |

### Current Development Focus

Reverse-engineering efforts are currently focused on Bank `$0F`, which contains fixed-bank routines used throughout the game.

Areas of investigation include:

- Interrupt handling and frame processing.
- Cross-bank subroutine calls.
- PPU transfers and graphics management.
- Core engine routines.
- Battle processing.
- Map processing.
- Unit data and management.

Detailed progress is maintained in [Bank $0F Documentation](ghidra/Bank-0F-documentation.md).

## Building the ROM

### Requirements

- A legally obtained copy of the original Japanese ROM.
- [WLA-DX](https://github.com/vhelin/wla-dx) assembler and linker.
- GNU Make.
- A compatible command-line environment.
- [Floating IPS (Flips)](https://github.com/Alcaro/Flips), if generating IPS patches.

The current fork is developed using a Windows-based build environment.

### Setup

Place the original ROM at:

```
base/fe1-base.nes
```

The Windows build configuration expects the WLA-DX executables at:

```
tools/bin/wla-6502.exe
tools/bin/wlalink.exe
```

Ensure the base ROM matches the expected SHA-1 checksum before building.

### Build Commands

| Command | Description |
|---|---|
| `make` | Assemble and link the ROM. |
| `make compare` | Verify the rebuilt ROM against the original ROM. |
| `make patch` | Generate an IPS patch using Floating IPS. |

Run `make` to build the project, followed by `make compare` to verify byte accuracy.

The original ROM remains necessary because portions of the game have not yet been fully extracted into assembly source.

## Repository Structure

```
fe1/
├── base/           # Original ROM input
├── code/           # Disassembled game code
│   └── home/       # Fixed-bank routines (Bank $0F)
├── ghidra/         # Reverse-engineering documentation
├── include/        # RAM symbols, constants, hardware definitions
├── tools/          # Build tools and supporting utilities
├── AGENTS.md       # AI-assisted development conventions
├── fe1.asm         # Main assembly entry point
├── fe1.sha1        # Expected ROM checksum
└── Makefile        # Build and verification commands
```

## Reverse-Engineering Methodology

This project uses a combination of manual investigation, static analysis, and AI-assisted reverse engineering.

### Toolchain

| Tool | Purpose |
|---|---|
| WLA-DX | 6502 assembly and ROM linking |
| Ghidra | Static analysis, cross-references, and symbol management |
| GhidraNes | NES ROM loading and mapper-aware analysis |
| GhidraMCP | AI-assisted interaction with the Ghidra analysis database |
| romdevtools | Runtime investigation and RAM/PPU inspection |
| Floating IPS | ROM patch generation |
| Git | Version control and change tracking |

Static analysis is the primary method of investigation. Runtime analysis is used when static evidence is insufficient to establish the behavior of a routine, variable, or hardware interaction.

AI-assisted changes are subject to source inspection, evidence-based naming, and byte-accuracy verification. Unconfirmed behavior is explicitly documented rather than presented as established fact.

## Source Code Conventions

### Symbol Naming

| Symbol Type | Convention |
|---|---|
| Subroutines | `snake_case` |
| Data and pointer tables | `PascalCase` |
| Zero Page RAM (`$0000–$00FF`) | `z` prefix |
| Work RAM (`$0200–$07FF`) | `w` prefix |
| Battery-backed SRAM (`$6000–$7FFF`) | `s` prefix |
| Unidentified routines | `FUNC_XXXX` |

### Documentation Standards

Where applicable, routine documentation should describe:

- Purpose and behavior.
- Input and output registers.
- RAM dependencies and modifications.
- Register and flag clobbering.
- Hardware interactions and other side effects.
- Bank-switching requirements.
- Data structures and pointer relationships.
- Unresolved assumptions or behavior.

Semantic labels must be supported by reverse-engineering evidence. Unknown routines and variables should retain their existing identifiers until their purpose can be established.

### Byte Accuracy and Shift Safety

Changes to the unmodified disassembly must preserve instruction encodings, addressing modes, data bytes, and control flow.

Relocatable code and data references should use symbolic labels wherever possible. Fixed hardware and RAM addresses must retain their intended values.

A successful `make compare` is mandatory for changes intended to preserve the original ROM.

## Development Roadmap

- [x] Establish a Windows-compatible build environment.
- [x] Establish Ghidra-based static analysis.
- [x] Synchronize existing RAM and hardware symbols with Ghidra.
- [ ] Complete semantic documentation of Bank `$0F`.
- [ ] Complete disassembly of all remaining PRG banks.
- [ ] Identify and document remaining RAM variables.
- [ ] Decode remaining raw data and pointer tables.
- [ ] Document text encoding and dialogue systems.
- [ ] Document gameplay data structures.
- [ ] Establish shift-safe code and data references.
- [ ] Reorganize source files into logical gameplay systems.
- [ ] Document workflows for fan translations and ROM hacking.

## Credits

- [StanHash](https://github.com/StanHash) — original FE1 disassembly and foundation of this project.
- Nintendo and Intelligent Systems — original game development.
- Developers and contributors of the reverse-engineering and assembly tools used by this project.

## Disclaimer

This is an unofficial, independently maintained reverse-engineering project intended for technical research, preservation, education, and ROM modification.

This project is not affiliated with or endorsed by Nintendo or Intelligent Systems. Fire Emblem and its associated intellectual property belong to their respective rights holders.
