# VulnGuard - Project Vision

## Vision

The vision of VulnGuard is to make it easier for individuals
and companies to identify potentially vulnerable software installed
on their systems.

By providing an early warning system (EWS), vulnguard aims to
strengthen society's resilience against cyberattacks and help
protect the confidentiality, integrity and availability of
information and systems.

## Problem Statement

The rapid development of AI, gives threat actors new tools
to exploit security vulnerabilities.

With today's information overload, it can be difficult
to know whether the software installed on a system
is vulnerable to attacks.

This is particularly challenging for those without dedicated
IT departments or cybersecurity expertise.

## Goals

- Provide a free and easy-to-use EWS.
- Identify potentially vulnerable software using the
  CISA Known Exploited Vulnerabilities (KEV) Catalog.
- Reduce the time between published security information
  and user awareness.
- Generate clear and understandable security reports.
- Help individuals and companies make informed decisions
  about security updates and how to reduce risks.
- Contribute to a more resilient society against
  cyberattacks and hybrid warfare.

## Target Audience

VulnGuard is primarily intended for individuals, organisations and
small to medium sized businesses without a dedicated IT-department.

## Security and Privacy

- Perform all analysis locally.
- Never share the list of installed software with third parties.
- Never make automated changes to the user's system.
- Leave decisionmaking to the user.

## Future Development

Today, VulnGuard checks only packages registered as installed in
dpkg. Plans for future versions include the following improvements.
- Detect software installed through other package managers, including
  pip and Flatpak, and explore ways to identify manual installations.
- Use package aliases, vendor information, affected versions and
  distribution patch data to reduce false positives and false negatives.
- Expand --help to explain common errors and how to resolve them,
  such as a missing dependency or a catalog download timeout.
- Implement scheduled scans and automatic notifications
  based on user preferences.
- Introduce AI-assisted analysis of security alerts,
  risk assessments and recommended actions.
- Explore the use of locally running AI agents to support
  early identification of security issues and contribute
  to faster patching.
