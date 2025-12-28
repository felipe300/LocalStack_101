#!/bin/bash

cd "$(dirname "$0")"

# Define colors for better visibility
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

function log_action() {
    echo -e "${BLUE}[RUNNING]${NC} $1..."
}

# --- 1. Create Table ---
log_action "Creating DynamoDB Table 'Users'"
./create_table.sh

# --- 2. Insert Data ---
log_action "Inserting user data into 'Users'"
awslocal dynamodb put-item --table-name Users --item file://data/items.json

# --- 3. Read Data ---
log_action "Reading data for UserId 001"
awslocal dynamodb get-item --table-name Users --key file://data/key.json

echo -e "${GREEN}✅ All operations completed successfully!${NC}"
