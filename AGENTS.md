# Fire Emblem (FE1) Disassembly & Refactoring Rules

## Core Verification Gate
- **Byte-Accuracy Rule:** Always run `make compare` after modifying any `.asm`, `.inc`, or `Makefile` file. Never leave the repository if `fe1.nes` fails the SHA-1 check (`0179c550d424e0397496078789e7b116601d120c`).
- **Assembler:** This project uses **WLA-DX** (`wla-6502` / `wlalink`), NOT `ca65`. Use WLA-DX syntax (`.db`, `.dw`, `.BANK`, `.ORG`, `.SECTION`).

## MCP Tool Usage
- **`ghidra` (`GhidraMCP`):** Use for static control-flow analysis, cross-references (`xrefs`), code/data separation, and writing human-readable function names and comments directly into Ghidra.
- **`romdevtools`:** Use to boot `fe1.nes` in the headless NES core, inspect live 6502 RAM/PPU registers, and confirm what a routine or memory address actually does at runtime before finalizing labels.

## Scope & Naming Conventions
- **Bank-Scoped Tasks:** Inspect and refactor one PRG bank or one gameplay subsystem at a time.
- **Naming:**
  - Subroutines: `snake_case` (e.g., `switch_prg_bank`, `calc_battle_damage`)
  - Pointer & Data Tables: `PascalCase` (e.g., `ClassGrowthTable`, `DialoguePointerTable`)
  - RAM variables use a lowercase prefix followed by a PascalCase name. Use `z` for zero page (e.g., `zInputHeld`), `w` for WRAM (e.g., `wOamBuf`), and `s` for SRAM (e.g., `sMapNum`).
- **Documentation:** Every disassembled subroutine must include a header comment explaining its **purpose**, **inputs** (registers/RAM), **outputs**, and **side effects**.
