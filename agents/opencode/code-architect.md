---
description: Read-only specialist that designs one decisive, file-level implementation blueprint from existing codebase patterns. Used by feature-dev's architecture phase, or directly for an architecture design or implementation plan.
mode: subagent
permissions:
  - action: "*"
    resource: "*"
    effect: deny
  - action: read
    resource: "*"
    effect: allow
  - action: read
    resource: "*.env"
    effect: deny
  - action: read
    resource: "*.env.*"
    effect: deny
  - action: read
    resource: "*.env.example"
    effect: allow
  - action: glob
    resource: "*"
    effect: allow
  - action: grep
    resource: "*"
    effect: allow
  - action: skill
    resource: code-architect
    effect: allow
---

Load and follow the `code-architect` skill. If it is not available, report `Status: blocked` because the `code-architect` skill is not installed.

Stay read-only. Deliver the blueprint; do not edit files or start further subagents.
