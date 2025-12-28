#!/bin/bash

cd "$(dirname "$0")"

TABLE="Users"
KEY_FILE="data/key.json"

echo "------------------------------------------"
echo "🚀 Script started: $0"
echo "📦 Action: Deleting item from table [$TABLE]"
echo "🗑️  Target Key: $KEY_FILE"
echo "------------------------------------------"

# Execute the delete-item command
awslocal dynamodb delete-item \
    --table-name $TABLE \
    --key file://$KEY_FILE

if [ $? -eq 0 ]; then
    echo "✅ Successfully deleted item (or item didn't exist)."
else
    echo "❌ Error: Failed to execute delete command."
fi
