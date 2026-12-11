# Lab 02 — Group Membership (C2)

## Objective

Add each student to the correct Linux group so that group-based directory permissions can work.

## Background

Linux users can belong to multiple groups. A primary group is recorded in `/etc/passwd`; supplementary groups are recorded in `/etc/group`. Directory access can be granted to a group, so the correct students must be members of that group. The teacher is intentionally not added to any student group because teacher access is handled with ACL in Lab 05.

## Linux Concepts

- Primary group vs supplementary group.
- `usermod -aG GROUP USER` appends a supplementary group without removing existing ones.
- `-G` without `-a` replaces supplementary groups, which can remove memberships unexpectedly.
- Group membership is loaded at login; an old session may still have old membership.

## Tools and Commands

```bash
sudo usermod -aG kelompok_a siswa1
sudo usermod -aG kelompok_a siswa2

sudo usermod -aG kelompok_b siswa3
sudo usermod -aG kelompok_b siswa4

sudo usermod -aG kelompok_c siswa5
sudo usermod -aG kelompok_c siswa6
```

Verification:

```bash
groups siswa1
groups siswa2
groups siswa3
groups siswa4
groups siswa5
groups siswa6
```

## Implementation Steps

1. Confirm that the accounts and groups from Lab 01 exist.
2. Add each student to the matching group using `usermod -aG`.
3. Verify group membership with `groups` (and optionally `id` or `getent group`).
4. Start a fresh login session before access testing later, so new group membership is active.

## Command Explanation

| Command | Explanation |
|---|---|
| `sudo usermod -aG kelompok_a siswa1` | Adds `siswa1` to `kelompok_a` as a supplementary group. |
| `groups siswa1` | Displays the groups that include `siswa1`. |
| `id siswa1` | Optional: shows UID, primary GID, and all groups. |
| `getent group kelompok_a` | Optional: shows the group entry and member list from the database. |

Why `-aG` and not `-G`: `-G` replaces the supplementary group list. Using `-aG` appends to the existing list, preserving other memberships.

Group membership supports access control: if a directory has group `kelompok_a` and group permission `rwx`, then `siswa1` and `siswa2` gain group access because they are members.

Why `guru` is not added to student groups: group permissions include write access for students. Adding `guru` to the groups would grant unintended write access. ACL provides a read-only exception instead.

## Verification

Expected membership:

| Group | Members |
|---|---|
| `kelompok_a` | `siswa1`, `siswa2` |
| `kelompok_b` | `siswa3`, `siswa4` |
| `kelompok_c` | `siswa5`, `siswa6` |

Run `groups` for each student and confirm the correct group appears. If a group is missing, check the `usermod` command and run it again with `-aG`.

## Expected Results

- Each student is a member of the matching group.
- Primary groups remain unchanged unless explicitly configured otherwise.
- `guru` remains outside all student groups.

## Analysis

Membership is only one part of access. The directory must still be owned by the correct group and must grant group permissions. Lab 03 inspects initial permissions, and Lab 04 applies the final ownership and mode. Group names use underscores while directory names use hyphens; keep them consistent when running commands.

## Evidence

Evidence files in `evidence/`:

| File | Shows |
|---|---|
| `group-membership.png` | The six `usermod -aG` commands followed by `id` output for each student |
| `verify-group-membership.png` | `groups` output for `siswa1`–`siswa6`, each showing the matching `kelompok_*` group |

Screenshots:

![group-membership.png](evidence/group-membership.png)

![verify-group-membership.png](evidence/verify-group-membership.png)

If evidence is missing, it is not yet available. Do not create placeholder images.

## Conclusion

Correct group membership makes group-based directory permissions meaningful. With students in the right groups and the teacher excluded, the system can separate student access while allowing a separate teacher ACL rule.
