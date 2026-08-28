#!/bin/bash


read -p "username" username
read -p "password" password

sudo useradd -m "$username"

echo -e "$password\n$password" | sudo passwd "$username"

sudo userdel "$username"

cat /etc/passwd | grep $username | wc
