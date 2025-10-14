#!/bin/bash

# Banner script for Linux access logging and tech quote display with logo

# Logo to display
logo="
N   N  I  TTTTT H   H Y   Y A   A N   N TTTTT H   H A   A N   N
NN  N  I    T   H   H  Y Y  A   A NN  N   T   H   H A   A NN  N
N N N  I    T   HHHHH   Y   AAAAA N N N   T   HHHHH AAAAA N N N
N  NN  I    T   H   H   Y   A   A N  NN   T   H   H A   A N  NN
N   N  I    T   H   H   Y   A   A N   N   T   H   H A   A N   N
"

# Print logo
echo "$logo"

# Log file location (fallback to local if no write permission)
LOG_FILE="/var/log/banner.log"
if [ ! -w "$LOG_FILE" ]; then
    LOG_FILE="./banner.log"
fi

# Log the access with timestamp and user
echo "$(date '+%Y-%m-%d %H:%M:%S') - User: $USER accessed the system" >> "$LOG_FILE"

# Array of tech-related sentences
sentences=(
    "Technology is best when it brings people together. - Matt Mullenweg"
    "Any sufficiently advanced technology is indistinguishable from magic. - Arthur C. Clarke"
    "The best way to predict the future is to invent it. - Peter Drucker"
    "Innovation distinguishes between a leader and a follower. - Steve Jobs"
    "The only way to do great work is to love what you do. - Steve Jobs"
    "Code is poetry."
    "In a world without walls and fences, who needs Windows and Gates?"
    "There are only 10 types of people in the world: those who understand binary, and those who don't."
    "The cloud is just someone else's computer."
    "AI will not replace humans, but humans with AI will replace humans without AI."
)

# Select a random sentence
random_index=$((RANDOM % ${#sentences[@]}))
echo "${sentences[$random_index]}"
