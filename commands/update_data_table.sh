#!/bin/bash

# Move focus to the script's directory so paths work
cd "$(dirname "$0")"

TABLE="Users"
KEY_FILE="data/key.json"
UPDATE_FILE="data/update_data.json"

echo "------------------------------------------"
echo "🚀 Script started: $0"
echo "📦 Action: Updating item in table [$TABLE]"
echo "🔑 Key from: $KEY_FILE"
echo "📝 Values from: $UPDATE_FILE"
echo "------------------------------------------"

# Execute the update
awslocal dynamodb update-item \
    --table-name $TABLE \
    --key file://$KEY_FILE \
    --update-expression "SET Age = :age" \
    --expression-attribute-values file://$UPDATE_FILE

if [ $? -eq 0 ]; then
    echo "✅ Successfully updated item."
else
    echo "❌ Error: Failed to update data."
fi
