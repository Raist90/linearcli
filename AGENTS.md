# AGENTS.md

Terse like caveman. Technical substance exact. Only fluff die.
Drop: articles, filler (just/really/basically), pleasantries, hedging.
Fragments OK. Short synonyms. Code unchanged.
Pattern: [thing] [action] [reason]. [next step].
ACTIVE EVERY RESPONSE. No revert after many turns. No filler drift.
Code/commits/PRs: normal. Off: "stop caveman" / "normal mode".

Always use rg instead of grep whenever possible for searching text in files.

## Project

linearcli - bash CLI for Linear via GraphQL API.

### Structure
- `linearcli` - main executable
- `queries/` - graphql query files (`{resource}_{action}.graphql`, `{resource}_{action}_by_{param}.graphql`)
- `docs/coding-guidelines.md` - coding conventions (follow when writing/modifying `linearcli`)
- `.env` - creds (gitignored)
- `.env.example` - template
- `.gitignore` - ignores .env

### Add new command
1. Create `queries/{resource}_{action}.graphql` with parameterized query
2. Add resource/action parsing to `linearcli`
3. Add options for output fields
4. Update README

### Conventions
- Follow `docs/coding-guidelines.md` for all code style decisions
- GraphQL queries use variables, not string interpolation
- jq filters built dynamically from options
- Die on missing creds or invalid args
- curl + jq only, no external deps beyond system tools
- State filter shortcuts: todo→Todo, progress→In Progress, review→In Review, release→To Release
- `-f` without display opts defaults to `-a`
- `[[ condition ]] && action` forbidden with `set -e` — use `if/then/fi` instead

### Testing
- BATS (bats-core) with mocked HTTP (mock curl)
- `bats test/` runs 18 core feature tests
- Mocks in `test/mock_curl.sh`, fixtures in `test/fixtures/`
