category: Logs & Telemetry
script number: CFG-0802.001

# CFG-0802.001: auditd-baseline

## Project Summary
Deploys and validates baseline auditd rules monitoring identity files and privileged execve. Distributed as a named Git submodule (`submodules/CFG-0802.001-auditd-baseline`) within [`Kdacones94/Debian-Systemd-Example-Services`](https://github.com/Kdacones94/Debian-Systemd-Example-Services.git) for Debian 13 (Trixie).

## Package Dependencies
Required Debian packages for this submodule and runtime service:

| Package | Role & Purpose |
| :--- | :--- |
| `auditd` | Required runtime/tooling package for `CFG-0802.001` |
| `audispd-plugins` | Required runtime/tooling package for `CFG-0802.001` |
| `coreutils` | Required runtime/tooling package for `CFG-0802.001` |
| `gawk` | Required runtime/tooling package for `CFG-0802.001` |
| `systemd` | Required runtime/tooling package for `CFG-0802.001` |

## Directory Structure
```text
submodules/CFG-0802.001-auditd-baseline/
├── bin/
│   └── CFG-0802.001-auditd-baseline.sh          # Main idempotent administration script
├── systemd/
│   ├── CFG-0802.001-auditd-baseline.service     # Hardened oneshot systemd service unit
│   └── CFG-0802.001-auditd-baseline.timer       # Recurring systemd timer unit
├── metadata/
│   ├── manifest.json             # Submodule metadata and dependencies
│   └── MANIFEST.sha256           # SHA-256 checksums of repository files
├── .env.example                  # Default environment variable template
├── .gitignore                    # Git ignore patterns
├── CHANGELOG.md                  # Release changelog
├── LICENSE                       # MIT License
└── README.md                     # Submodule documentation
```

## File Descriptions & Target Locations
| Repository File | Installed Path on Debian | Purpose |
| :--- | :--- | :--- |
| `bin/CFG-0802.001-auditd-baseline.sh` | `/usr/local/sbin/CFG-0802.001-auditd-baseline.sh` | Idempotent Bash script (`0750`). |
| `systemd/CFG-0802.001-auditd-baseline.service` | `/etc/systemd/system/CFG-0802.001-auditd-baseline.service` | Hardened `oneshot` service (`0644`). |
| `systemd/CFG-0802.001-auditd-baseline.timer` | `/etc/systemd/system/CFG-0802.001-auditd-baseline.timer` | Recurring `systemd` timer (`*-*-* 00/6:00:00`, `0644`). |
| `.env.example` | `/etc/default/CFG-0802.001-auditd-baseline` | Configuration overrides (`0640`). |

## Setup Instructions
```bash
git submodule add https://github.com/Kdacones94/CFG-0802.001-auditd-baseline.git submodules/CFG-0802.001-auditd-baseline
sudo install -m 0750 bin/CFG-0802.001-auditd-baseline.sh /usr/local/sbin/
sudo install -m 0640 .env.example /etc/default/CFG-0802.001-auditd-baseline
sudo install -m 0644 systemd/CFG-0802.001-auditd-baseline.* /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now CFG-0802.001-auditd-baseline.timer
```
