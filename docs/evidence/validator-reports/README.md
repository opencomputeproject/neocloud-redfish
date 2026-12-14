# Live validator reports from four GPU platforms

This directory holds sanitized DMTF Redfish-Interop-Validator 3.0.5 reports from one live unit of each of
four GPU platforms. Every run sent GET requests only and used Basic authentication.

## Run sets

| Directory | Profiles run | Profile commit | Validator options |
|---|---|---|---|
| `2026-11-21/` | OCPNeocloudAccelerator 0.6.0 | `5547867` | `--authtype Basic --nooemcheck --timeout 60` |
| `2026-12-14/` | OCPNeocloudServiceCore 0.6.0, OCPNeocloudPlatform 0.6.0, OCPNeocloudAccelerator 0.6.0 | `d0a6172` | `--authtype Basic --nooemcheck --timeout 60` through `tools/run-validator.sh all` |

The 2026-11-21 runs used the profiles at commit `5547867`, which is the v0.6.0 draft before the five
requirement scope changes. The 2026-12-14 runs used the profiles at commit `d0a6172`, which includes those
changes.

## Files

Each run set holds one zip archive for each platform, and `summary-by-profile-all-platforms.csv` with the
counts for all four platforms. The reports are zipped because the two sets total about 470 MB unpacked.

An archive unpacks to a directory named after the platform label. That directory follows the
`logs/<LABEL>/<profile>/<timestamp>/` layout that `tools/run-validator.sh` writes.

- `run-info.txt` records the validator version, the profile commit and the options. For the 2026-11-21
  set it was written after the run, because those runs predate the script that writes it.
- `<profile>/<timestamp>/` holds the three validator files (HTML report, Excel workbook, debug log) and
  the captured console output. The HTML report includes the JSON payload of every resource that the
  validator read.
- `per-test-results/<profile>/all-results.csv` is the workbook's Results sheet, one row for each test, with
  three added columns: Profile, Profile Version and Use Case. `all-resources.csv` is the Resources sheet
  with the same added columns, and `summary.csv` is the Summary sheet.
- `per-test-results/<profile>/by-profile/` holds the same rows split by the profile that the validator
  names on each row.
- `summary-by-profile.csv` gives the counts for each run and each attributed profile.

## 2026-11-21 set

The counts in this table are the validator's own summary for the whole run.

| Platform | Profile run | Accelerators | BMC firmware | Redfish | NVIDIA HMC firmware | Pass | Warn | Fail | Not tested |
|---|---|---|---|---|---|---:|---:|---:|---:|
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | 8× B200 180GB (HGX) | 01.11.04.03 | 1.22.2 | 26.04-1-ga38 | 47,788 | 0 | 466 | 15,634 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | 8× B200 180GB (HGX) | AMI 13.06.27 | 1.15.1 | 26.04-1-ga38 | 50,503 | 0 | 2,608 | 19,318 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | 8× H100 80GB | iDRAC9 7.20.80.50 | 1.20.1 | no HMC managers exposed | 11,952 | 0 | 645 | 947 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | 8× H200 | XCC R3X332F 10.11 2026-03-03 | 1.22.0 | no HMC managers exposed | 18,974 | 1 | 431 | 5,395 |

### Counts by attributed profile

One Accelerator run also evaluates every profile that the Accelerator profile requires. The validator
names one profile on each result row, and the split uses that name. When two profiles require the same
property, the validator reports the test once and names one of them. The counts for an attributed profile
can therefore differ from the counts that a separate run of that profile would give.

This set has no host platform results, because the Accelerator profile does not require
`OCPNeocloudPlatform` and that profile was not run on 2026-11-21.

