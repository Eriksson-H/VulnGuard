# VulnGuard – Agent Guidelines

## Project Overview

VulnGuard is a Bash tool designed to compare installed software
against the CISA Known Exploited Vulnerabilities (KEV) Catalog.

The goal is to identify potential vulnerabilities and generate
a readable text report.

Read `README.md`, `VISION.md` and relevant project files
before making changes.

## Project Structure

- `vulnguard.sh` – Main Bash script.
- `README.md` – Project documentation and usage.
- `AGENTS.md` – Instructions for AI agents.
- `VISION.md` – Long-term project goals and direction.
- `opencode.json` – OpenCode permissions and restrictions.
- `skills/` – Reusable Agent Skills for security reviews and test verification.
- `.github/workflows/security.yml` – Automated security checks.
- `screenshots/` – Screenshots and testing evidence.

## Coding Standards

- Use Bash as the primary programming language.
- Write code, comments and documentation in English.
- Follow the existing Bash coding style.
- Use four spaces for indentation in Bash scripts.
- Use descriptive variable and function names.
- Use descriptive variable and function names.
- Use `local` for function-specific variables.
- Prefer `[[ ... ]]` over `[ ... ]` for conditional tests.
- Prefer `printf` for formatted or dynamic output.
- Quote variable expansions where appropriate.
- Quote variable expansions where appropriate.
- Keep the code simple and readable.
- Avoid unnecessary dependencies.
- Explain complex commands and regular expressions.
- Validate input and handle errors with meaningful exit codes.
- Send error messages to stderr.

### Bash Example

Good practice:

```bash
cat -- "$file"
```

Bad practice:

```bash
cat $file
```

## Security Guidelines

- Never expose or commit passwords, tokens or API keys.
- Never send the local software inventory to external services.
- Treat downloaded data as untrusted input.
- Validate downloaded JSON before processing it.
- Never execute downloaded content as shell commands.
- Do not modify system configurations or installed packages.
- Never run commands using sudo.
- Do not report a potential match as a confirmed vulnerability
  without sufficient evidence.
- Never report a successful scan if data collection failed.

## Development Workflow

- Keep each change focused on one GitHub issue.
- Review the issue and its acceptance criteria before starting.
- Work on a separate branch.
- If working on `main`, ask before creating a new branch.
- Ask for approval before editing files, adding dependencies
  or changing GitHub Actions workflows.
- Make small commits with descriptive commit messages.
- Ask for approval before committing or opening a pull request.
- Never push commits or merge pull requests.

## Testing Requirements

After modifying `vulnguard.sh`, run:

- `bash -n vulnguard.sh`
- `shellcheck vulnguard.sh`

When testing command-line arguments, run and verify:

- `./vulnguard.sh --help` displays usage information
  and exits with code 0.
- `./vulnguard.sh --version` displays the current version
  and exits with code 0.
- `./vulnguard.sh --invalid` reports an error on stderr
  and exits with code 2.
- Missing or invalid input is handled without
  unexpected crashes.

For all changes:

- Test the relevant acceptance criteria.
- Compare expected and actual results.
- Report failed, incomplete or skipped tests.
- Never claim that a test passed without supporting evidence.
- Never remove a failing test or disable a security check
  to make the pipeline pass.

## Agent Skills

The following reusable Agent Skills are available
in the `skills/` directory:

- `security-review` – Perform static security reviews
  of Bash scripts and identify potential security risks.
- `test-verification` – Verify functionality, acceptance
  criteria and test results through actual testing.

### Usage

- Load the relevant skills using the built-in skill tool.
- Follow the instructions in the corresponding `SKILL.md`.
- When both skills apply, run `security-review` before
  `test-verification` to review the code before execution.
- Apply `security-review` when creating or modifying Bash scripts.
- Apply `test-verification` before reporting a task as complete
  or preparing a pull request.
- Document which skills were applied, their findings and how
  the results were verified in the pull request.
- Mark non-applicable checks as N/A and explain why.
- If a skill conflicts with the instructions in `AGENTS.md`,
  follow `AGENTS.md`.

## Human Review

- Explain proposed changes before implementing them.
- Explain important technical decisions in simple terms.
- Clearly report security risks and unresolved issues.
- Allow the developer to review and verify all changes.
- Leave final approval and merging to the developer.

## AI Disclosure

For OpenCode-assisted commits, add the following line after
a blank line in the commit message. Replace `<model>` with
the actual model name.

`Assisted-by: OpenCode (<model>)`

Label AI-assisted issues and pull requests `ai-assisted`
and name the model used.

Each pull request must document:

- The purpose of the changes.
- Who created the pull request.
- How AI contributed to the implementation.
- Which tests were performed before opening the pull request.
- Which Agent Skills were applied.
- Expected and actual test results.
- How the developer verified the results.
- Any unresolved issues or failed checks.

State explicitly if no AI assistance or Agent Skills were used.
