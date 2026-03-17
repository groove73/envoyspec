#!/bin/bash

# Configuration
CONCURRENCY=50
DURATION=30s
LUA_PORT=10000
WASM_PORT=10001
REPORT="performance_report.md"

# Sample Data
# JWT: Header ({"alg":"HS256","typ":"JWT"}), Payload ({"user":"test","exp":2524608000}), Signature (dummy)
# Payload exp: 2049-12-31
TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyIjoidGVzdCIsImV4cCI6MjUyNDYwODAwMH0.dummy-signature"
POST_DATA='{"user": "perf-tester", "action": "benchmark"}'

echo "# Performance Report - $(date)" > $REPORT
echo "" >> $REPORT

run_test() {
    local name=$1
    local port=$2
    local path=$3
    local method=$4
    
    echo "Testing $name at :$port$path ($method)..."
    
    local headers="-H 'Authorization: Bearer $TOKEN'"
    if [ "$method" == "POST" ]; then
        cmd="hey -n 1000000 -c $CONCURRENCY -z $DURATION -m POST -d '$POST_DATA' $headers http://localhost:$port$path"
    else
        cmd="hey -n 1000000 -c $CONCURRENCY -z $DURATION $headers http://localhost:$port$path"
    }
    
    echo "### $name ($path)" >> $REPORT
    eval $cmd >> $REPORT
    echo "" >> $REPORT
}

echo "## Lua Filter Results" >> $REPORT
run_test "Lua Public" $LUA_PORT "/api/public" "GET"
run_test "Lua Secure" $LUA_PORT "/api/secure" "POST"

echo "## Wasm Filter Results" >> $REPORT
run_test "Wasm Public" $WASM_PORT "/api/public" "GET"
run_test "Wasm Secure" $WASM_PORT "/api/secure" "POST"

echo "Stress test complete. See $REPORT"
