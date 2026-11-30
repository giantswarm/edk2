---
id: ovmf-smmrelocationlib-no-image-writes
fork: edk2
category: bugfix
status: carried
commits:
  - 'OvmfPkg/SmmRelocationLib: do not write to the PEIM image'
upstream:
  outcome: open
  refs: [tianocore/edk2#13596, tianocore/edk2#13288]
  branch: upstream/ovmf-smmrelocationlib-no-image-writes
  exit: the first edk2-stable release that contains tianocore/edk2#13596
verified: 2026-11-30
---
# OvmfPkg/SmmRelocationLib: SMBASE relocation writes nothing into the PEIM's image

## Change

The commit of tianocore/edk2#13596, unchanged (same patch identity). SmmRelocationLib keeps the IDTR, the SMBASE and
the rebase flag of the processor being relocated in a context on the BSP's stack and passes it to `SmmInitHandler()`,
patches CR0, CR3, CR4 and the long-mode jump target only in the copy of the SMI template at the default SMBASE, and
takes the CPU counts as parameters. The SMI stack, the context, the address of the rebase flag and the semaphore's
return address are data fields of the template copy, from which the SMI handler and the semaphore code read them.

## Reason

vm-manager attests every boot of a VM against the measurements of the line's images, so PCR 0 has to follow from the
firmware image alone. With `SMM_REQUIRE`, PlatformPei relocates the SMBASE of every processor once CpuMpPei is
installed; OVMF runs the PEIMs of PEIFV in place from RAM, and Tcg2Pei measures PEIFV into PCR 0 afterwards. Without
the change SmmRelocationLib stores the CPU counts, the SMBASE values and allocated addresses in its global variables
and patches its own code, so the measurement depends on the VM's vCPU count and memory. PlatformPei's
MemoryTypeInformation defaults are the other writer (`fork/ovmf-memtypeinfo-readonly-defaults.md`); PCR 0 is
independent of the VM's size only with both changes.

## History

- 2026-10-12: tianocore/edk2#13288 asks for a PEIFV measurement that is reproducible for remote attestation.
- 2026-11-30: tianocore/edk2#13596 opened with this commit, from the fork's branch
  `upstream/ovmf-smmrelocationlib-no-image-writes`; not reviewed upstream when last checked.
- 2026-11-30: carried on the line at the `edk2-stable202611` pin, where `OvmfPkg/Library/SmmRelocationLib` is the
  same as on the upstream branch's base.
