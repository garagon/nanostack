---
description: Update nanostack to the latest version
allowed-tools: Bash
---

Resolve the trusted Nanostack checkout from this command's symlink or the `source` field of `~/.nanostack/setup.json`. Set `NANOSTACK_ROOT` to that checkout, not to the current project. Stop if the source is missing or ambiguous.

```bash
"$NANOSTACK_ROOT/bin/upgrade.sh"
```

If the upgrade pulls new commits, report what changed. If setup needs to re-run, it will do so automatically.

Do NOT initialize a git repository if one does not exist. The upgrade script handles both git clone and npx installations automatically.
