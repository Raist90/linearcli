# linearcli

Bash CLI for Linear. Consumes GraphQL API via curl + jq.

## Setup

```bash
cp .env.example .env
```

Edit `.env` with your Linear token and user ID:

```env
LINEAR_TOKEN=lin_api_...
LINEAR_USER_ID=your-user-id
```

Get token from Linear Settings → API → Create new personal API key.
Get user ID from Linear Settings → Account → Copy ID or via API.

## Testing

Uses [BATS](https://github.com/bats-core/bats-core) (Bash Automated Testing System) with mocked HTTP responses.

### Install BATS

```bash
brew install bats-core
```

### Run Tests

```bash
bats test/
```

Tests use mock curl to simulate API responses without real HTTP calls. 18 core features tested.

### Test Coverage

- Option parsing (`-t`, `-s`, `-u`, `-a`, `-f`)
- State name shortcuts (`todo`, `progress`, `review`, `release`)
- Default behaviors
- Error handling (missing .env, invalid options/resources)
- Issue get by ID (query routing, variable passing, field output)

## Usage

```bash
./linearcli <resource> <action> [options]
```

### Resources

| Resource | Alias | Description |
|----------|-------|-------------|
| issues   | i     | Issue operations |

### Actions

| Action | Description |
|--------|-------------|
| list   | List resources |
| `<id>` | Get issue details by ID (e.g. `ENG-123`) |

### Options

| Option | Long form | Description |
|--------|------------|-------------|
| `-t`   | `--title`  | Show title |
| `-s`   | `--state`  | Show state |
| `-u`   | `--url`    | Show URL |
| `-a`   | `--all`    | Show all fields (default) |
| `-f STATE` | `--filter-state STATE` | Filter by state (accepts: todo, progress, review, release, or exact name) |

**State name shortcuts:**

| Shortcut | Maps to |
|----------|---------|
| `todo` | `Todo` |
| `progress` | `In Progress` |
| `review` | `In Review` |
| `release` | `To Release` |

Note: When using `-f` without display options (`-t`, `-s`, `-u`, `-a`), it defaults to showing all fields.

## Examples

```bash
# List issues showing titles only
./linearcli i list -t

# List issues showing state only
./linearcli i list -s

# List issues showing title and state
./linearcli i list -t -s

# List issues with all fields (default)
./linearcli i list
./linearcli i list -a

# List only Todo issues (defaults to -a when no display option)
./linearcli i list -f todo

# List only In Progress issues with titles
./linearcli i list -f progress -t

# List only In Review issues
./linearcli i list -f review

# List only To Release issues showing all fields
./linearcli i list -f release -a

# Use exact state name (no mapping)
./linearcli i list -f "To Release"

# Get single issue details by ID
./linearcli i ENG-123
```
