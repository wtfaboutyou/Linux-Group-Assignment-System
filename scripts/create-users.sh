#!/bin/bash
#
# create-users.sh
# Creates the project groups and accounts if they do not already exist,
# then adds each student to the correct supplementary group.
#
# This script never sets or changes passwords. Set them manually afterwards.
# Safe to run more than once.
#
# Usage: sudo ./scripts/create-users.sh

set -euo pipefail

# These commands modify the system, so root privileges are required.
if [[ ${EUID} -ne 0 ]]; then
    echo "Error: this script must be run as root." >&2
    echo "Run it with: sudo ./scripts/create-users.sh" >&2
    exit 1
fi

# Check required commands before making changes.
for tool in groupadd useradd usermod getent id; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Error: required command '$tool' was not found." >&2
        exit 1
    fi
done

STUDENTS=(siswa1 siswa2 siswa3 siswa4 siswa5 siswa6)
TEACHER=guru
GROUPS=(kelompok_a kelompok_b kelompok_c)

# Map each student to the group that should own the student's directory.
STUDENT_GROUP=(
    "siswa1:kelompok_a"
    "siswa2:kelompok_a"
    "siswa3:kelompok_b"
    "siswa4:kelompok_b"
    "siswa5:kelompok_c"
    "siswa6:kelompok_c"
)

echo "== Creating groups =="
for group in "${GROUPS[@]}"; do
    if getent group "$group" >/dev/null 2>&1; then
        echo "  Group $group already exists, skipped."
    else
        groupadd "$group"
        echo "  Group $group created."
    fi
done

echo
echo "== Creating accounts =="
for user in "${STUDENTS[@]}" "$TEACHER"; do
    if id "$user" >/dev/null 2>&1; then
        echo "  Account $user already exists, skipped."
    else
        useradd -m "$user"
        echo "  Account $user created with a home directory."
    fi
done

echo
echo "== Adding students to their groups =="
for entry in "${STUDENT_GROUP[@]}"; do
    user="${entry%%:*}"
    group="${entry##*:}"

    # -a keeps existing supplementary groups; -G sets the supplementary group.
    usermod -aG "$group" "$user"
    echo "  Added $user to $group."
done

echo
echo "Finished. Group membership is configured."
echo "Passwords were not changed. Set each password manually with:"
for user in "${STUDENTS[@]}" "$TEACHER"; do
    echo "  sudo passwd $user"
done
