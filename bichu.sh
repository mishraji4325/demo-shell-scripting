#!/bin/bash

help


echo "creation of user"

read -p "enter the username:" username

read -p "enter the password:" pasword

sudo useradd -m  "$username"

echo -e "password\n$password" | sudo passwd "$username"

echo "user creation completed"