| Platform | Profile run | Attributed profile | Version | Pass | Warn | Fail | Not tested |
|---|---|---|---|---:|---:|---:|---:|
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | OCP Service Baseline | 1.0.0 | 187 | 0 | 54 | 459 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | OCPBaselineHardwareManagement | 1.0.1 | 410 | 0 | 35 | 447 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | OCPNeocloudAccelerator | 0.6.0 | 36,729 | 0 | 43 | 12,053 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | OCPNeocloudServiceCore | 0.6.0 | 123 | 0 | 2 | 1,415 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | OCPServerHardwareManagement | 1.0.0 | 29 | 0 | 14 | 3 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | OCP_UBB_BaselineManagement | 2.0.0 | 10,310 | 0 | 318 | 1,257 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | OCP Service Baseline | 1.0.0 | 197 | 0 | 61 | 382 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | OCPBaselineHardwareManagement | 1.0.1 | 1,120 | 0 | 99 | 516 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | OCPNeocloudAccelerator | 0.6.0 | 36,183 | 0 | 42 | 12,043 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | OCPNeocloudServiceCore | 0.6.0 | 163 | 0 | 2 | 818 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | OCPServerHardwareManagement | 1.0.0 | 30 | 0 | 139 | 2 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | OCP_UBB_BaselineManagement | 2.0.0 | 12,810 | 0 | 2,265 | 5,557 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | OCP Service Baseline | 1.0.0 | 347 | 0 | 244 | 334 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | OCPBaselineHardwareManagement | 1.0.1 | 522 | 0 | 2 | 75 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | OCPNeocloudAccelerator | 0.6.0 | 7,388 | 0 | 36 | 177 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | OCPNeocloudServiceCore | 0.6.0 | 127 | 0 | 0 | 204 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | OCPServerHardwareManagement | 1.0.0 | 24 | 0 | 20 | 2 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | OCP_UBB_BaselineManagement | 2.0.0 | 3,544 | 0 | 343 | 155 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | OCP Service Baseline | 1.0.0 | 257 | 0 | 21 | 164 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | OCPBaselineHardwareManagement | 1.0.1 | 538 | 1 | 14 | 61 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | OCPNeocloudAccelerator | 0.6.0 | 13,070 | 0 | 28 | 4,324 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | OCPNeocloudServiceCore | 0.6.0 | 84 | 0 | 0 | 333 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | OCPServerHardwareManagement | 1.0.0 | 40 | 0 | 16 | 2 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | OCP_UBB_BaselineManagement | 2.0.0 | 4,985 | 0 | 352 | 511 |

## 2026-12-14 set

These runs used `tools/run-validator.sh all`, so each platform has one report for each of the three family
profiles. The counts in this table are the validator's own summary for each run.

| Platform | Profile run | Accelerators | BMC firmware | Redfish | NVIDIA HMC firmware | Pass | Warn | Fail | Not tested |
|---|---|---|---|---|---|---:|---:|---:|---:|
| Supermicro AS-A126GS-TNBR | OCPNeocloudServiceCore | 8× B200 180GB (HGX) | 01.11.04.03 | 1.22.2 | 26.04-1-ga38 | 3,548 | 0 | 105 | 3,251 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudPlatform | 8× B200 180GB (HGX) | 01.11.04.03 | 1.22.2 | 26.04-1-ga38 | 5,436 | 0 | 149 | 3,647 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | 8× B200 180GB (HGX) | 01.11.04.03 | 1.22.2 | 26.04-1-ga38 | 48,025 | 0 | 464 | 16,130 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudServiceCore | 8× B200 180GB (HGX) | AMI 13.06.27 | 1.15.1 | 26.04-1-ga38 | 3,178 | 0 | 310 | 2,130 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudPlatform | 8× B200 180GB (HGX) | AMI 13.06.27 | 1.15.1 | 26.04-1-ga38 | 7,295 | 0 | 504 | 3,382 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | 8× B200 180GB (HGX) | AMI 13.06.27 | 1.15.1 | 26.04-1-ga38 | 50,531 | 0 | 2,569 | 19,524 |
| Dell PowerEdge XE9680 | OCPNeocloudServiceCore | 8× H100 80GB | iDRAC9 7.20.80.50 | 1.20.1 | no HMC managers exposed | 1,935 | 0 | 275 | 722 |
| Dell PowerEdge XE9680 | OCPNeocloudPlatform | 8× H100 80GB | iDRAC9 7.20.80.50 | 1.20.1 | no HMC managers exposed | 3,165 | 0 | 308 | 720 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | 8× H100 80GB | iDRAC9 7.20.80.50 | 1.20.1 | no HMC managers exposed | 11,207 | 0 | 649 | 934 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudServiceCore | 8× H200 | XCC R3X332F 10.11 2026-03-03 | 1.22.0 | no HMC managers exposed | 1,683 | 1 | 53 | 779 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudPlatform | 8× H200 | XCC R3X332F 10.11 2026-03-03 | 1.22.0 | no HMC managers exposed | 4,253 | 1 | 63 | 1,144 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | 8× H200 | XCC R3X332F 10.11 2026-03-03 | 1.22.0 | no HMC managers exposed | 18,974 | 1 | 431 | 5,409 |

### Counts by attributed profile

Each run also evaluates the profiles that its family profile requires, and the validator names one profile
on each result row.

