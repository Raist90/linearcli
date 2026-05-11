#!/usr/bin/env bats

setup() {
  # Create temp dir for mocks and artifacts
  MOCK_DIR="$(mktemp -d)"
  FIXTURE_DIR="$BATS_TEST_DIRNAME/fixtures"
  
  # Create fake .env
  cat > "$BATS_TEST_DIRNAME/.env" <<EOF
LINEAR_TOKEN=fake_token
LINEAR_USER_ID=fake_id
EOF
  
  # Copy mock curl to mock dir
  cp "$BATS_TEST_DIRNAME/mock_curl.sh" "$MOCK_DIR/curl"
  chmod +x "$MOCK_DIR/curl"
  
  # Prepend mock dir to PATH
  export PATH="$MOCK_DIR:$PATH"
  
  # Change to project root
  cd "$BATS_TEST_DIRNAME/.."
  
  # Export vars for mock curl
  export MOCK_DIR FIXTURE_DIR
}

teardown() {
  # Clean up temp dir
  [[ -n "${MOCK_DIR:-}" ]] && rm -rf "$MOCK_DIR"
  # Clean up test .env
  [[ -f "$BATS_TEST_DIRNAME/.env" ]] && rm "$BATS_TEST_DIRNAME/.env"
}

@test "option -t shows titles" {
  run ./linearcli i list -t
  [ "$status" -eq 0 ]
  [[ "$output" == *"Test Todo Issue"* ]]
  [[ "$output" == *"Test Progress Issue"* ]]
}

@test "option -s shows states" {
  run ./linearcli i list -s
  [ "$status" -eq 0 ]
  [[ "$output" == *"Todo"* ]]
  [[ "$output" == *"In Progress"* ]]
}

@test "option -u shows urls" {
  run ./linearcli i list -u
  [ "$status" -eq 0 ]
  [[ "$output" == *"https://linear.app/issue"* ]]
}

@test "option -a shows all fields" {
  run ./linearcli i list -a
  [ "$status" -eq 0 ]
  [[ "$output" == *'"title"'* ]]
  [[ "$output" == *'"state"'* ]]
  [[ "$output" == *'"url"'* ]]
}

@test "option -f todo maps to Todo" {
  run ./linearcli i list -f todo
  [ "$status" -eq 0 ]
  # Verify correct query was used
  grep -q "IssuesListByState" "$MOCK_DIR/curl_body"
  # Verify stateName variable
  grep -q '"stateName": "Todo"' "$MOCK_DIR/curl_body"
}

@test "option -f progress maps to In Progress" {
  run ./linearcli i list -f progress
  grep -q '"stateName": "In Progress"' "$MOCK_DIR/curl_body"
}

@test "option -f review maps to In Review" {
  run ./linearcli i list -f review
  grep -q '"stateName": "In Review"' "$MOCK_DIR/curl_body"
}

@test "option -f release maps to To Release" {
  run ./linearcli i list -f release
  grep -q '"stateName": "To Release"' "$MOCK_DIR/curl_body"
}

@test "default shows all fields" {
  run ./linearcli i list
  [ "$status" -eq 0 ]
  [[ "$output" == *'"title"'* ]]
  [[ "$output" == *'"state"'* ]]
}

@test "-f without display opt defaults to -a" {
  run ./linearcli i list -f todo
  [ "$status" -eq 0 ]
  # Should show all fields (default behavior)
  [[ "$output" == *'"title"'* ]]
  [[ "$output" == *'"state"'* ]]
  [[ "$output" == *'"url"'* ]]
}

@test "-f uses correct query" {
  run ./linearcli i list -f todo
  grep -q "IssuesListByState" "$MOCK_DIR/curl_body"
}

@test "missing .env shows error" {
  # Override .env path to non-existent
  export ENV_FILE="/nonexistent/.env"
  run ./linearcli i list
  [ "$status" -eq 1 ]
  [[ "$output" == *"Error: .env file not found"* ]]
}

@test "invalid option shows error" {
  run ./linearcli i list -x
  [ "$status" -eq 1 ]
  [[ "$output" == *"Error: unknown option"* ]]
}

@test "invalid resource shows error" {
  run ./linearcli x list
  [ "$status" -eq 1 ]
  [[ "$output" == *"Error: unknown resource"* ]]
}

@test "issue get by id returns details" {
  run ./linearcli i ENG-1
  [ "$status" -eq 0 ]
  [[ "$output" == *'"title"'* ]]
  [[ "$output" == *'"state"'* ]]
  [[ "$output" == *'"url"'* ]]
}

@test "issue get by id sends IssueGet query" {
  run ./linearcli i ENG-1
  grep -q "IssueGet" "$MOCK_DIR/curl_body"
}

@test "issue get by id sends correct id variable" {
  run ./linearcli i ENG-1
  grep -q '"id": "ENG-1"' "$MOCK_DIR/curl_body"
}

@test "issue get by id includes all detail fields" {
  run ./linearcli i ENG-1
  [ "$status" -eq 0 ]
  [[ "$output" == *'"description"'* ]]
  [[ "$output" == *'"priority"'* ]]
  [[ "$output" == *'"assignee"'* ]]
}
