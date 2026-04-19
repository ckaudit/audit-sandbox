# Audit Sandbox

One-click GitHub repo audit in an isolated Codespace.

## Usage

1. Click the green `<> Code` button → `Codespaces` tab → `Create codespace on main`
2. Wait ~2 min for tools to install
3. In terminal: `./audit.sh https://github.com/some/repo`
4. Review the report
5. Close & delete codespace when done

## Manual exploration (if needed)

```bash
cd /tmp/audit/<repo-name>
# explore files...
# NEVER run `npm install` without --ignore-scripts
# NEVER run the project's code unless you've read it fully
```
