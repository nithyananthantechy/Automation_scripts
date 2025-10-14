#!/bin/bash

echo "🔧 Development Workflow Helper"
echo "============================="

echo ""
echo "1. Check current status:"
git status

echo ""
echo "2. Recent commits:"
git log --oneline -5

echo ""
echo "3. Branch info:"
git branch -vv

echo ""
echo "Quick commands:"
echo "  ./update_github.sh    # Update repository"
echo "  git status           # Check changes"
echo "  git diff            # See what changed"
echo "  git log --oneline   # View history"
