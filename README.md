# Hermes Coding Orchestra

> **Token-efficient multi-agent TDD workflow for the Hermes AI agent platform and little-coder.**
> Planning → Torvalds Challenge → Implementation → Review → Commit.

Inspired by [copilot-orchestra](https://github.com/ShepAlderson/copilot-orchestra)
and [linus-torvalds-skills](https://github.com/leopiney/linus-torvalds-skills),
rebuilt for [Hermes Agent](https://hermes-agent.nousresearch.com) and
[little-coder](https://github.com/itayinbarr/little-coder) with
per-role model routing for radical token efficiency.

## Why This Exists

AI coding agents are powerful but expensive. Running every step through a
frontier model burns tokens on boilerplate and simple changes. This orchestra:

- **Routes MEDIUM/EASY implementation to local (free) models** — ~80% of phases
- **Reserves deepseek-v4-pro for planning, hard tasks, and reviews** — where quality matters
- **Uses deepseek-v4-flash for orchestration decisions** — cheapest API model for classification
- **Enforces TDD with RED→GREEN verification** — catches bad code before it's committed
- **Challenges plans with Torvalds-doctrine** — catches bad plans before code is written

## Architecture

```
User: "Add JWT auth to my Express API"
  │
  ▼
┌─────────────────────────────────────────────────────┐
│ CONDUCTOR (skill: coding-orchestra)                  │
│                                                      │
│  1. Creates git branch                               │
│  2. Delegates PLANNING → deepseek-v4-pro             │
│  3. Delegates TORVALDS CHALLENGE → deepseek-v4-pro   │
│  4. For each phase:                                  │
│     a. Grades difficulty → deepseek-v4-flash         │
│     b. Delegates IMPLEMENTATION → graded model       │
│     c. Delegates REVIEW → deepseek-v4-pro            │
│     d. Presents commit message, pauses for user      │
│  5. Generates completion report                      │
└─────────────────────────────────────────────────────┘
```

## Model → Role Mapping

| Role | Model | Cost/1M tokens | Why |
|------|-------|---------------|-----|
| Planner | `deepseek-v4-pro` | $1.74/$3.48 | Deep reasoning, big context |
| Orchestrator | `deepseek-v4-flash` | $0.14/$0.28 | Cheap classification |
| Torvalds Challenger | `deepseek-v4-pro` | $1.74/$3.48 | Critical thinking |
| Implementer (HARD) | `deepseek-v4-pro` | $1.74/$3.48 | Complex multi-file work |
| Implementer (MED/EASY) | `qwen-coding` (local) | $0/$0 | Free, good enough |
| Reviewer | `deepseek-v4-pro` | $1.74/$3.48 | Regression protection |

**Token impact**: With ~80% of phases graded MEDIUM/EASY, most implementation
tokens go through the free local model.

## Two Ways to Use It

### Option A: Hermes Native (this server)

The `coding-orchestra` skill runs inside Hermes. The Conductor uses `delegate_task`
to spawn subagents. Model selection depends on your Hermes session configuration.

```bash
# Install
cp -r skills/coding-orchestra ~/.hermes/skills/

# Use
# "Load the coding-orchestra skill. Add rate limiting to ~/git/my-project."
```

### Option B: little-coder (your MacBook)

The `coding-orchestra-littlecoder` skill spawns `little-coder` subprocesses with
per-role `--model` selection. Each subagent gets the right model for the job.

```bash
# 1. Install little-coder
npm install -g little-coder

# 2. Register your models
cp little-coder/models.json ~/.config/little-coder/models.json

# 3. Set env vars
export DEEPSEEK_API_KEY=***
export LLAMACPP_API_KEY=***
export LLAMACPP_BASE_URL=http://host.docker.internal:8080/v1
export LITTLE_CODER_PERMISSION_MODE=accept-all

# 4. Verify
little-coder --list-models
```

Then in Hermes (or manually from your terminal):

```bash
# Manual invocation
./little-coder/wrapper.sh planner ~/git/my-project \
  agents/planner.md "Research this codebase for JWT auth"

# Or use the Conductor skill in Hermes
# "Load the coding-orchestra-littlecoder skill. Add rate limiting to ~/git/my-project."
```

## Repository Structure

```
hermes-coding-orchestra/
├── README.md
├── LICENSE
├── .gitignore
├── models-orchestra.json              # Model → role mapping
├── skills/
│   ├── coding-orchestra/
│   │   └── SKILL.md                   # Conductor skill (Hermes native)
│   └── coding-orchestra-littlecoder/
│       └── SKILL.md                   # Conductor skill (little-coder edition)
├── agents/                            # Agent prompts (use with any coding agent)
│   ├── planner.md
│   ├── torvalds-challenger.md
│   ├── implementer.md
│   └── reviewer.md
├── little-coder/                      # little-coder integration
│   ├── models.json                    # Drop into ~/.config/little-coder/
│   ├── models-bridge.json             # Role → model ID mapping
│   └── wrapper.sh                     # Model-specific little-coder launcher
├── prompts/                           # Output format templates
│   ├── plan-format.md
│   ├── phase-complete-format.md
│   └── plan-complete-format.md
└── scripts/
    ├── create-branch.sh               # Create git branch for a task
    └── commit-phase.sh                # Commit a completed phase
```

## Using Agent Prompts Standalone

The `agents/` directory contains standalone agent prompts that work with:

### little-coder
```bash
little-coder --model deepseek/deepseek-v4-pro \
  --agent-import-path agents/planner.md \
  "Research this codebase for adding JWT authentication"
```

### OpenCode
```bash
opencode run --model deepseek/deepseek-v4-pro \
  -f agents/planner.md \
  "Research the codebase for adding JWT authentication"
```

### agy (Anthropic)
```bash
agy --model "deepseek-v4-pro" --dangerously-skip-permissions \
  --add-dir /path/to/project --print-timeout 5m \
  -p "$(cat agents/planner.md)

  Task: Add JWT authentication to the Express API."
```

### Claude Code
```bash
claude -p "$(cat agents/planner.md)

Task: Add JWT authentication to the Express API." \
  --model claude-sonnet-4-20250514 --max-turns 15
```

## The TDD Cycle (RED → GREEN)

Every phase follows this exact sequence:

```
1. Write tests → verify: tests FAIL (RED)
2. Write minimal code → verify: tests PASS (GREEN)
3. Run full test suite → verify: no regressions
4. Lint/format → verify: clean
```

The RED phase is non-negotiable. If tests pass on first run, the implementation
is rejected — the implementer skipped writing proper failing tests.

## Torvalds-Doctrine Plan Review

Before any code is written, the plan is challenged against:

- **Data Supremacy**: Is the data structure the design?
- **Simplicity First**: Is this the simplest approach?
- **Surgical Changes**: Touching only what must be touched?
- **Show Me the Proof**: Is every phase verifiable?
- **Do Not Break Userspace**: No regressions, no silent API changes?

If the plan is "bogus shit," it gets sent back for revision.

## Difficulty Grading Rubric

| Scope | Complexity | Risk | Grade |
|-------|-----------|------|-------|
| 1 file | Mechanical | None | **EASY** → `qwen-coding` |
| 1-2 files | Standard | Some | **MEDIUM** → `qwen-coding` |
| 2-3 files | Complex | Some | **MEDIUM/HARD** → graded case-by-case |
| 4+ files | Any | Any | **HARD** → `deepseek-v4-pro` |
| Any | Architecture/Threading | Shared state | **HARD** → `deepseek-v4-pro` |

## License

MIT — see [LICENSE](./LICENSE).

## Credits

- [copilot-orchestra](https://github.com/ShepAlderson/copilot-orchestra) by Shep Alderson — the original multi-agent TDD workflow
- [linus-torvalds-skills](https://github.com/leopiney/linus-torvalds-skills) by leopiney — the Torvalds-doctrine skill
- [little-coder](https://github.com/itayinbarr/little-coder) by Itay Inbar — the pi-based coding agent for local models
- [Hermes Agent](https://hermes-agent.nousresearch.com) by Nous Research — the agent platform this is built for
