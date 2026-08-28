#!/bin/bash

# Check if a directory argument was provided
if [ -z "$1" ]; then
    echo "Usage: $0 <directory>"
    exit 1
fi

# Store the directory path
SOURCE_DIR="$1"

# Check if the provided path exists and is a directory
if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: '$SOURCE_DIR' is not a valid directory."
    exit 1
fi

# Create a timestamp in the format:
# YYYY-MM-DD_HH-MM-SS
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")

# Define the backup directory
BACKUP_DIR="$SOURCE_DIR/backup_$TIMESTAMP"

# Create the backup directory
mkdir -p "$BACKUP_DIR"

# Copy all files/directories except existing backup directories
# into the newly created backup directory.
find "$SOURCE_DIR" -mindepth 1 -maxdepth 1 \
    ! -name 'backup_*' \
    -exec cp -r {} "$BACKUP_DIR/" \;

# Display backup creation message
echo "Backup created: $BACKUP_DIR"

# Find all existing backup directories, sort them by timestamp,
# and store them in an array.
mapfile -t BACKUPS < <(
    find "$SOURCE_DIR" -maxdepth 1 -type d -name 'backup_*' | sort
)

# Number of backups currently available
BACKUP_COUNT=${#BACKUPS[@]}

# If there are more than 3 backups, delete the oldest ones
if [ "$BACKUP_COUNT" -gt 3 ]; then
    DELETE_COUNT=$((BACKUP_COUNT - 3))

    for ((i=0; i<DELETE_COUNT; i++)); do
        echo "Removing old backup: ${BACKUPS[$i]}"
        rm -rf "${BACKUPS[$i]}"
    done
fi  
