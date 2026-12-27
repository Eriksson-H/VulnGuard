---
name: security-review
description: Review Bash code changes for security risks, unsafe practices and compliance with project security guidelines before opening a pull request.
---

# Security Review

## Purpose

Provide a consistent security review of Bash scripts
to identify potential security risks before changes
are merged into the main branch.

Report findings and recommendations to the developer
for independent verification.

## When to Use

Use this skill when:
- Creating or modifying Bash scripts.
- Reviewing code changes before opening a pull request.
- Modifying input validation, error handling or file handling.
- Introducing external dependencies or downloading data.

## Review Restrictions

- Perform a read-only security review.
- Perform static code analysis only.
- Leave functional testing to the `test-verification` skill.
- Do not modify, create or delete files.
- Do not execute untrusted code.
- Never expose passwords, tokens or API keys.
- Respect the permissions defined in `opencode.json`.
- Follow the security guidelines in `AGENTS.md`.

## Review Process

1. Read `AGENTS.md` and the related GitHub issue.
2. Review the acceptance criteria.
3. Identify changed files using Git.
4. Review the changes and their impact on existing functionality.
5. Perform the relevant security checks listed below.
6. Flag changes to security-related logic that lack relevant test coverage.
7. Document findings and recommendations.
8. Present the results to the developer.

### Git History

- Use `git status` to identify changed and untracked files.
- Use `git diff` to review unstaged changes.
- Use `git diff --staged` to review staged changes.
- Review relevant untracked files separately.
- Use `git log` and `git blame` when additional context
  is required.
- Check whether changes reintroduce previously
  resolved security issues.
- Identify affected functions and dependencies.

## Security Checks

### Input Validation and Bash Quoting

- Verify that user input is validated before processing.
- Check for missing, invalid or unexpected arguments.
- Verify that variable expansions are properly quoted.
- Check for unintended word splitting and filename expansion.
- Review the use of `IFS` when processing input.

### Command Injection

- Review the use of `eval`, `bash -c`, `sh -c`,
  `xargs` and `source`.
- Ensure untrusted input is never interpreted as shell code.
- Verify that command arguments are handled safely.
- Ensure downloaded content is never executed as shell code.

### Error Handling and Strict Mode

- Review the use of `set -euo pipefail`.
- Verify that command and pipeline failures are handled.
- Check for unintended use of unset variables.
- Verify that expected non-zero exit codes are handled correctly.
- Ensure error messages are written to stderr.
- Verify that failures return appropriate exit codes.

### Temporary Files and File Permissions

- Prefer `mktemp` when temporary files are required.
- Check for predictable temporary filenames.
- Verify that sensitive files have appropriate permissions.
- Review the use of `umask` where applicable.
- Verify that temporary files are cleaned up after execution,
  including when errors occur.
- Review the use of `trap` for cleanup.
- Check for unintended file overwrites.

### External Data and Dependencies

- Treat downloaded data as untrusted input.
- Verify that downloaded JSON is validated before processing.
- Check that HTTPS certificate verification is enabled.
- Verify that download failures are handled correctly.
- Check for missing or unnecessary dependencies.
- Review the use of external commands and `PATH`.
- Check for unnecessary administrative privileges.

### Sensitive Information and Privacy

- Check for exposed passwords, tokens and API keys.
- Ensure local software information is not shared externally.
- Verify that sensitive information is protected in reports,
  temporary files and logs.
- Ensure the script does not modify system configurations
  or installed software.

### Vulnerability Reporting

- Distinguish potential vulnerabilities from confirmed ones.
- Ensure failed scans are never reported as successful.
- Verify that missing or invalid security data does not
  produce misleading results.
- Ensure security reports provide clear and understandable
  information to the user.

## Common Mistakes to Avoid

| Assumption | Required action |
|------------|-----------------|
| The change is too small to review. | Assess its security impact. |
| ShellCheck passed, so the code is secure. | Review the application logic. |
| The input comes from a trusted source. | Validate external input. |
| Existing code must already be safe. | Review affected functionality. |
| The command worked previously. | Verify the current behaviour. |
| No findings means the code is secure. | Report review limitations. |

## Reporting

Report findings in a Markdown table with the following columns:

| Finding | File and line | Risk level | Recommended action |
|---------|---------------|------------|--------------------|

Classify findings according to their potential impact:

- High: May expose sensitive information, allow unintended
  command execution or cause significant security problems.
- Medium: May affect security, reliability or the accuracy
  of scan results under certain conditions.
- Low: Minor security concerns or opportunities to improve
  defensive coding practices.

For each finding:
- Explain the potential security risk.
- Provide supporting evidence from the reviewed code.
- Recommend an appropriate action.
- Explain how the developer can verify the finding.

Clearly state if no security issues were identified.

Document any checks that could not be completed and why.
Mark non-applicable checks as N/A and explain why.

Present the results without modifying project files.

### Report Format

- Keep the report concise and focused on relevant findings.
- Summarise successful and non-applicable checks in a short paragraph.
- Summarise passed checks instead of listing each one.
- Group non-applicable checks together.
- Prioritise findings, risks and recommended actions.
- Always include supporting evidence for each finding.
- Include detailed walkthroughs of safe code only when requested.
- Avoid repeating information from previous sections.

## Human Verification

- Present all findings to the developer for independent review.
- Allow the developer to verify each finding.
- Do not implement recommended changes without developer approval.
- Leave final decisions and approval to the developer.

## References

The design of this skill was inspired by the Differential
Review skill developed by Trail of Bits.

The security checks are adapted to the requirements
of the VulnGuard project and Bash development.

- [Trail of Bits – Differential Review](https://github.com/trailofbits/skills/blob/main/plugins/differential-review/skills/differential-review/SKILL.md)