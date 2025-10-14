#!/bin/bash

while true; do
    echo "Enter the file  you need to create symbolic link or hard link (s/h):(For exit type 'exit')"
    read file_name

    if [ "$file_name" == "exit" ] ;
    then
        echo "Exiting the script."
        break
    fi

    echo "Enter the name of the link to be created"

    read link_file_name

    echo "Do you want to create a symbolic link or hard link? (s/h)"
    read link_type

    if [ "$link_type" == "s" ] ; then
        ln -s $file_name $link_file_name
        if [ $? -eq 0 ] ;
        then
            echo "Symbolic link created successfully!"
        else
            echo "Failed to create symbolic link!"
        fi
    elif [ "$link_type" == "h" ] ; then
        ln $file_name $link_file_name
        if [ $? -eq 0 ] ;
        then
            echo "Hard link created successfully!"
        else
            echo "Failed to create hard link!"
        fi
    else
        echo "Invalid option. Please enter 's' for symbolic link or 'h' for hard link."
    fi
done