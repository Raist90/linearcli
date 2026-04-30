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

### Options

| Option | Long form | Description |
|--------|------------|-------------|
| `-t`   | `--title`  | Show title |
| `-s`   | `--state`  | Show state |
| `-u`    | `--url`    | Show URL |
| `-a`   | `--all`    | Show all fields (default) |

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
```
