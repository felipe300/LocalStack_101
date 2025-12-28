#!/bin/bash

cd "$(dirname "$0")"

TABLE="Users"
KEY_FILE="data/key.json"

echo "------------------------------------------"
echo "🚀 Script started: $0"
echo "📦 Action: Reading item from table [$TABLE]"
echo "🔑 Key from: $KEY_FILE"
echo "------------------------------------------"

# Execute the get-item command
# Adding --output table makes the result much easier to read in the terminal
awslocal dynamodb get-item \
    --table-name $TABLE \
    --key file://$KEY_FILE \
    # --output table

if [ $? -eq 0 ]; then
    echo "✅ Successfully retrieved data."
else
    echo "❌ Error: Failed to read data. (Check if the UserId exists)"
fi
