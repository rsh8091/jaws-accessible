# Project instructions

- Keep all project work inside the sandbox, including builds and tests. When the user requests a commit or push, Git staging, committing, and pushing the requested changes may run outside the sandbox if necessary. This exception applies only to Git operations.
- Keep Exit as the last numbered choice in the accessible main menu. Insert new main-menu features immediately before Exit and update its number, help, and tests.

- Always build the game to `bin\HELLO.exe`.
- Never create a second, alternate, temporary, or test executable.
- If `bin\HELLO.exe` is locked, identify the process holding it. Stop a stale automated test process; if it is the user's interactive game, wait for the user to close it before rebuilding.
- When fixing a user-facing issue, update Accessibility Help to explain any changed controls or behavior. Keep numbered menu choices primary and typed commands optional.
