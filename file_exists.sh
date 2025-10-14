#!/bin/bash
# This script will check if file exists or not
# If file exists then it will print "File exists"
# If file not exists then it will print "File not exists"

ls /etc/ssh | grep ssh_config

if [ $? -eq 0 ]
then
    echo "File exists"
else
    echo "File not exists"
fi