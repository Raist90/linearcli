#!/bin/bash
# Mock curl for BATS tests
# Usage: PATH=/path/to/mock:$PATH bats test/

# Log arguments
echo "$@" > "$MOCK_DIR/curl_args"

# Extract -d body
body=""
while [[ $# -gt 0 ]]; do
  if [[ "$1" == "-d" ]]; then
    body="$2"
    shift 2
  else
    shift
  fi
done

echo "$body" > "$MOCK_DIR/curl_body"

# Return fixture based on query content
if echo "$body" | grep -q "IssueGet"; then
  cat "$FIXTURE_DIR/issue_get.json"
elif echo "$body" | grep -q "IssuesListByState"; then
  cat "$FIXTURE_DIR/issue_list_by_state.json"
else
  cat "$FIXTURE_DIR/issue_list.json"
fi
