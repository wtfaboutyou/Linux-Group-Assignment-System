# Lab 01 — User and Group Creation (C1)

## Objective

Create individual Linux accounts and group accounts to replace a single shared account. This is the foundation for per-group assignment access.

## Background

The shared account is replaced by seven accounts (`siswa1`–`siswa6`, `guru`) and three groups (`kelompok_a`, `kelompok_b`, `kelompok_c`). Individual accounts make it possible to identify who owns files and to apply different rules per user. Groups make it possible to grant directory access to a team.

## Linux Concepts

- Users are identified by UIDs; groups by GIDs.
- Account data is stored in `/etc/passwd`; group data in `/etc/group`; password hashes in `/etc/shadow`.
- `useradd -m` creates the home directory from `/etc/skel`.
- `passwd` hashes the password; the password is not stored as plain text and is never displayed on screen while typing.

## Tools and Commands

Use these commands from a practice account that can run `sudo`:

```bash
sudo groupadd kelompok_a
sudo groupadd kelompok_b
sudo groupadd kelompok_c

sudo useradd -m siswa1
sudo useradd -m siswa2
sudo useradd -m siswa3
sudo useradd -m siswa4
sudo useradd -m siswa5
sudo useradd -m siswa6
sudo useradd -m guru

sudo passwd siswa1
sudo passwd siswa2
sudo passwd siswa3
sudo passwd siswa4
sudo passwd siswa5
sudo passwd siswa6
sudo passwd guru
```

## Implementation Steps

1. Create the three group accounts.
2. Create the six student accounts and the teacher account with home directories.
3. Set account passwords one account at a time.
4. Verify account and group entries with `getent`.

Verification commands:

```bash
getent passwd siswa1
getent passwd siswa2
getent passwd siswa3
getent passwd siswa4
getent passwd siswa5
getent passwd siswa6
getent passwd guru

getent group kelompok_a
getent group kelompok_b
getent group kelompok_c
```

## Command Explanation

| Command | Explanation |
|---|---|
| `sudo groupadd kelompok_a` | Creates a group entry; repeat for B and C. |
| `sudo useradd -m siswa1` | Creates a user and a home directory; repeat for each account. |
| `sudo passwd siswa1` | Interactively sets the password for that account only. |
| `getent passwd siswa1` | Reads the account database entry (name, UID, GID, home, shell). |
| `getent group kelompok_a` | Reads the group database entry (GID, member list). |

The difference between user and group: a user is a login identity; a group is a collection of identities used for shared access rules. Every student should have an own account so that access and file ownership can be controlled per person.

Do not display or store passwords in the repository. Do not use `sudo passwd siswa1 - siswa6`; `passwd` takes one account per invocation.

## Verification

- Run the verification commands above.
- Confirm the accounts and groups exist.
- Confirm each account has a home directory (indicated by the home field in `getent passwd` output).
- Do not capture password input or `/etc/shadow` in screenshots.

## Expected Results

- Groups `kelompok_a`, `kelompok_b`, `kelompok_c` exist.
- Accounts `siswa1`–`siswa6` and `guru` exist with home directories.
- Each account has a password that was set manually.
- Group membership is not yet configured in this lab; that is Lab 02.

## Analysis

Creating groups first is convenient because later `usermod -aG` commands can reference existing groups. Individual accounts make it possible to attribute actions, but they do not by themselves grant group directory access; group membership and permissions are required in later labs.

## Evidence

Evidence files in `evidence/`:

| File | Shows |
|---|---|
| `create-groups-users.png` | `groupadd` for `kelompok_a`–`kelompok_c` and `useradd -m` for `siswa1`–`siswa6` and `guru` |
| `set-passwd.png` | `sudo passwd siswa1` through `sudo passwd siswa6` without revealing passwords |
| `passwd-guru.png` | `sudo passwd guru` ending with `passwd: password updated successfully` |
| `verify-users-groups.png` | `getent group` for the three groups and `getent passwd` for all seven accounts |

Screenshots:

![create-groups-users.png](evidence/create-groups-users.png)

![set-passwd.png](evidence/set-passwd.png)

![passwd-guru.png](evidence/passwd-guru.png)

![verify-users-groups.png](evidence/verify-users-groups.png)

Evidence availability is not guaranteed. If a file is missing, it is not yet available; do not create placeholder images.

## Conclusion

This lab establishes identities and groups. With individual accounts and group accounts in place, the project can now assign group membership and build protected directories.
