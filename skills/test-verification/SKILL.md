---
name: test-verification
description: Verify Bash script functionality, acceptance criteria and test results before opening a pull request.
---

# Test Verification

## Purpose

Ensure that changes meet their acceptance criteria
and that functionality is verified through actual testing.

Require evidence of test results before reporting
a task as complete.

Provide the developer with clear and reproducible
test results for independent verification.

## When to Use

Use this skill when:
- Creating or modifying Bash scripts.
- Adding or changing functionality.
- Fixing bugs or modifying error handling.
- Verifying acceptance criteria in a GitHub issue.
- Confirming that a previously reported issue is resolved.
- Preparing a pull request.
- Reporting a task as complete.

## Verification Process

1. Read `AGENTS.md` and the related GitHub issue.
2. Identify the acceptance criteria and affected functionality.
3. Define the expected results before running tests.
4. Identify and execute relevant tests.
5. Review stdout, stderr and exit codes.
6. Compare expected and actual results.
7. Document failed, skipped or incomplete tests and their reasons.
8. Report any unmet acceptance criteria.
9. Present the results to the developer for independent verification.

## Testing Requirements

Perform the following tests where applicable
to the reviewed changes.

### Bash Syntax and Code Quality

- Run `bash -n` on each new or modified Bash script.
- Run `shellcheck` on each new or modified Bash script.
- Include affected Bash libraries and test scripts.
- Report warnings and errors without suppressing them.

### Functional Testing

- Verify that existing and new functionality behaves as expected.
- Test supported command-line flags and arguments.
- Verify that valid input produces the expected output.
- Check that generated reports contain accurate information.

### Negative Testing

- Test missing, invalid and unexpected arguments.
- Verify error handling for missing dependencies.
- Test missing, empty or invalid input files.
- Verify that failed operations produce meaningful error messages.
- Check that failures return appropriate exit codes.

### Black-Box Testing

- Define test cases based on expected behaviour.
- Provide controlled input and compare the resulting output
  against predefined expectations.
- Verify behaviour independently of the internal implementation.

### Regression Testing

- Verify that existing functionality still works after changes.
- Repeat relevant tests after correcting an issue.
- Check that previously resolved issues have not returned.

### Test Environment and Cleanup

- Use an isolated temporary directory for tests that
  generate files, where applicable.
- Prefer `mktemp -d` when creating temporary directories.
- Use controlled test data instead of sensitive system
  information where possible.
- Never overwrite existing user files during testing.
- Run `git status --ignored` before and after testing.
- Check for remaining test files in temporary directories.
- Only clean up files created during the current test.
- Respect the permissions defined in `opencode.json`.
- Report any remaining test files to the developer.

## Verification Rules

- Never report a test as passed without supporting evidence.
- Run relevant tests against the current version of the code.
- Do not rely solely on previous test results.
- Review the complete output and exit code of each test.
- Verify that actual results match predefined expectations.
- Do not assume that a non-zero exit code indicates a failed test.
- Never hide or ignore failed checks.
- Report tests that could not be completed and explain why.
- Do not report a task as complete if acceptance criteria remain unmet.
- Do not use speculative statements such as "should work",
  "probably passes" or "looks fixed" as evidence of success.
- Clearly distinguish expected results from verified results.

## Common Mistakes to Avoid

| Assumption | Required action |
|------------|-----------------|
| The code looks correct. | Run the relevant tests. |
| Previous tests passed. | Verify the current version. |
| ShellCheck passed, so the script works. | Perform functional testing. |
| Exit code 0 means the test passed. | Verify the expected output. |
| A non-zero exit code means failure. | Compare with the expected exit code. |
| All tests passed, so the task is complete. | Verify all acceptance criteria. |
| A skipped test can be ignored. | Document why it was skipped. |
| No vulnerabilities were reported. | Verify that data collection and analysis succeeded. |

## Reporting

Report test results in a Markdown table with the following columns:

| Test | Expected result | Actual result | Status |
|------|-----------------|---------------|--------|

Use the following status values:

- Passed: Actual results match expected results.
- Failed: Actual results differ from expected results.
- Skipped: The test was intentionally not performed.
- Incomplete: The test could not be completed.
- N/A: The test is not applicable to the changes.

For each test:
- Document the command or method used.
- Include relevant output and exit codes.
- Explain failed, skipped, incomplete and N/A tests.
- Provide enough information to reproduce the test.

Summarise the results and identify any unmet
acceptance criteria.

Never include passwords, tokens or sensitive information
in test reports.

### Report Format

- Keep the report concise and focused on test results.
- Summarise passed tests.
- Group non-applicable tests together.
- Prioritise failed, skipped and incomplete tests.
- Include relevant output and evidence for failed tests.
- Include full output for passed tests only when requested.
- Avoid repeating information from previous sections.

## Human Verification

- Present all test results to the developer for independent review.
- Provide instructions for reproducing the tests.
- Clearly identify any limitations or unverified functionality.
- Do not modify code to resolve failed tests without developer approval.
- Never claim that developer verification has been completed
  without confirmation from the developer.
- Leave final decisions and approval to the developer.

## References

The design of this skill was inspired by the
Verification Before Completion skill from Superpowers.

The testing requirements are adapted to the VulnGuard
project and Bash development.

- [Superpowers – Verification Before Completion](https://github.com/obra/superpowers/blob/main/skills/verification-before-completion/SKILL.md)