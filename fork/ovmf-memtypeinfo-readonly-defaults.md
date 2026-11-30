---
id: ovmf-memtypeinfo-readonly-defaults
fork: edk2
category: bugfix
status: carried
commits:
  - 'OvmfPkg/PlatformPei: build MemTypeInfo HOB from read-only defaults'
upstream:
  outcome: open
  refs: [tianocore/edk2#13593, tianocore/edk2#13288]
  branch: upstream/ovmf-memtypeinfo-readonly-defaults
  exit: the first edk2-stable release that contains tianocore/edk2#13593
verified: 2026-11-30
---
# OvmfPkg/PlatformPei: the MemoryTypeInformation defaults stay read-only

## Change

The commit of tianocore/edk2#13593, unchanged (same patch identity). PlatformPei keeps its default memory type
information in a `CONST` array, builds the `MemoryTypeInformation` HOB from it and refreshes the HOB's copy from the
`MemoryTypeInformation` UEFI variable, instead of refreshing its own global array in place. The HOB has the same
contents as before.

## Reason

vm-manager attests every boot of a VM against the measurements of the line's images, so PCR 0 has to follow from the
firmware image alone. With `SMM_REQUIRE`, OVMF runs the PEIMs of PEIFV in place from RAM, and Tcg2Pei measures PEIFV
into PCR 0 after PlatformPei ran. Without the change the measurement includes PlatformPei's array as refreshed from
the variable, which BDS raises when a boot needs more pages of a type, for example more `EfiACPIMemoryNVS` pages with
more vCPUs: PCR 0 then depends on the VM's size and its variable store. SmmRelocationLib is the other writer to PEIFV
in these builds (tianocore/edk2#13596); PCR 0 is independent of the VM's size only with both changes.

## History

- 2026-10-12: tianocore/edk2#13288 asks for a PEIFV measurement that is reproducible for remote attestation.
- 2026-11-30: tianocore/edk2#13593 opened with this commit, from the fork's branch
  `upstream/ovmf-memtypeinfo-readonly-defaults`; approved upstream, not merged when last checked.
- 2026-11-30: carried on the line at the `edk2-stable202611` pin, where `MemTypeInfo.c` is the same as on the
  upstream branch's base.
