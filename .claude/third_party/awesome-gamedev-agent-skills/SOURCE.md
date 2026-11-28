# Source

The `.claude/skills/godot-*` folders are copied unchanged from
https://github.com/gamedev-skills/awesome-gamedev-agent-skills at commit
c6ca6c41c839b68319ffc08430b99ab768debc32 (2026-11-12), under the Apache License 2.0 (see LICENSE and NOTICE).

Copied: godot-gdscript, godot-nodes-scenes, godot-signals-groups, godot-ui-control,
godot-resources, godot-audio, godot-export, godot-gdscript-headless-testing.

Reviewed before copying: Markdown and GDScript only, plus one Python checker
(`godot-nodes-scenes/scripts/check_godot_project.py`) that uses the standard library,
only reads project files, and makes no network calls. No hooks, no MCP servers.
To update, copy a newer commit and review the diff first.