| Platform | Profile run | Attributed profile | Version | Pass | Warn | Fail | Not tested |
|---|---|---|---|---:|---:|---:|---:|
| Supermicro AS-A126GS-TNBR | OCPNeocloudServiceCore | OCP Service Baseline | 1.0.0 | 498 | 0 | 54 | 459 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudServiceCore | OCPBaselineHardwareManagement | 1.1.0 | 2,101 | 0 | 35 | 530 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudServiceCore | OCPNeocloudServiceCore | 0.6.0 | 863 | 0 | 2 | 2,259 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudServiceCore | OCPServerHardwareManagement | 1.0.0 | 86 | 0 | 14 | 3 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudPlatform | OCP Service Baseline | 1.0.0 | 498 | 0 | 54 | 459 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudPlatform | OCPBaselineHardwareManagement | 1.1.0 | 2,101 | 0 | 35 | 502 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudPlatform | OCPNeocloudPlatform | 0.6.0 | 1,888 | 0 | 44 | 424 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudPlatform | OCPNeocloudServiceCore | 0.6.0 | 863 | 0 | 2 | 2,259 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudPlatform | OCPServerHardwareManagement | 1.0.0 | 86 | 0 | 14 | 3 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | OCP Service Baseline | 1.0.0 | 187 | 0 | 54 | 459 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | OCPBaselineHardwareManagement | 1.0.1 | 410 | 0 | 35 | 447 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | OCPNeocloudAccelerator | 0.6.0 | 36,746 | 0 | 3 | 12,225 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | OCPNeocloudServiceCore | 0.6.0 | 123 | 0 | 2 | 1,615 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | OCPServerHardwareManagement | 1.0.0 | 29 | 0 | 14 | 3 |
| Supermicro AS-A126GS-TNBR | OCPNeocloudAccelerator | OCP_UBB_BaselineManagement | 2.0.0 | 10,530 | 0 | 356 | 1,381 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudServiceCore | OCP Service Baseline | 1.0.0 | 421 | 0 | 62 | 385 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudServiceCore | OCPBaselineHardwareManagement | 1.1.0 | 2,201 | 0 | 99 | 568 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudServiceCore | OCPNeocloudServiceCore | 0.6.0 | 472 | 0 | 10 | 1,175 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudServiceCore | OCPServerHardwareManagement | 1.0.0 | 84 | 0 | 139 | 2 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudPlatform | OCP Service Baseline | 1.0.0 | 421 | 0 | 62 | 385 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudPlatform | OCPBaselineHardwareManagement | 1.1.0 | 2,201 | 0 | 99 | 546 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudPlatform | OCPNeocloudPlatform | 0.6.0 | 4,117 | 0 | 194 | 1,274 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudPlatform | OCPNeocloudServiceCore | 0.6.0 | 472 | 0 | 10 | 1,175 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudPlatform | OCPServerHardwareManagement | 1.0.0 | 84 | 0 | 139 | 2 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | OCP Service Baseline | 1.0.0 | 205 | 0 | 61 | 385 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | OCPBaselineHardwareManagement | 1.0.1 | 1,120 | 0 | 99 | 516 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | OCPNeocloudAccelerator | 0.6.0 | 36,197 | 0 | 2 | 12,215 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | OCPNeocloudServiceCore | 0.6.0 | 163 | 0 | 2 | 823 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | OCPServerHardwareManagement | 1.0.0 | 30 | 0 | 139 | 2 |
| Gigabyte G894-AD1-AAX5 | OCPNeocloudAccelerator | OCP_UBB_BaselineManagement | 2.0.0 | 12,816 | 0 | 2,266 | 5,583 |
| Dell PowerEdge XE9680 | OCPNeocloudServiceCore | OCP Service Baseline | 1.0.0 | 642 | 0 | 253 | 342 |
| Dell PowerEdge XE9680 | OCPNeocloudServiceCore | OCPBaselineHardwareManagement | 1.1.0 | 725 | 0 | 3 | 93 |
| Dell PowerEdge XE9680 | OCPNeocloudServiceCore | OCPNeocloudServiceCore | 0.6.0 | 534 | 0 | 0 | 284 |
| Dell PowerEdge XE9680 | OCPNeocloudServiceCore | OCPServerHardwareManagement | 1.0.0 | 34 | 0 | 19 | 3 |
| Dell PowerEdge XE9680 | OCPNeocloudPlatform | OCP Service Baseline | 1.0.0 | 642 | 0 | 253 | 342 |
| Dell PowerEdge XE9680 | OCPNeocloudPlatform | OCPBaselineHardwareManagement | 1.1.0 | 725 | 0 | 3 | 61 |
| Dell PowerEdge XE9680 | OCPNeocloudPlatform | OCPNeocloudPlatform | 0.6.0 | 1,230 | 0 | 33 | 31 |
| Dell PowerEdge XE9680 | OCPNeocloudPlatform | OCPNeocloudServiceCore | 0.6.0 | 534 | 0 | 0 | 284 |
| Dell PowerEdge XE9680 | OCPNeocloudPlatform | OCPServerHardwareManagement | 1.0.0 | 34 | 0 | 19 | 2 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | OCP Service Baseline | 1.0.0 | 351 | 0 | 252 | 342 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | OCPBaselineHardwareManagement | 1.0.1 | 517 | 0 | 2 | 75 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | OCPNeocloudAccelerator | 0.6.0 | 6,671 | 0 | 32 | 162 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | OCPNeocloudServiceCore | 0.6.0 | 131 | 0 | 0 | 204 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | OCPServerHardwareManagement | 1.0.0 | 24 | 0 | 19 | 2 |
| Dell PowerEdge XE9680 | OCPNeocloudAccelerator | OCP_UBB_BaselineManagement | 2.0.0 | 3,513 | 0 | 344 | 149 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudServiceCore | OCP Service Baseline | 1.0.0 | 465 | 0 | 23 | 164 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudServiceCore | OCPBaselineHardwareManagement | 1.1.0 | 840 | 1 | 14 | 70 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudServiceCore | OCPNeocloudServiceCore | 0.6.0 | 327 | 0 | 0 | 543 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudServiceCore | OCPServerHardwareManagement | 1.0.0 | 51 | 0 | 16 | 2 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudPlatform | OCP Service Baseline | 1.0.0 | 465 | 0 | 23 | 164 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudPlatform | OCPBaselineHardwareManagement | 1.1.0 | 840 | 1 | 14 | 70 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudPlatform | OCPNeocloudPlatform | 0.6.0 | 2,570 | 0 | 10 | 365 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudPlatform | OCPNeocloudServiceCore | 0.6.0 | 327 | 0 | 0 | 543 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudPlatform | OCPServerHardwareManagement | 1.0.0 | 51 | 0 | 16 | 2 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | OCP Service Baseline | 1.0.0 | 257 | 0 | 21 | 164 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | OCPBaselineHardwareManagement | 1.0.1 | 538 | 1 | 14 | 61 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | OCPNeocloudAccelerator | 0.6.0 | 13,070 | 0 | 28 | 4,338 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | OCPNeocloudServiceCore | 0.6.0 | 84 | 0 | 0 | 333 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | OCPServerHardwareManagement | 1.0.0 | 40 | 0 | 16 | 2 |
| Lenovo ThinkSystem SR680a V3 | OCPNeocloudAccelerator | OCP_UBB_BaselineManagement | 2.0.0 | 4,985 | 0 | 352 | 511 |

