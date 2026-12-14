# Run the neocloud Redfish validator on your fleet

This page is for neocloud operators who want to test their GPU servers against the draft OCP Neocloud
Redfish profiles (v0.6.0) and send the results to the workstream. One run checks one BMC, sends only GET
requests, and gives you a pass/warn/fail report for each profile.

## What you need

- A Linux or macOS host with Python 3, `git` and `curl`, and HTTPS access to the BMC. The validator
  takes the password on its command line, so use a host where other users cannot list your processes.
- A BMC account with the **ReadOnly** role. The script uses Basic auth, so it never opens a session (no
  POST) and never writes to the BMC.
- One unit of each platform you want to report on: one Supermicro HGX, one Dell XE9680, and so on.

```bash
git clone <this repository> neocloud-redfish && cd neocloud-redfish
python3 -m venv .venv && . .venv/bin/activate
pip install redfish_interop_validator==3.0.5      # pin it: 3.0.0 aborts on these profiles
```

## Run it

```bash
read -rsp 'BMC password: ' RF_PASSWORD; export RF_PASSWORD
RF_USER=readonly LABEL=supermicro-hgx-b200 tools/run-validator.sh all https://<bmc-address>
```

`all` runs the three profiles in turn and writes one report for each:

| Report directory | Profile | What it covers | Run it on |
|---|---|---|---|
| `OCPNeocloudServiceCore.v0_6_0` | Service plane | service root, sessions, accounts and roles, firmware inventory, eventing, logs; also pulls in the approved OCP Service Baseline, Baseline Hardware Management and Server profiles | every node |
| `OCPNeocloudPlatform.v0_6_0` | Host platform | power supplies, thermal, drives, DIMMs, CPUs, chassis containment | every node |
| `OCPNeocloudAccelerator.v0_6_0` | Accelerator | GPU processors, HBM ECC, PCIe errors and link width, throttling, NVLink ports, fabric, telemetry; pulls in OCP UBB Baseline Management 2.0.0 | GPU nodes |

For a CPU-only or storage node, run the first two profiles by name instead of `all`. An HGX node takes
the longest: the Accelerator profile alone makes 60,000 to 70,000 checks there. The validator samples 20 entries for each log service.

Reports land in `logs/<LABEL>/<profile>/<timestamp>/`: an HTML report, an Excel workbook and a debug log.
`logs/<LABEL>/run-info.txt` records the validator version, the profile commit and the options used.

## Read the results

- **Fail on a Mandatory item** means the BMC lacks something the Neocloud-Core floor needs. **Fail or
  warn on a Recommended item** is a Neocloud-Trusted gap.
- **Not tested** usually means the resource is absent, or a use case did not apply (for example, the
  accelerator checks on a node with no GPUs). It is not a pass.
- Some failures come from the **upstream OCP profiles** this family composes, not from the neocloud
  profiles. Each result row names its profile. Report these, but do not file them with your vendor:
  - `MessageId` or `Severity` missing on dump or journal entries under `Managers/*/LogServices`
    (OCP Service Baseline 1.0.0, OCP Baseline Hardware Management 1.0.1)
  - `FirmwareVersion`, `DateTime` or `UUID` missing on `HGX_FabricManager_0` (the same two profiles)
  - `MetricReport` missing on a disabled or OnChange MetricReportDefinition (OCP UBB Baseline Management 2.0.0)

  See `docs/PROFILES.md`, "Open items", for the full list.

## Send your results

1. **Strip identities.** Remove hostnames, IP addresses, serial numbers, service tags, MACs and UUIDs
   from all three files in each report directory. The debug log and the HTML report both record the BMC
   address and the user name. Keep firmware versions, metric values and resource paths.
2. **Add one row per platform**, in this format (the example is one HGX node, Accelerator profile):

   | Platform | Accelerators | BMC firmware | Redfish | NVIDIA HMC firmware | Pass | Warn | Fail | Not tested |
   |---|---|---|---|---|---:|---:|---:|---:|
   | Supermicro AS-A126GS-TNBR | 8× B200 180GB (HGX) | 01.11.04.03 | 1.22.2 | 26.04-1-ga38 | 47,788 | 0 | 466 | 15,634 |

   Give the counts for each profile. Read the Redfish version from `RedfishVersion` at `/redfish/v1/`,
   and write "no HMC managers exposed" if there is no `HGX_BMC_0` manager.
3. **Send** the zipped `logs/<LABEL>/` directories and the table to the OCP *Scaling AI Clusters at
   Neoclouds* workstream (opencompute.org/projects/scaling-ai-clusters-at-neoclouds), or open an issue
   on this repository.

No hardware to spare? `tools/run-validator.sh` also runs against a recorded BMC tree in DMTF mockup
layout. See `docs/evidence/recorded-tree-evidence.md`.
