#!/bin/bash

echo "🔄 Updating GitHub Repository..."

# Check for changes
if [ -z "$(git status --porcelain)" ]; then
    echo "✅ No changes to commit."
    exit 0
fi

echo "📝 Changes detected:"
git status --short

# Add all changes
git add .

# Commit with timestamp
git commit -m "Update: $(date '+%Y-%m-%d %H:%M:%S') - $(git status --porcelain | wc -l) files"

# Push to GitHub
if git push; then
    echo "🎉 Successfully updated GitHub!"
    echo "📊 Repository: https://github.com/nithyananthantechy/shell-projects"
else
    echo "❌ Push failed. Check your authentication."
fi
