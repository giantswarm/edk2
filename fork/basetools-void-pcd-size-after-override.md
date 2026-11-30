---
id: basetools-void-pcd-size-after-override
fork: edk2
category: bugfix
status: carried
commits:
  - 'BaseTools: Recalculate VOID PCD size after override'
upstream:
  outcome: open
  refs: [tianocore/edk2#13124, tianocore/edk2#11128]
  exit: the first edk2-stable release that contains tianocore/edk2#13124
verified: 2026-11-30
---
# BaseTools: an overridden VOID* PCD gets the size of its value, whatever the build order

## Change

The commit of tianocore/edk2#13124, unchanged (same patch identity). `_OverridePcd` recalculates the size of a VOID*
PCD from the value that overrides it unless the size was set explicitly (`MaxSizeUserSet`), instead of keeping a size
inferred earlier from another value. The line carries no `upstream/<slug>` branch for it: the upstream pull request
is its author's.

## Reason

The line publishes a release only when two builds of it are byte-identical, and vm-manager attests every boot against
the measurements of exactly these images. Without the change the OVMF build is not reproducible. IScsiDxe overrides
`PcdEntryPointOverrideDefaultValue` to `"no"` in its component scope; the PCD belongs to
`UefiDriverEntryPointFwCfgOverrideLib`, which VirtioNetDxe uses with the declared default `"yes"`. AutoGen applies the
platform's settings to the PCD objects of the parsed library in place and runs one worker process per build thread
(`build -n`). When the worker that generates IScsiDxe has processed the library before, IScsiDxe inherits the size
inferred from `"yes"` and generates a 4-byte array for `"no"`, otherwise a 3-byte one. IScsiDxe.efi, the compressed
DXE volume and `OVMF_CODE.fd` then differ between builds of one commit, at random with several threads and always
between `-n 1` and a parallel build.

With the change every build generates the 3-byte array. The images are those of the builds that already generated it
before: `OVMF_CODE.fd` and `OVMF_VARS.fd` change in no other byte.

## History

- 2025-05-28: reported upstream as tianocore/edk2#11128: the hash of IScsiDxe.efi depends on the build's thread
  count.
- 2026-09-14: tianocore/edk2#13124 opened with this commit; approved upstream, not merged when last checked.
- 2026-11-30: carried on the line at the `edk2-stable202611` pin. The line's first CircleCI pipeline built two
  different `OVMF_CODE.fd` from one commit (`c0bc2e94…` and `617def04…`, the second with the 4-byte array), and local
  builds at `/w/edk2` reproduced both: 7 of 12 AutoGen runs at `-n 4` generated 4 bytes, every run at `-n 1` did.
  With the commit, 20 AutoGen runs at `-n 4` and `-n 1` all generated 3 bytes, and two clean builds at `-n 4` gave
  `OVMF_CODE.fd` `c0bc2e9442686a0e68eec8a5a577838cd7085145e134c22451268a337e3562c2` and `OVMF_VARS.fd`
  `5d2ac383371b408398accee7ec27c8c09ea5b74a0de0ceea6513388b15be5d1e`.
