#!/bin/bash

TABLE="Users"
FILE="data/item.json"

echo "------------------------------------------"
echo "🚀 Script started: $0"
echo "📦 Action: Inserting data into table [$TABLE]"
echo "📂 Using file: $FILE"
echo "------------------------------------------"

# The command
awslocal dynamodb put-item --table-name $TABLE --item file://$FILE

if [ $? -eq 0 ]; then
    echo "✅ Successfully inserted data."
else
    echo "❌ Error: Failed to insert data."
fi
