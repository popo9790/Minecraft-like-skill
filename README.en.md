# Minecraft skill

[English](README.en.md) | [繁體中文](README.md)

Minecraft commands, brought into Claude Code.

| Command | What it does |
|---|---|
| `/gamemode <mode>` | Changes how Claude works |
| `/difficulty <level>` | Sets how strict Claude is when reviewing |
| `/summon <mob> [task]` | Summons a mob (a subagent) to do a job |
| `/xp` | Shows your usage as an XP bar, health and hunger |

> The skills' instructions and in-game messages (like `已召喚新的 狼`, "Summoned new Wolf") are written in Traditional Chinese. Claude still understands commands and tasks in any language.

## Install

```bash
./install.sh
```

The script symlinks each skill in `skills/` into `~/.claude/skills/`, so edits you make here take effect right away. If something with the same name already exists in `~/.claude/skills/`, it is skipped, never overwritten.

To uninstall:

```bash
./install.sh --uninstall
```

This removes only the links that point back to this folder.

Start a new session after installing for the commands to show up. Run `./install.sh --help` for usage; a mistyped argument stops the script instead of running an install.

## /gamemode

| Mode | Behavior |
|---|---|
| `survival` / `0` | States a plan before each step and waits for your OK |
| `creative` / `1` | Gets the whole job done and reports once at the end. Still asks before anything irreversible: deleting, pushing, publishing |
| `adventure` / `2` | Can read files and run tests and builds, but doesn't edit source files; proposed changes come back as diffs |
| `spectator` / `3` | Look, don't touch: only reads and explains |

With no argument, it only tells you the current mode and changes nothing. If no mode has been set, it reports "not set", which is Claude's usual way of working.

> `creative` only changes how Claude works. It does not touch the app's permission settings, so permission prompts still appear.

## /difficulty

| Level | Behavior |
|---|---|
| `peaceful` / `0` | Only flags things that will actually break, in a gentle tone |
| `easy` / `1` | Bugs plus obvious problems |
| `normal` / `2` | A regular code review |
| `hard` / `3` | Line by line, every point tagged 🔴🟡⚪ |
| `hardcore` | Hidden level: as strict as hard, and Claude must actually verify its own work before saying it's done |

This only affects how strict Claude is when giving feedback. A low difficulty doesn't lower the quality of what Claude writes itself.

## /summon

| Mob | Job |
|---|---|
| `villager` | Researches a topic, reports a conclusion with sources |
| `allay` | Finds files, functions or information (read-only) |
| `iron_golem` | Runs tests, builds and linters, reports what's broken |
| `wolf` | Reviews uncommitted changes (or the latest commit if there are none), at the strictness set by `/difficulty` |
| `creeper` | Tries to break your code with weird inputs and edge cases, working only on a temporary copy and never contacting outside services |

```
/summon villager compare Vite and Webpack
/summon allay where is the login logic
/summon iron_golem
/summon creeper
```

The iron golem, wolf and creeper find their own work if you don't give them a task. The villager and allay will ask what you want them to do.

`/summon` follows the current `/gamemode`: in survival it asks before summoning the iron golem or creeper, and in spectator those two can't be summoned.

Each summon starts by drawing the mob's 8×8 pixel face in the chat. In the Claude desktop app it's drawn as an image with no gaps between the squares. Where there's no drawing tool, such as the plain command line, it's built from emoji squares instead.

To change how a mob looks, edit the grids or colors in `tools/build_mobs.py`, then run `python3 tools/build_mobs.py` to regenerate `skills/summon/mobs/*.svg`.

## /xp

Draws your usage as the status bar at the bottom of the game screen, in two lines:

| In the game | Means |
|---|---|
| XP level | How much of this session's context is used, in percent (10.9% used is level 10, a full context is level 100) |
| XP bar | Progress to the next level, with the level number in the middle of the bar |
| ❤️ Health | What's left of your weekly limit |
| 🍗 Hunger | What's left of your 5-hour limit |

An extra warning line appears when the context is about to auto-compact or a limit is nearly used up. Usage is read from the Claude desktop app. On the plain command line it can't be read, and it will point you to the built-in `/context` instead.

## How long settings last

`/gamemode` and `/difficulty` settings live only in the current conversation. A new session or `/clear` resets them to the defaults; when a conversation is auto-compacted, Claude tries to keep the current settings in the summary.

## Layout

```
skills/
  gamemode/SKILL.md
  difficulty/SKILL.md
  summon/SKILL.md
  summon/mobs/*.svg     mob pixel art
  xp/SKILL.md
install.sh
tools/build_mobs.py     generates the pixel art
```

Each skill is a single `SKILL.md`: the frontmatter at the top holds its name and description, and the rest is instructions for Claude. `disable-model-invocation: true` means a command only runs when you type it yourself; Claude won't switch modes on its own.

## Ideas for more commands

`/tp` (jump to a project folder), `/locate` (find something), `/give` (generate a template file), `/kill` (stop background tasks), `/weather clear` (clean up temp files), `/seed` (a random side-project idea).
