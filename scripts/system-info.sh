#!/bin/bash
#
# system-info.sh
# Displays basic system information and checks whether the tools required
# by this project are available.
#
# This script only reads information. It does not require root privileges.
#
# Usage: ./scripts/system-info.sh

set -euo pipefail

echo "=================================="
echo " LINUX SYSTEM INFORMATION"
echo "=================================="

# Ubuntu version, if /etc/os-release is available.
if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    echo "Ubuntu version  : ${PRETTY_NAME:-unknown}"
else
    echo "Ubuntu version  : /etc/os-release not found"
fi

# Kernel and basic session information.
echo "Kernel          : $(uname -r)"
echo "Bash version    : ${BASH_VERSION}"
echo "Current user    : $(whoami)"
echo "Current folder  : $(pwd)"

# Privilege status. This script does not need root, but the setup scripts do.
if [[ ${EUID} -eq 0 ]]; then
    echo "Privileges      : running as root"
else
    echo "Privileges      : normal user (setup scripts require root)"
fi

echo
echo "Required tools:"
# Check each tool used by the project scripts and labs.
for tool in groupadd useradd usermod passwd getent id chown chmod setfacl getfacl; do
    if command -v "$tool" >/dev/null 2>&1; then
        echo "  [ok]      $tool"
    else
        echo "  [missing] $tool"
    fi
done

# The ACL commands are provided by the acl package.
if ! command -v setfacl >/dev/null 2>&1 || ! command -v getfacl >/dev/null 2>&1; then
    echo
    echo "Install the acl package to enable ACL commands:"
    echo "  sudo apt install acl"
fi
