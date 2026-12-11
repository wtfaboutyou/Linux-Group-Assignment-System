# Project Overview

## 1. Introduction

This document describes the Linux Group Assignment System used in a Linux basic system operation assignment. The system replaces a shared student account with individual accounts, group-based directories, and read-only teacher access controlled with ACL.

## 2. Background

In many lab environments, students submit work using one shared Linux account. This is easy to start with, but it does not reflect real access control needs. It becomes difficult to know who created or changed a file, to protect one group’s files from another, and to give a teacher a limited role.

## 3. Problem Identification

The shared-account approach causes several problems:

- No clear ownership of files per student.
- Weak separation between student groups.
- No simple way to remove access for one student without affecting others.
- No built-in read-only teacher role without changing student permissions too much.
- Hard to demonstrate and audit Linux permission behavior.

## 4. Proposed Solution

The proposed solution uses:

- Individual Linux user accounts for `siswa1`–`siswa6` and `guru`.
- Linux groups `kelompok_a`, `kelompok_b`, `kelompok_c` for the three student groups.
- One directory per group under `/srv/pengumpulan-tugas/`.
- `root` ownership of directories with group ownership set per group.
- Directory mode `2770` (setgid) to support group inheritance.
- File mode `660` for assignment files.
- ACL entries for `guru` to provide read access to directories and files without write permission.

## 5. System Requirements

- Ubuntu Linux (or Debian-based Linux) practice environment.
- Bash shell.
- Administrative privileges (`sudo`) for setup steps.
- ACL tools available: `setfacl`, `getfacl`.
- File system that supports ACL (typical on ext4 with ACL enabled).

## 6. System Architecture

The architecture is:

- Users authenticate with individual accounts.
- Group membership determines which student group a user belongs to.
- Each group has a dedicated directory: `kelompok-a`, `kelompok-b`, `kelompok-c`.
- Standard permissions enforce group access and block others.
- ACL provides a named exception for `guru` (read-only).
- Verification is done by switching users and testing allowed/denied operations.

Flow (conceptual): user logs in → Linux checks UID/GID and groups → access is evaluated by permission bits and ACL → operation succeeds or is denied.

## 7. User and Group Design

| Username | Role | Primary group (typical) | Supplementary group |
|---|---|---|---|
| `siswa1` | Student group A | Private user group | `kelompok_a` |
| `siswa2` | Student group A | Private user group | `kelompok_a` |
| `siswa3` | Student group B | Private user group | `kelompok_b` |
| `siswa4` | Student group B | Private user group | `kelompok_b` |
| `siswa5` | Student group C | Private user group | `kelompok_c` |
| `siswa6` | Student group C | Private user group | `kelompok_c` |
| `guru` | Teacher | Private user group | None (ACL only) |

This design keeps teacher access separate from student groups.

## 8. Directory Design

Main path: `/srv/pengumpulan-tugas/`

```text
/srv/pengumpulan-tugas/
├── kelompok-a/
│   └── tugas.txt
├── kelompok-b/
│   └── tugas.txt
└── kelompok-c/
    └── tugas.txt
```

Design notes:

- `/srv` is used for data served/shared by the system.
- Directory names use hyphens; group names use underscores.
- Each directory is owned by `root` and the matching group.

## 9. Access Control Design

### Ownership and permissions

| Directory | Owner | Group | Mode | Meaning |
|---|---|---|---|---|
| `kelompok-a` | `root` | `kelompok_a` | `2770` | setgid, owner rwx, group rwx, others none |
| `kelompok-b` | `root` | `kelompok_b` | `2770` | setgid, owner rwx, group rwx, others none |
| `kelompok-c` | `root` | `kelompok_c` | `2770` | setgid, owner rwx, group rwx, others none |

Files `tugas.txt` are set to `660` with `root` and the matching group so group members can read/write and others have no access.

### ACL for teacher

- Directory ACL: `u:guru:rx` allows listing and traversing directories.
- File ACL: `u:guru:r--` allows reading files only.
- Default ACL on directories: `d:u:guru:rx` intended for new entries; effective results must be verified because ACL mask and creation mode affect final rights.

Why ACL instead of adding `guru` to all student groups: adding to groups would grant group write permissions defined for directories/files. ACL allows a precise read-only exception.

### Why each control is used

- Individual accounts: accountability and separate authentication/identity.
- Groups: group-based access control without per-user permission rules everywhere.
- Ownership (`chown`): defines who owns objects and which group controls them.
- Permissions (`chmod`): limits read/write/execute/traversal for owner/group/others.
- Setgid: helps new objects inherit the directory group.
- ACL: fine-grained exceptions such as teacher read-only access.

## 10. Implementation Workflow

1. Create groups and user accounts (C1).
2. Add students to their groups (C2).
3. Create directories and analyze initial permissions (C3).
4. Set ownership and permissions, apply setgid, configure ACL (C4).
5. Create/update files, set file permissions, and test access (C5–C6).
6. Verify with `ls`, `stat`, `getfacl`, and user-switch tests.

## 11. Expected System Behavior

| Actor | Action | Expected result |
|---|---|---|
| Group A student | Access `kelompok-a` | Allowed (subject to group membership and permissions) |
| Group A student | Access `kelompok-b` or `kelompok-c` | Denied |
| `guru` | Read `tugas.txt` in any group directory | Allowed via ACL |
| `guru` | Create or modify files in group directories | Denied (no write ACL/permission) |

A `Permission denied` message for a restricted action indicates the rules are working.

## 12. Conclusion

The Linux Group Assignment System replaces a shared account with clear identities, group-based directories, and controlled access. Standard permissions handle group isolation, setgid supports group inheritance, and ACL provides a teacher read-only exception without broadening student-group access.
