#!/bin/bash
echo "which file you want make hardlink"


read original_file


echo "Enter the name of the hard link to be created"

read hard_link_name

ln $original_file $hard_link_name

if [ $? -eq 0 ] ;
then
    echo "Hard link created successfully!"
else
    echo "Failed to create hard link!"
fi