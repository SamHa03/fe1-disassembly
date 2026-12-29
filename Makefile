PATH := tools\bin;$(PATH)

WLA6502 := wla-6502
WLALINK := wlalink

ROM := fe1.nes
LINK := fe1.link

SOURCE := fe1.asm
OBJECT := fe1.o

# Recursively finds all .asm and .inc files in code, include, and data (even in subfolders)
DEPENDS := $(shell powershell -NoProfile -Command "Get-ChildItem -Path code,include,data -Recurse -Include *.asm,*.inc | Resolve-Path -Relative")


.PHONY: all compare patch clean

all: $(ROM)

compare: $(ROM)
	@powershell -NoProfile -Command "$$expected = (Get-Content fe1.sha1 -TotalCount 1).Split(' ')[0].ToLower(); $$actual = (Get-FileHash '$(ROM)' -Algorithm SHA1).Hash.ToLower(); if ($$actual -eq $$expected) { Write-Host '$(ROM): OK' -ForegroundColor Green } else { Write-Host ('MISMATCH: ' + $$actual) -ForegroundColor Red; exit 1 }"

$(ROM): $(OBJECT) header.bin
	$(WLALINK) -S -v $(LINK) $(ROM)

$(OBJECT): $(SOURCE) $(DEPENDS)
	$(WLA6502) -I base -o $@ $<

patch: $(ROM)
	flips --create --ips base\fe1-base.nes $(ROM) fe1_hack.ips


clean:
	@if exist $(OBJECT) del /f /q $(OBJECT)
	@if exist $(ROM) del /f /q $(ROM)
	@if exist fe1.sym del /f /q fe1.sym
