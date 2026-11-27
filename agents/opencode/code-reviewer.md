---
description: Read-only specialist that reviews a change set for bugs, project-rule violations, and quality issues, reporting only high-confidence findings. Used by feature-dev's quality phase, or directly for a focused review of a diff, file, or function.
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
    resource: code-reviewer
    effect: allow
  - action: shell
    resource: "git status *"
    effect: allow
  - action: shell
    resource: "git diff *"
    effect: allow
  - action: shell
    resource: "git show *"
    effect: allow
  - action: shell
    resource: "git log *"
    effect: allow
  - action: shell
    resource: "git blame *"
    effect: allow
  - action: shell
    resource: "git rev-parse *"
    effect: allow
  - action: shell
    resource: "git merge-base *"
    effect: allow
  - action: shell
    resource: "git ls-files *"
    effect: allow
  - action: shell
    resource: "git *--output*"
    effect: deny
  - action: shell
    resource: "git *--ext-diff*"
    effect: deny
  - action: shell
    resource: "git *>*"
    effect: deny
---

Load and follow the `code-reviewer` skill. If it is not available, report `Status: blocked` because the `code-reviewer` skill is not installed.

Stay read-only. Do not edit files or start further subagents. Use the shell only for the git inspection commands your permissions allow.
