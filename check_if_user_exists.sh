#!/bin/bash

read -p "username" username

count=$(cat /etc/passwd | grep $username | wc | awk '{print $1}')

if [ $count -eq 0]; then
	echo "user does not exists"
else
        echo "user exists"

fi	
