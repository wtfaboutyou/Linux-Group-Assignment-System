# Lab 04 — Ownership and Permissions (C4)

## Objective

Configure ownership and permissions for each group directory so that members of the correct group can work in the directory, other students cannot, and setgid keeps group ownership consistent for new entries.

## Background

The initial directories may be readable or traversable by other users and may not be owned by the correct group. This lab applies explicit ownership (`chown`) and mode `2770` (`chmod`). The teacher ACL is configured in Lab 05.

## Linux Concepts

- Ownership: owner and group of a file/directory.
- `chown owner:group PATH` changes both owner and group.
- Permission mode `2770`: setgid plus `rwx` for owner, `rwx` for group, no access for others.
- Setgid on a directory: new files/subdirectories inherit the directory’s group (subject to system behavior and creation).
- Permission classes are checked for owner, then group, then others, with ACL evaluated when present.

## Tools and Commands

Ownership:

```bash
sudo chown root:kelompok_a /srv/pengumpulan-tugas/kelompok-a
sudo chown root:kelompok_b /srv/pengumpulan-tugas/kelompok-b
sudo chown root:kelompok_c /srv/pengumpulan-tugas/kelompok-c
```

Permissions:

```bash
sudo chmod 2770 /srv/pengumpulan-tugas/kelompok-a
sudo chmod 2770 /srv/pengumpulan-tugas/kelompok-b
sudo chmod 2770 /srv/pengumpulan-tugas/kelompok-c
```

Verification:

```bash
ls -ld /srv/pengumpulan-tugas/*
```

## Implementation Steps

1. Set owner `root` and the matching group for each directory.
2. Apply mode `2770`.
3. Verify owner, group, and mode with `ls -ld`.
4. Note the setgid indicator (`s` in the group execute position) and any ACL `+` marker.

## Command Explanation

| Command | Explanation |
|---|---|
| `chown root:kelompok_a PATH` | Sets owner `root` and group `kelompok_a`. |
| `chmod 2770 PATH` | Sets setgid and permissions `rwx` owner, `rwx` group, `---` others. |
| `ls -ld PATH` | Shows directory owner/group/mode. |

Understanding `2770` digit by digit:

- `2` = setgid special bit.
- `7` = owner: read, write, execute.
- `7` = group: read, write, execute.
- `0` = others: no read, no write, no execute.

Why owner is `root`: students should not be able to change directory ownership. Why group is the student group: group members need shared access. Why others get `0`: students from other groups must not access the directory.

Setgid helps preserve group inheritance: when a group member creates a file inside the directory, the file group should match the directory group. Always verify actual group ownership after creating files rather than assuming.

## Verification

- `ls -ld /srv/pengumpulan-tugas/*` should show `root:kelompok_x` and a mode like `drwxrws---` (or with ACL `+` if configured).
- Confirm setgid `s` appears for the group execute position.
- Confirm others have no access.

## Expected Results

- Each directory is owned by `root` with the matching group.
- Mode is `2770` with setgid active.
- Other students cannot list or enter directories that do not belong to their group.
- The directory is ready for file creation and ACL setup in Lab 05.

## Analysis

Ownership and mode are complementary: ownership determines which rules apply, and mode determines what those rules allow. Setgid reduces group ownership mistakes for collaborative directories. Once ACL is introduced, the `+` marker may appear; that does not replace the base mode, but adds entries that must be checked separately with `getfacl`.

## Evidence

Evidence files in `evidence/`:

| File | Shows |
|---|---|
| `chown-chmod-ls-ld.png` | The `chown root:kelompok_*` and `chmod 2770` commands for all three directories, plus the `ls -ld /srv/pengumpulan-tugas/*` verification output |

Screenshots:

![chown-chmod-ls-ld.png](evidence/chown-chmod-ls-ld.png)

If evidence is missing, it is not yet available. Do not create placeholders.

## Conclusion

The directories are now isolated by group and ready for assignment files. Standard permissions provide group write access and deny others, while setgid supports consistent group ownership for new entries.
