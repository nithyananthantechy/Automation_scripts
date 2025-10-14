#!/bin/bash
read name
echo "Welcome boss $name "
number=10
age=12
num_age= expr $number + $age
echo $num_age
# To comment out multiple lines in a shell script, prefix each line with #
# Example:
# echo "My variable is : $MY_VAR"
# MY_VAR="Hello World"
#now we learn the touch

#touch $name_file

touch ${name}_file

ls | grep $name

#lets see the for loop just 1 to 10

for i in 1 2 3 4 5 6 7 8 9 10
do
    echo "Welcome $name $i times"
done


#for loop 2nd try

for i in hello 1 * 2 world
do
    echo "Welcome $name $i times"
done


#lets see the while loop

girl_name="yamini"

while [ $girl_name != "bye" ]
do
    echo "Enter string bye if you want exit"
    read girl_name
    echo "You entered $girl_name"
done


#while loop 2nd try
#while :
#do
#    eho "Press [CTRL+C] to stop.."
#    read girl_name
#    echo "You entered $girl_name"
#done


#while loop 3rd try
touch file.txt