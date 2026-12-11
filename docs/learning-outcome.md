# Learning Outcomes

## 1. Introduction

This document explains the Linux concepts used in the Linux Group Assignment System and connects each concept to the project implementation.

## 2. Linux User Management

- Meaning: user accounts represent people or roles in the system (for example, `siswa1`, `guru`). Linux uses numeric UIDs internally.
- Function: authentication and ownership; files and processes are associated with users.
- Commands used: `useradd`, `passwd`, `getent passwd`, `id`, `whoami`.
- Project example: create six student accounts and one teacher account with `useradd -m`, then verify with `getent passwd`.
- Benefit: accountability and the ability to apply different access rules per user.

## 3. Linux Group Management

- Meaning: groups are named sets of users identified by GIDs.
- Function: group-based access control so many users can share permissions on directories/files.
- Commands used: `groupadd`, `usermod -aG`, `getent group`, `groups`.
- Project example: create `kelompok_a`, `kelompok_b`, `kelompok_c` and add students to the matching group.
- Benefit: access can be managed per team without changing permissions for every user separately.

## 4. File Ownership

- Meaning: each file or directory has an owner (user) and a group.
- Function: `chown` sets ownership; Linux checks owner/group/other based on ownership and current user context.
- Commands used: `chown`, `ls -l`, `ls -ld`, `stat`.
- Project example: set directories to `root:kelompok_x` and files `tugas.txt` to `root:kelompok_x`.
- Benefit: clear control of who owns the object and which group rules apply.

## 5. Linux File Permissions

- Meaning: permissions define read (`r`), write (`w`), execute (`x`) for owner, group, and others.
- Function: `chmod` changes permission bits. On directories, `r` allows listing, `w` allows creating or removing entries, and `x` allows traversal/entry.
- Commands used: `chmod`, `ls -ld`, `stat`.
- Project example: directories use `2770`, assignment files use `660`.
- Benefit: restricts access so only intended users/groups can work in directories or read files.

Key differences in this project:

- Owner vs group: owner is usually `root`; group is the student group that members share.
- Permission vs ACL: permissions cover owner/group/others; ACL adds named users/groups (for `guru`).
- Directory permission vs file permission: directory `x` allows traversal; file `x` is not used for text files here, but directory rules affect access to entries.
- Access ACL vs default ACL: access ACL applies to the object; default ACL on a directory influences new entries but does not change existing ones and is still affected by mask and creation mode.
- Setgid vs normal permissions: setgid (`2` in the first digit of a four-digit mode) on a directory helps new entries inherit the directory group.

## 6. Special Permissions: setgid

- Meaning: the setgid bit on a directory makes new files and subdirectories inherit the directory’s group.
- Function: supports collaborative group directories.
- Command used: `chmod 2770 ...` (or symbolic forms).
- Project example: `kelompok-a`, `kelompok-b`, `kelompok-c` use `2770`.
- Benefit: reduces group ownership mistakes when different group members create files.

## 7. Access Control List (ACL)

- Meaning: ACL extends standard permissions with entries like `u:username:perms`.
- Function: `setfacl` sets ACL entries; `getfacl` shows them. ACL mask can limit effective permissions of named entries.
- Commands used: `setfacl`, `getfacl`.
- Project example:
  - `u:guru:rx` on directories (traverse/list as needed).
  - `u:guru:r--` on `tugas.txt` files.
  - `d:u:guru:rx` as default ACL on directories (intent for new entries; verify after creation).
- Benefit: gives teacher read-only access without adding `guru` to every student group.

Important notes:

- `chmod` can affect the ACL mask in some cases; after permission changes, ACLs should be checked with `getfacl` and reapplied if needed.
- Default ACL does not guarantee the same effective permissions on every new file without checking mask and file creation mode.

## 8. User Access Testing

- Meaning: verify behavior by switching users and performing real operations.
- Function: confirms configuration matches expected results.
- Commands used: `su -`, `whoami`, `ls`, `touch`, `cat`, `exit`.
- Project example: test `siswa1` can read/write in `kelompok-a` but not in `kelompok-b`; test `guru` can read all `tugas.txt` but cannot create files.
- Benefit: turns configuration into observable, testable behavior.

## 9. Problems and Troubleshooting

Common issues and checks:

- Permission denied unexpectedly: check ownership (`ls -ld`, `stat`), mode (`chmod`), group membership (`groups`, `id`), and ACL (`getfacl`).
- Teacher cannot read after `chmod`: ACL mask may have changed; verify and restore ACL entries if required.
- New files have wrong group: confirm setgid on directory and that files are created inside it.
- Commands not found (`setfacl`): install the `acl` package.
- Testing wrong session: use `su - USER` to load a fresh login shell and group memberships.

## 10. Skills Acquired

- Creating and verifying users and groups.
- Managing supplementary group membership safely with `usermod -aG`.
- Reading symbolic/numeric permissions and interpreting directory vs file behavior.
- Configuring ownership and permissions with `chown` and `chmod`, including setgid.
- Applying and verifying ACL with `setfacl` and `getfacl`.
- Designing read-only delegated access without broad group changes.
- Performing access tests and documenting expected vs verified results.
- Writing basic Bash scripts with checks and safe iteration.

## 11. Conclusion

The project connects Linux theory to practice: identities, groups, permissions, setgid, and ACL work together to solve a shared-account problem. Careful verification with `getfacl` and access tests is necessary because ACL behavior depends on masks, defaults, and the order of operations.
