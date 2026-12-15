# Dell SC8180XP cleaned kernel patch stack

Based on the supplied patches.tar.gz (25 patch files). This archive contains
23 patch files. Original numbers are intentionally preserved for comparison;
the gaps at 0008, 0018 and 0019 are not missing dependencies.

## Changes

- Removed 0018-bluetooth-initial-bringup.patch. It creates the same Bluetooth
  DTSI and adds the same include as 0025, but describes the older disabled
  PMU experiment. Use 0025 as the sole Bluetooth DTS creation patch.
- Folded 0019-tweak-bam-interrupt-to-prevent-races.patch into 0001. The
  initial audio DTSI now uses IRQ_TYPE_LEVEL_HIGH for BAM SPI 164, exactly
  the final configuration of the supplied series. Updated its new-file
  blob hash.
- All other 22 patch files are byte-for-byte unchanged.

## Intentional dependencies (not duplicates)

- 0006 then 0007: NGD DMA ownership and DMA lifetime/error fixes.
- 0009, 0012, 0013: distinct WCD934x stream, micbias and speaker clock fixes.
- 0010 then 0011 then 0016: SoundWire AHB serialization, FIFO initialization
  and remaining Dell audio quirks. The SoundWire part of 0016 expects
  0011's removal of the old FIFO initialization.
- 0021 then 0022: GENI RX restart and AUTOCTS; 0022 expects the RX restart
  hunk to exist and inserts its different logic before it.
- 0023 then 0024 then 0025: regulator/clock votes, direct BT_EN driver
  path, then working Bluetooth DTSI.
- 0026 adds the private per-machine Bluetooth address after 0025. Omit
  0026 for another machine or a public patchset.

## Apply

Extract this archive outside your kernel source. Use the clean, matching
pre-patch source tree, not a tree where the old stack is already applied.

    P=/absolute/path/to/sc8180xp-patches-clean
    (
        set -e
        while IFS= read -r patch; do
            git apply --check "$P/$patch"
            git apply "$P/$patch"
        done < "$P/series"
    )

The series includes 0026 for the original laptop. To omit it, remove its
line from the series list before applying. Do not apply the separate older
Bluetooth patch archive in addition to this stack.

## Validation

Every retained patch passed sequential git apply --check and git apply
on a fixture reconstructed from the original patch preimages. The three
new Dell DTS files were checked as complete files. The resulting fixture
was byte-for-byte identical to the supplied stack with only superseded
0018 omitted and 0019 applied separately. The final DTS has exactly one
Bluetooth include, the working direct-BT_EN node, the local address, and
BAM SPI 164 level-high.

This is not a real kernel tree build or runtime test. Unknown source lines
in the fixture are placeholders. Validate against the actual clean tree
and rebuild kernel/modules/DTB. No functional changes were made to the
experimental RPMh workaround, audio, GPU, power sequencing or other
driver fixes. In particular 0005 still fabricates successful zero RPMh
read data on SC8180X; keep for local baseline continuity only and review
separately before upstreaming. The always-on Bluetooth power votes and
direct GPIO power path remain experimental.
