# Lessons inbox

Lessons from real work, waiting for a skill retro (`skill-retro` skill). One line each:
`- YYYY-MM-DD · symptom · cause · rule · target` where target is a skill name, `CLAUDE.md`,
`guard` (a script or test can enforce it) or `drop`. This repo is public: no private names, places,
stops or schools. The retro moves each line into its target and deletes it here.
- 2026-11-28 · pre-push blocked a push from the home worktree ("School data missing"), and iPad installs from it with PUBLIC_BUILD=1 were missing the private school data · the worktree was set up without the private school data, and PUBLIC_BUILD=1 was then used for device installs too · run `make private` in every new worktree (private = not in git, never left out of a build); PUBLIC_BUILD=1 is for CI and public clones only · git-flow-delivery
- 2026-11-28 · a test and a PR body carried values read from the family's own data on the iPad · I checked the fix on the iPad with the family's own data and wrote the values I had just read there into the test and the PR text · tests and PR text use made-up dates; values seen on a real device or in private data never go into tracked files or publishing text · guard
