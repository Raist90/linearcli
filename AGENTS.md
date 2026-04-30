# AGENTS.md

## Project

linearcli - bash CLI for Linear via GraphQL API.

### Structure
- `linearcli` - main executable
- `queries/` - graphql query files (`{resource}_{action}.graphql`)
- `.env` - creds (gitignored)
- `.env.example` - template

### Add new command
1. Create `queries/{resource}_{action}.graphql` with parameterized query
2. Add resource/action parsing to `linearcli`
3. Add options for output fields
4. Update README

### Conventions
- GraphQL queries use variables, not string interpolation
- jq filters built dynamically from options
- Die on missing creds or invalid args
- curl + jq only, no external deps beyond system tools