## Redaction

Identities were removed from every file. Firmware versions, metric values, timestamps and resource paths
were kept.

- Hostnames, FQDNs, domain names, LLDP neighbour names and descriptions, and NTP, DNS and directory
  server names were replaced with `host-redacted-NNNN`.
- IPv4 and IPv6 addresses were replaced with `ip-redacted-NNNN`. Unspecified addresses such as `0.0.0.0`
  and subnet masks were kept.
- Serial numbers, service tags, asset tags, license entitlement IDs, processor PPINs, WWNs and GUIDs
  were replaced with `id-redacted-NNNN`.
- MAC addresses and other colon-separated hardware addresses were replaced with `mac-redacted-NNNN`, and
  UUIDs with `uuid-redacted-NNNN`. Two well-known UEFI signature-owner GUIDs were kept. The Lenovo
  XCC reports GPU UUIDs in a shortened 8-4-4-4-8 form; those eight are `uuid-redacted-0046` to `0053`.
- Account names were replaced with `user-redacted-NNNN`, including names that appear inside audit-log
  message text. Vendor default names such as `USERID`, `ADMIN` and `root` were kept.
- Certificate bodies, certificate fingerprints and key material were replaced with `[REDACTED]`.

A value maps to the same placeholder in every file of every run set, so references between resources
still line up. Journal entry IDs on the two HGX platforms contain a 32-character boot identifier, which
was kept because it does not identify the hardware.

## Reading the results

- "Not tested" is the validator's SKIP result. It usually means the resource or property is absent, or a
  use case did not apply.
- The validator checks at most 20 entries for each log service.
- The validator could not read some resources, and the console output lists each one as `Could not access`.
  On the Supermicro unit, the read-only account received HTTP 403 on 18 resources in each 2026-12-14 run,
  including `Systems/1/Bios`, `Systems/1/SecureBoot` and the certificate collections. The other unreadable
  resources returned HTTP 404.
- One unit of each platform was tested, so a result describes that firmware combination and may differ on
  other firmware.
