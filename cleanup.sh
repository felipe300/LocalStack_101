#!/bin/bash
echo "🧹 Cleaning up environment..."
docker compose down
# Optional: remove the volume folder to start totally fresh next time
# rm -rf ./volume 
echo "✨ All clear!"
