# linearcli — Coding Guidelines

## Structure

- `set -euo pipefail` at top — fail fast, no unbound vars, pipe errors surface
- All globals at top, `declare -r` (immutable)
- Only code running at global scope: `declare -r` globals + `main "$@"` call at bottom
- All logic inside functions
- `main()` orchestrates only: calls helpers in order, no logic inline

## Global Variables

- UPPER_CASE names
- `declare -r` not `readonly` — consistent style
- Quote all expansions to avoid word-split
- Portable path resolution (no GNU `readlink -m`):

```bash
declare -r PROGNAME=$(basename "$0")
declare -r PROGDIR=$(cd "$(dirname "$0")" && pwd)
declare -r ARGS="$@"
declare -r QUERIES_DIR="$PROGDIR/queries"
declare -r ENV_FILE="${ENV_FILE:-$PROGDIR/.env}"
```

## Functions

- Every logical unit is a function — even one-liners if it aids naming/readability
- All vars inside functions declared `local`
- Name params explicitly at top of function: `local filename=$1`
- Predicate helpers for clarity (`is_empty`, `has_state_filter`, etc.)

```bash
handle_list() {
    local state_filter=$1
    local fields=$2
    ...
}
```

## Argument Parsing

- `cmdline()` function handles all arg parsing
- Use `case`+`shift` for long opt support (no `getopts` translation hack)
- Sets vars consumed by `main()` dispatch

```bash
cmdline() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -f|--filter-state) ...
            ...
        esac
    done
}
```

## Conditionals & Tests

- `[[ ]]` always, never `[ ]`
- `(( ))` for arithmetic
- Named predicates over inline conditions when it aids reading

## Pipelines & Line Continuation

- Operators at **start** of continued line, indented
- One logical operation per line

```bash
# good
echo "$response" \
    | jq '.errors' >&2

# bad
echo "$response" | jq '.errors' | ...
```

## Output

- `printf` preferred over `echo` (portable, predictable)
- Errors to stderr: `printf 'Error: %s\n' "$msg" >&2`
- `usage()` via heredoc:

```bash
usage() {
    cat << EOF
usage: $PROGNAME <resource> <action> [options]
...
EOF
}
```

## Error Handling

- `die()` helper — print to stderr + exit 1
- Validate creds and file existence via named helpers
- Never silently continue on missing required input

```bash
die() {
    local msg=$1
    printf 'Error: %s\n' "$msg" >&2
    exit 1
}
```

## HTTP / GraphQL

- Single generic `graphql_request()` — takes query file path + variables JSON
- Always check `.errors` in response
- Return raw response; callers format output

## Testing (BATS)

- Mock HTTP via `mock_curl.sh` — never hit real API in tests
- Fixtures in `test/fixtures/`
- Test each helper function independently (the point of extracting functions)
- Follow BATS `@test` naming: `"resource action: scenario"`
