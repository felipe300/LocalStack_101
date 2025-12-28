#!/bin/bash

# 1. Set permissions for everything in the commands folder
echo "🔐 Setting script permissions..."
chmod +x commands/*.sh

# 2. Start the LocalStack container
echo "🐳 Starting LocalStack..."
docker compose up -d

# 3. Wait for LocalStack to be ready 
# (This prevents the CRUD scripts from failing if the container isn't fully booted)
echo "⏳ Waiting for LocalStack Gateway..."
until curl -s http://localhost:4566/_localstack/health | grep -q "\"s3\": \"\(running\|available\)\""; do
  sleep 2
  echo "..."
done

echo "✅ LocalStack is UP!"

echo "🏗️  Initializing Database..."
./commands/run_crud.sh

echo "🚀 Setup Complete!"
