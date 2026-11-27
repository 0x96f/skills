# Skills

A collection of agent skills I've gathered from around the internet, modified to fit how I work, and use in my daily workflow.

Credit for the originals goes to their authors. Each skill lives in `skills/<name>/` with a `SKILL.md`, which Claude Code, Codex, and OpenCode all read.

## Install

Run the installer from the project you want the skills in. It asks which app to install for and whether to install for this project (the default) or for your user:

```sh
~/dev/skills/install.sh
```

Or skip the questions:

```sh
~/dev/skills/install.sh --target all --global          # every skill, every app, for your user
~/dev/skills/install.sh -t claude feature-dev          # one skill (plus what it needs) in this project
~/dev/skills/install.sh --help                          # all options
```

It copies the files and creates any missing folders. Re-run it after pulling this repo to update an install. If an entry already exists and differs, it asks before replacing it, and backs up the old version to `~/.skills-backup/` first. `--force` replaces without asking.

| App         | Skills (project / global)               | Agents (project / global)                          |
| ----------- | --------------------------------------- | -------------------------------------------------- |
| Claude Code | `.claude/skills/` / `~/.claude/skills/` | `.claude/agents/` / `~/.claude/agents/`            |
| Codex       | `.agents/skills/` / `~/.agents/skills/` | none                                               |
| OpenCode    | `.agents/skills/` / `~/.agents/skills/` | `.opencode/agents/` / `~/.config/opencode/agents/` |

## Agents

`agents/` holds read-only subagent definitions for `code-explorer`, `code-architect`, `code-reviewer`, and `architecture-scout`. `feature-dev` hands work to the first three. `docs-writer` uses `code-explorer` for research and fact-checking. `architecture-review` (based on Matt Pocock's `improve-codebase-architecture`) uses `architecture-scout` to find shallow modules and `code-architect` to compare alternative interfaces, then hands the chosen design to `feature-dev` if it is installed. The installer adds them alongside their skills. Without them, these workflows fall back to general-purpose subagents that are only told to stay read-only.

## Credits

These skills are modified versions of work by:

- **[waybarrios](https://github.com/waybarrios)**, from [opencode-power-pack](https://github.com/waybarrios/opencode-power-pack): `code-architect`, `code-explorer`, `code-reviewer`, `feature-dev`, and `security-review`. The first four derive from Anthropic's [claude-plugins-official](https://github.com/anthropics/claude-plugins-official) (Apache-2.0), and `security-review` from Anthropic's [claude-code-security-review](https://github.com/anthropics/claude-code-security-review) (MIT).
- **[mattpocock](https://github.com/mattpocock)**, from [skills](https://github.com/mattpocock/skills): `architecture-review` and `architecture-scout`, based on `improve-codebase-architecture`.
- **[aicodeking](https://github.com/aicodeking)**, from [Fable-Cheap](https://github.com/aicodeking/Fable-Cheap): `lean-builds`.

Their licenses are in [`licenses/`](licenses/).

## License

MIT, see [`LICENSE`](LICENSE). The skills adapted from others keep their original licenses in [`licenses/`](licenses/).
