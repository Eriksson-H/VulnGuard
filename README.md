# VulnGuard

VulnGuard is a Bash script that compares installed packages
with products in the [CISA Known Exploited Vulnerabilities (KEV) Catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog).

## Purpose and Goals

VulnGuard helps individuals and small organisations decide which software
to check for security updates. It downloads the public catalog over HTTPS
and compares product names locally. Your package list stays on your computer.

The goal is to give you a short list of potential matches to investigate.
VulnGuard does not install updates or change system settings.
See [VISION.md](VISION.md) for the project's long-term goals.

## Flowchart

```mermaid
flowchart TD
    A([Start]) --> B{Command-line arguments?}

    B -->|--help| C[Display help]
    B -->|--version| D[Display version]
    B -->|Invalid arguments| E[Display error]
    B -->|No arguments| F[Check dependencies and operating system]

    C --> Z([Exit 0])
    D --> Z
    E --> X([Exit 2])

    F --> G{Valid environment?}
    G -->|No| Y([Exit 1])
    G -->|Yes| H[Collect installed packages]

    H --> I[Download CISA KEV Catalog]
    I --> J{Valid catalog?}

    J -->|No| Y
    J -->|Yes| K{Older than 30 days?}

    K -->|Yes| L[Display warning]
    K -->|No| M[Match installed packages]
    L --> M

    M --> N[Display scan results]
    N --> O[Save text report]

    O --> P{Report saved?}
    P -->|No| Y
    P -->|Yes| Z

    H -->|Collection failed| Y
    I -->|Download failed| Y
    M -->|Matching failed| Y
    N -->|Output failed| Y
```

## System Requirements

VulnGuard v0.2.0 supports Kali Linux only for scans. It checks for 'ID=kali' in '/etc/os-release'. Other Linux distributions, Windows and
macOS are unsupported. If you run Kali in a virtual machine or under WSL,
the scan covers only that Kali environment. 

VulnGuard checks packages that dpkg lists as installed, including those
installed with apt. It misses software installed outside dpkg, such as
Python packages installed only with pip, Flatpak apps and manually
unpacked programs.

A scan requires an internet connection,
an accurate system clock and permission to save reports next to the script.
You can run it as a regular user without an API key.

| Package | Purpose |
| --- | --- |
| `bash` | Run the script and compare package names |
| `grep` | Check that the operating system is Kali Linux |
| `dpkg` | List installed packages and versions with `dpkg-query` |
| `curl` | Download the KEV catalog |
| `jq` | Validate the JSON data and extract product information |
| `coreutils` | Locate the script and save reports using `realpath`, `mkdir`, `stat` and `mktemp` |

## Installation

Clone the repository into a directory you control and check the version.

```bash
git clone https://github.com/Eriksson-H/VulnGuard.git
cd VulnGuard
./vulnguard.sh --version
```

If you get `Permission denied` because the script lacks execute permission,
make it executable for your user and try again.

```bash
chmod u+x vulnguard.sh
./vulnguard.sh --version
```

VulnGuard uses the `jq` programming language to validate
and process JSON data from the CISA KEV Catalog. Run `jq --version` to check
whether it is installed. If the command is missing, install it on Kali Linux.

```bash
sudo apt update
sudo apt install jq
jq --version
```

You only need administrator privileges to install packages. Run VulnGuard
as your regular user.

## Usage

Run the script without arguments to start a scan.

```bash
./vulnguard.sh
```

VulnGuard checks the required commands, reads the installed packages and
downloads the KEV catalog. It displays the results in the terminal before
saving a new text file in `reports/` next to the script.

The last line of a successful scan shows the report path. To list reports
with the newest first, run this command from the project directory.

```bash
ls -lt reports/
```

## Command-Line Options

Both options work offline. Use one option at a time.

| Option | Description |
|--------|-------------|
| `./vulnguard.sh --help` | Display help information |
| `./vulnguard.sh --version` | Display the current script version |

The script currently accepts a maximum of one argument.

### Display help information

```bash
./vulnguard.sh --help
```

### Display version information

```bash
./vulnguard.sh --version
```

## Example Output

![VulnGuard scan results on Kali Linux](screenshots/vulnguard-scan.png)

An example scan on Kali Linux produced the following results.

```text
Installed packages: 3057
Potential package/CVE matches: 28
```

**The 28 matches represent 28 distinct package and CVE pairs.**
One package can appear several times if the catalog lists more than one
CVE for that product. Each result includes the installed version and
architecture, vendor, product, CVE ID and vulnerability title.

To investigate a match, look up the CVE ID in the vendor's security
advisory and check whether your distribution has already patched the
installed package.

## Exit Codes

Run `echo $?` immediately after the script to check the exit code.
Results go to standard output. Warnings and errors go to standard error.

By default, the terminal shows both scan results (stdout) and warnings
or errors (stderr). The report includes the results and catalog date.
VulnGuard sends warnings and errors only to stderr.
If saving fails, the results may still be visible in the terminal.

| Exit code | Description |
|-----------|-------------|
| `0` | Successful execution |
| `1` | An operation failed, such as a dependency check, download or report write |
| `2` | Invalid command-line usage |

## Security and Limitations

Download limits. VulnGuard gives curl 10 seconds to connect and
60 seconds in total, including connection time. The download limit is
20,971,520 bytes (approximately 21 MB).

Memory usage. jq loads the entire catalog into RAM to validate and
group the records. Bash also keeps the package list and processed records
in memory. The scan can use more RAM than the size of the download.

Matching. VulnGuard compares whole package names with lowercase KEV
product names. It also checks two specific mappings, Mozilla Firefox to
firefox-esr and Apache HTTP Server to apache2.
- False positives. A product name can match even when Kali has already
  patched the installed version. VulnGuard displays the version but does
  not check whether the CVE affects it.
- False negatives. Different package and product names can hide a match.
  VulnGuard also skips direct name matches when multiple vendors in the
  catalog share a product name. This can hide a relevant CVE.
KEV covers only a subset of known vulnerabilities. Zero matches do not
guarantee that the system is safe.

Catalog age. The report shows when CISA released the catalog.
VulnGuard warns you and continues if the catalog is more than 30 days old.
It stops if the release date is missing, invalid or in the future.

Report privacy. Reports contain package names and versions. VulnGuard
creates the report directory with permissions 700 and files with 600.
Git ignores reports/ by default. Review reports before sharing them.

Trusted directory. Run VulnGuard from a directory other users cannot
modify. Anyone with write access to the project directory could replace
the report directory between the permission check and the file write.

Incomplete reports. A write failure or interruption can leave an empty
or incomplete file in reports/. Only use reports from successful scans.

## Agent Skills

VulnGuard includes two reusable Agent Skills to support
AI-assisted development and human verification.

| Skill | Purpose |
|-------|---------|
| [Security Review](skills/security-review/SKILL.md) | Review Bash code for potential security risks. |
| [Test Verification](skills/test-verification/SKILL.md) | Verify functionality, acceptance criteria and test results. |

Both skills are configured through `opencode.json`
and follow the project guidelines in [AGENTS.md](AGENTS.md).

All findings and test results require independent
developer verification.

The [GitHub Actions workflow](.github/workflows/security.yml) runs
ShellCheck, Gitleaks and zizmor on pull requests to `main`.

