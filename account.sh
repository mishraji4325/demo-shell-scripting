
#!/bin/bash

create_user(){
	read -p "username:"username

	if id "$username" &>/dev/null; then
		echo"username aready exists '$username' change this"
		exit
	fi

	read -p "enter password:"password
	echo
	read -p "confirm password:"confirm_password
	echo

	if ["$password" != "$confirm_password"]; then
		echo "Error: password do no match:"
	        exit 1
	fi

        if [ -z "$password" ]; then
	        echo "should not be empty"
	        exit 1	
	fi
        
        encrypted_pasword =$(echo "$password" | openssl passwd -1 -stdin)
        
        if sudo useradd -m -p "$encrypted_password" "$username"; then
		echo "succes user "$username" created successfully"
	else
	        echo "error failed to create user"
	        exit 1
	fi
}

delete_user(){
	echo "======Delete user====="

	read -p "enter the username" username

	if [-z "$username"]; then
		echo "username cannot be empty"
		exit 1
	fi
        
        if !id "$username" &>/dev/null; then 
	        echo "username '$username' does not exit"	
		exit 1
	fi
        
        if sudo userdel -r "$username"; then
	        echo "succes got deleted"
	else
	        echo "failed to delete user"
		exit 1
	fi
}


reset_password(){
	echo "======password reset======"

	read -p "enter username:"username

	if [-z "$username"];then
		echo "username cannot be empty"
		exit 1
	fi
        if !id "$username" &>/dev/null;then
	        echo "username '$username' does not exit"
	        exit 1
	fi
        read -p "new password" new_password
        echo
        read -p "confirm new password" confirm_password
        echo
        
        if [ -z "$new_password" ]; then
                echo "Error: Password cannot be empty."
                exit 1
        fi
    
        if [ "$new_password" != "$confirm_password" ]; then
               echo "Error: Passwords do not match."
               exit 1
        fi	

	encrypted_password =$(echo "$new_password"  | openssl passwd -1 -stdin)

	if sudo usermod -p "$encrypted_password" "$username"; then
	       echo "success password  modified"
       else
	       echo "failed to update the password"       
	       exit 1
	fi
}


list_user(){
	echo "=====All users======"

	awk -f '{print, $1, $3}' /etc/passwd

	echo ""
	echo "total users" $(wc -1 < /etc/passwd)"
}


if ['$#' -eq 0]; then
	show_help
fi

while ['$# -gt 0]; do
	case "$1" in
		-c |--create)
			create_user
			exit 0
			;;
		-d |--delete)
		        delete_user
		        exit 0
			;;
		-r |--reset)
	         	reset_password
 		        exit 0
			;;
		-l |--list)
		        list_users
			exit 0	
			;;
		-h |--help) 
			show_help 
			;;
		*)

		     echo "error: unkown option '$1'"
	             echo "use '$0 --help' for usage information"
	             exit 1
		     ;;
     esac
done
