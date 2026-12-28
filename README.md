# VulnGuard

VulnGuard is a Bash script designed to search for known
software vulnerabilities using the CISA Known Exploited
Vulnerabilities (KEV) Catalog.

> Project status: Under development

For more information about the project's long-term goals
and future development, see [VISION.md](VISION.md).

## Usage

Run the script from the project directory.

```bash
./vulnguard.sh
```

The current implementation displays a welcome message
when executed without arguments.

## Command-Line Options

| Option | Description |
|--------|-------------|
| `--help` | Display help information |
| `--version` | Display the current script version |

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

```text
VulnGuard v0.1.0

A Bash-based vulnerability lookup tool.

Usage: ./vulnguard.sh [OPTION]

Options:
  --help       Display help information
  --version    Display script version

Without arguments, display a welcome message.
```

## Exit Codes

| Exit code | Description |
|-----------|-------------|
| `0` | Successful execution |
| `2` | Invalid command-line usage |

Error messages are written to standard error (stderr).
Normal output is written to standard output (stdout).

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

