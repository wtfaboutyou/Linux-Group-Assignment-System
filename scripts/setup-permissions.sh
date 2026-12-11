#!/bin/bash
#
# setup-permissions.sh
# Creates the assignment directory structure, sets ownership and mode 2770,
# and applies the teacher ACL including the default ACL.
#
# Existing assignment files receive a read-only teacher ACL when present.
# Safe to run more than once.
#
# Usage: sudo ./scripts/setup-permissions.sh

set -euo pipefail

# Changing ownership, permissions, and ACL requires root privileges.
if [[ ${EUID} -ne 0 ]]; then
    echo "Error: this script must be run as root." >&2
    echo "Run it with: sudo ./scripts/setup-permissions.sh" >&2
    exit 1
fi

# Check required commands before making changes.
for tool in mkdir chown chmod setfacl getfacl getent id ls; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Error: required command '$tool' was not found." >&2
        if [[ "$tool" == "setfacl" || "$tool" == "getfacl" ]]; then
            echo "Install the acl package: sudo apt install acl" >&2
        fi
        exit 1
    fi
done

BASE="/srv/pengumpulan-tugas"

# Map each Linux group to its directory name.
declare -A GROUP_DIR=(
    [kelompok_a]="kelompok-a"
    [kelompok_b]="kelompok-b"
    [kelompok_c]="kelompok-c"
)

# The groups and the teacher account must exist before permissions are set.
for group in "${!GROUP_DIR[@]}"; do
    if ! getent group "$group" >/dev/null 2>&1; then
        echo "Error: group '$group' does not exist." >&2
        echo "Run create-users.sh first." >&2
        exit 1
    fi
done

if ! id "guru" >/dev/null 2>&1; then
    echo "Error: account 'guru' does not exist." >&2
    echo "Run create-users.sh first." >&2
    exit 1
fi

echo "== Creating assignment directories =="
mkdir -p "$BASE"

for group in "${!GROUP_DIR[@]}"; do
    dir="$BASE/${GROUP_DIR[$group]}"

    mkdir -p "$dir"

    # root owns the directory; the student group receives group access.
    chown "root:$group" "$dir"

    # 2770 = setgid + rwx for owner + rwx for group + no access for others.
    chmod 2770 "$dir"

    echo "  $dir -> root:$group, mode 2770"
done

echo
echo "== Applying teacher directory ACL and default ACL =="
for group in "${!GROUP_DIR[@]}"; do
    dir="$BASE/${GROUP_DIR[$group]}"

    # Access ACL: the teacher may list and traverse the directory.
    setfacl -m u:guru:rx "$dir"

    # Default ACL: new entries inherit teacher read and traversal access.
    setfacl -m d:u:guru:rx "$dir"

    echo "  ACL applied to $dir"
done

echo
echo "== Applying teacher file ACL to existing assignment files =="
for group in "${!GROUP_DIR[@]}"; do
    file="$BASE/${GROUP_DIR[$group]}/tugas.txt"

    if [[ -f "$file" ]]; then
        # Read-only access for the teacher.
        setfacl -m u:guru:r-- "$file"
        echo "  ACL applied to $file"
    else
        echo "  $file does not exist yet, skipped."
    fi
done

echo
echo "== Final directory permissions =="
ls -ld "$BASE"/*

echo
echo "== ACL summary =="
for group in "${!GROUP_DIR[@]}"; do
    dir="$BASE/${GROUP_DIR[$group]}"
    echo "--- $dir ---"
    getfacl -p "$dir"
done

echo
echo "Finished."
