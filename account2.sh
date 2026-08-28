#!/bin/bash

# User Management Script
# Supports: create (-c), delete (-d), reset (-r), list (-l), help (-h)

# Function to display usage
show_help() {
    cat << EOF
Usage: $0 [OPTION]

User Account Management Script

Options:
  -c, --create      Create a new user account
  -d, --delete      Delete an existing user account
  -r, --reset       Reset password for an existing user
  -l, --list        List all user accounts with UIDs
  -h, --help        Display this help message

Examples:
  $0 --create       # Create a new user
  $0 -d             # Delete a user
  $0 --reset        # Reset a user's password
  $0 -l             # List all users
EOF
    exit 0
}

# Function to create a new user
create_user() {
    echo "=== Create New User Account ==="
    
    # Prompt for username
    read -p "Enter username: " username
    
    # Validate username input
    if [ -z "$username" ]; then
        echo "Error: Username cannot be empty."
        exit 1
    fi
    
    # Check if user already exists
    if id "$username" &>/dev/null; then
        echo "Error: Username '$username' already exists. Please choose another username."
        exit 1
    fi
    
    # Prompt for password
    read -sp "Enter password: " password
    echo
    read -sp "Confirm password: " confirm_password
    echo
    
    # Validate password
    if [ -z "$password" ]; then
        echo "Error: Password cannot be empty."
        exit 1
    fi
    
    if [ "$password" != "$confirm_password" ]; then
        echo "Error: Passwords do not match."
        exit 1
    fi
    
    # Encrypt password using openssl
    encrypted_password=$(echo "$password" | openssl passwd -1 -stdin)
    
    # Create user with home directory
    if sudo useradd -m -p "$encrypted_password" "$username"; then
        echo "Success: User '$username' created successfully!"
    else
        echo "Error: Failed to create user '$username'."
        exit 1
    fi
}

# Function to delete a user
delete_user() {
    echo "=== Delete User Account ==="
    
    # Prompt for username
    read -p "Enter username to delete: " username
    
    # Validate username input
    if [ -z "$username" ]; then
        echo "Error: Username cannot be empty."
        exit 1
    fi
    
    # Check if user exists
    if ! id "$username" &>/dev/null; then
        echo "Error: Username '$username' does not exist."
        exit 1
    fi
    
    # Delete user and home directory
    if sudo userdel -r "$username"; then
        echo "Success: User '$username' has been deleted successfully!"
    else
        echo "Error: Failed to delete user '$username'."
        exit 1
    fi
}

# Function to reset password
reset_password() {
    echo "=== Reset User Password ==="
    
    # Prompt for username
    read -p "Enter username: " username
    
    # Validate username input
    if [ -z "$username" ]; then
        echo "Error: Username cannot be empty."
        exit 1
    fi
    
    # Check if user exists
    if ! id "$username" &>/dev/null; then
        echo "Error: Username '$username' does not exist."
        exit 1
    fi
    
    # Prompt for new password
    read -sp "Enter new password: " new_password
    echo
    read -sp "Confirm new password: " confirm_password
    echo
    
    # Validate password
    if [ -z "$new_password" ]; then
        echo "Error: Password cannot be empty."
        exit 1
    fi
    
    if [ "$new_password" != "$confirm_password" ]; then
        echo "Error: Passwords do not match."
        exit 1
    fi
    
    # Encrypt and set new password
    encrypted_password=$(echo "$new_password" | openssl passwd -1 -stdin)
    
    if sudo usermod -p "$encrypted_password" "$username"; then
        echo "Success: Password for user '$username' has been reset successfully!"
    else
        echo "Error: Failed to reset password for user '$username'."
        exit 1
    fi
}

# Function to list all users
list_users() {
    echo "=== All User Accounts ==="
    echo ""
    printf "%-20s %-10s\n" "USERNAME" "UID"
    printf "%-20s %-10s\n" "--------" "---"
    
    # Extract username and UID from /etc/passwd
    awk -F: '{printf "%-20s %-10s\n", $1, $3}' /etc/passwd
    
    echo ""
    echo "Total users: $(wc -l < /etc/passwd)"
}

# Main script logic
if [ "$#" -eq 0 ]; then
    show_help
fi

while [ "$#" -gt 0 ]; do
    case "$1" in
        -c|--create)
            create_user
            exit 0
            ;;
        -d|--delete)
            delete_user
            exit 0
            ;;
        -r|--reset)
            reset_password
            exit 0
            ;;
        -l|--list)
            list_users
            exit 0
            ;;
        -h|--help)
            show_help
            ;;
        *)
            echo "Error: Unknown option '$1'"
            echo "Use '$0 --help' for usage information."
            exit 1
            ;;
    esac
done   
