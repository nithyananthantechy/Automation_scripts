#!/bin/bash

while read best_friend
do
    case $best_friend in
        "ram") echo "he is not best friend" ;;
        "shyam") echo "he is not best friend" ;;
        "oviya") echo "she is best friend" ;;
        "indirajith") echo "he is best friend" ;;
        *) echo "I don't know who you are" ;;
    esac  # MOVED to proper location - right after case options
done < file.txt