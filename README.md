# Linux Group Assignment System

## Project Title

Linux Group Assignment System: a Linux-based group assignment submission system.

## Project Overview

Many computer labs still rely on one shared Linux account for all students. This practice is simple to set up, but it creates real problems: files cannot be traced to a specific student, one group can interfere with another group’s work, access cannot be removed for a single student without changing the shared account, and a teacher cannot be given a separate read-only role. A shared account also hides the core Linux idea that access is checked by user identity and group membership.

This project replaces that shared-account model with individual student accounts, Linux groups for each student group, and protected directories under `/srv/pengumpulan-tugas`. Each group works in its own directory. The teacher account `guru` is given read-only access through ACL, not by adding the teacher into student groups.

## Project Objectives

- Create individual Linux accounts for each student and a separate account for the teacher.
- Create one Linux group for each student group.
- Assign each student to the correct group.
- Create a clear directory structure for group assignment submissions.
- Configure directory ownership and permissions so that only the correct group can write.
- Implement ACL rules so the teacher can read all assignment files without write access.
- Test access from student and teacher accounts to verify allowed and denied actions.
- Document the implementation, commands, and verification steps in this repository.

## System Features

- Individual accounts (`siswa1`–`siswa6`, `guru`) replace a shared account.
- Group-based access control using `kelompok_a`, `kelompok_b`, and `kelompok_c`.
- Separate assignment directories for each group under `/srv/pengumpulan-tugas`.
- Directory mode `2770` with setgid so new files inherit the group.
- File mode `660` for assignment files.
- ACL-based read-only access for the teacher on directories and files.
- Default ACL to support inherited read access for the teacher on new entries when configured carefully.
- Lab documentation and Bash helper scripts to repeat the setup steps.

## System Architecture

The system links users, groups, directories, ownership, permissions, and ACL:

- Users log in with individual Linux accounts.
- Groups define which students belong together.
- Directories under `/srv/pengumpulan-tugas` are owned by `root` and assigned to a group.
- Permissions (`chmod`, setgid) control what the owner, group, and others can do.
- ACL (`setfacl`, `getfacl`) adds a named entry for `guru` so the teacher can read without being a group member.

When an ACL is present, the kernel evaluates the ACL entries alongside the standard owner/group/other classes. The ACL mask limits the effective permissions of named entries and the group class.

## User and Group Configuration

| Username | Role | Group membership |
|---|---|---|
| `siswa1` | Student (Group A) | `kelompok_a` |
| `siswa2` | Student (Group A) | `kelompok_a` |
| `siswa3` | Student (Group B) | `kelompok_b` |
| `siswa4` | Student (Group B) | `kelompok_b` |
| `siswa5` | Student (Group C) | `kelompok_c` |
| `siswa6` | Student (Group C) | `kelompok_c` |
| `guru` | Teacher | No student group (access via ACL) |

## Directory Structure

```text
/srv/pengumpulan-tugas/
├── kelompok-a/
│   └── tugas.txt
├── kelompok-b/
│   └── tugas.txt
└── kelompok-c/
    └── tugas.txt
```

Directory ownership and permission:

| Directory | Owner | Group | Permission |
|---|---|---|---|
| `kelompok-a` | `root` | `kelompok_a` | `2770` |
| `kelompok-b` | `root` | `kelompok_b` | `2770` |
| `kelompok-c` | `root` | `kelompok_c` | `2770` |

Assignment files are typically owned by `root` with the matching group and mode `660`.

## Permission Configuration

- `2770` on directories: digit `2` sets the setgid bit; `7` gives owner `rwx`; `7` gives group `rwx`; `0` gives others no access.
- Setgid on a directory helps new files and subdirectories inherit the directory’s group.
- Teacher ACL on directories uses `u:guru:rx` (read and execute/traversal) so the teacher can list and enter directories.
- Teacher ACL on files uses `u:guru:r--` (read only).
- Default ACL `d:u:guru:rx` can be set on directories so new entries inherit teacher access intent, but effective rights still depend on ACL mask and the permissions/mode used when objects are created. Verification with `getfacl` is required.

## Technologies and Commands

- Ubuntu Linux (practice environment), Bash
- User and group: `useradd`, `groupadd`, `usermod`, `passwd`, `getent`, `groups`, `id`
- Files and permissions: `mkdir`, `ls`, `stat`, `chown`, `chmod`, `touch`, `cat`, `echo`, `tee`
- ACL: `setfacl`, `getfacl`
- Inspection: `whoami`, `uname`, `pwd`, `bash --version`, `command -v`

## Project Implementation

The work is documented in labs C1–C6:

| Lab | Checkpoint | Topic | Link |
|---|---|---|---|
| 01 | C1 | User and group creation | [labs/01-user-and-group/README.md](labs/01-user-and-group/README.md) |
| 02 | C2 | Group membership | [labs/02-group-membership/README.md](labs/02-group-membership/README.md) |
| 03 | C3 | Directory creation and permission analysis | [labs/03-permission-analysis/README.md](labs/03-permission-analysis/README.md) |
| 04 | C4 | Ownership and permission configuration | [labs/04-ownership-and-permissions/README.md](labs/04-ownership-and-permissions/README.md) |
| 05 | C5–C6 | Access testing and teacher ACL | [labs/05-access-testing/README.md](labs/05-access-testing/README.md) |

General documents: [docs/project-overview.md](docs/project-overview.md), [docs/learning-outcome.md](docs/learning-outcome.md).

Helper scripts in `scripts/`:

- `system-info.sh` reads OS, kernel, Bash version, current user/directory, and tool availability. It does not modify the system.
- `create-users.sh` creates groups/users if missing and adds students to their groups. It never sets passwords.
- `setup-permissions.sh` creates directories, applies `root:kelompok_x` ownership, mode `2770`, teacher ACL/default ACL, and file ACL when `tugas.txt` already exists.

Usage:

```bash
chmod +x scripts/*.sh
./scripts/system-info.sh
sudo ./scripts/create-users.sh
sudo ./scripts/setup-permissions.sh
```

Set passwords manually after `create-users.sh` with `sudo passwd ACCOUNT`.

## Testing and Results

Planned test scenarios (designed for this system):

- A student can access only their own group directory (for example, `siswa1` can work in `kelompok-a`).
- A student cannot access another group’s directory (for example, `siswa1` cannot access `kelompok-b`).
- The teacher (`guru`) can read files such as `tugas.txt` in all group directories.
- The teacher cannot create or modify files in group directories.

These are expected behaviors of the configured permissions and ACL. Actual verified results depend on evidence captured during practice on the target system. This README does not claim success beyond what is documented in the lab evidence folders.

## Evidence

Evidence screenshots are stored per lab under each `labs/*/evidence/` directory. Expected filenames are listed in the corresponding lab README files. If screenshots are missing, the labs describe what they should contain and note that evidence is not yet available.

## Author

[Avrillia Zahra Khoirun Nisa](https://buktikarya.id/contributors/avrillia-zahra-khoirun-nisa)
