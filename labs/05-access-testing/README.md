# Lab 05 — Access Testing and ACL (C5–C6)

## Objective

Create sample assignment files, configure file ownership/permissions, test student access restrictions, and grant the teacher read-only access with ACL. This lab covers C5 (access testing for student files) and C6 (teacher ACL configuration).

## Background

Directory permissions control who can enter a directory and create/remove entries. File permissions control who can read or modify file contents. The teacher is not in the student groups, so standard group permissions cannot give the teacher read-only access without also granting write access. ACL adds named entries for `guru`.

## Linux Concepts

- `echo` writes text to standard output; `tee` writes standard output to a file and also displays it.
- Using `echo "text" | sudo tee FILE` allows writing into a protected directory because `tee` runs with elevated privileges. A redirect like `sudo echo "text" > FILE` is performed by the shell before `sudo`, so it may fail.
- File mode `660` gives owner and group read/write, others none.
- ACL extends standard permissions with entries such as `u:guru:rx` and `u:guru:r--`.
- Access ACL applies to the object; default ACL applies to new entries created in a directory.
- ACL mask can limit effective permissions for named entries and the group class.
- `chmod` can change the ACL mask. Recheck and reapply file ACL after final `chmod` if needed.
- Default ACL does not by itself guarantee a file will have the same effective rights; effective rights depend on mask and creation mode.

## Tools and Commands

### Part A — Access Testing (C5)

Create sample files:

```bash
echo "Ini adalah contoh tugas dari Kelompok A." | sudo tee /srv/pengumpulan-tugas/kelompok-a/tugas.txt

echo "Ini adalah contoh tugas dari Kelompok B." | sudo tee /srv/pengumpulan-tugas/kelompok-b/tugas.txt

echo "Ini adalah contoh tugas dari Kelompok C." | sudo tee /srv/pengumpulan-tugas/kelompok-c/tugas.txt
```

Set file ownership:

```bash
sudo chown root:kelompok_a /srv/pengumpulan-tugas/kelompok-a/tugas.txt
sudo chown root:kelompok_b /srv/pengumpulan-tugas/kelompok-b/tugas.txt
sudo chown root:kelompok_c /srv/pengumpulan-tugas/kelompok-c/tugas.txt
```

Set file permissions:

```bash
sudo chmod 660 /srv/pengumpulan-tugas/kelompok-a/tugas.txt
sudo chmod 660 /srv/pengumpulan-tugas/kelompok-b/tugas.txt
sudo chmod 660 /srv/pengumpulan-tugas/kelompok-c/tugas.txt
```

Student access test:

```bash
su - siswa1
whoami
ls /srv/pengumpulan-tugas/kelompok-a
touch /srv/pengumpulan-tugas/kelompok-a/hasil.txt
ls /srv/pengumpulan-tugas/kelompok-b
exit
```

### Part B — Teacher ACL Configuration (C6)

Directory ACL:

```bash
sudo setfacl -m u:guru:rx /srv/pengumpulan-tugas/kelompok-a
sudo setfacl -m u:guru:rx /srv/pengumpulan-tugas/kelompok-b
sudo setfacl -m u:guru:rx /srv/pengumpulan-tugas/kelompok-c
```

Default ACL:

```bash
sudo setfacl -m d:u:guru:rx /srv/pengumpulan-tugas/kelompok-a
sudo setfacl -m d:u:guru:rx /srv/pengumpulan-tugas/kelompok-b
sudo setfacl -m d:u:guru:rx /srv/pengumpulan-tugas/kelompok-c
```

File ACL:

```bash
sudo setfacl -m u:guru:r-- /srv/pengumpulan-tugas/kelompok-a/tugas.txt
sudo setfacl -m u:guru:r-- /srv/pengumpulan-tugas/kelompok-b/tugas.txt
sudo setfacl -m u:guru:r-- /srv/pengumpulan-tugas/kelompok-c/tugas.txt
```

Verification:

```bash
getfacl /srv/pengumpulan-tugas/kelompok-a
getfacl /srv/pengumpulan-tugas/kelompok-b
getfacl /srv/pengumpulan-tugas/kelompok-c

getfacl /srv/pengumpulan-tugas/kelompok-a/tugas.txt
getfacl /srv/pengumpulan-tugas/kelompok-b/tugas.txt
getfacl /srv/pengumpulan-tugas/kelompok-c/tugas.txt
```

Teacher access test:

```bash
su - guru
whoami

cat /srv/pengumpulan-tugas/kelompok-a/tugas.txt
cat /srv/pengumpulan-tugas/kelompok-b/tugas.txt
cat /srv/pengumpulan-tugas/kelompok-c/tugas.txt

touch /srv/pengumpulan-tugas/kelompok-a/file-baru.txt

exit
```

## Implementation Steps

1. Create `tugas.txt` in each group directory.
2. Set owner `root` and the matching group on each file.
3. Set mode `660`.
4. Test student access as `siswa1`.
5. Apply teacher directory ACL (`rx`).
6. Apply default ACL (`d:u:guru:rx`).
7. Apply teacher file ACL (`r--`) after the file mode is set.
8. Verify ACL with `getfacl`.
9. Test teacher read access and teacher write denial.

## Command Explanation

| Command | Explanation |
|---|---|
| `echo "text"` | Prints text to standard output. |
| `sudo tee FILE` | Writes standard input to the file with elevated privileges and echoes it. |
| `chown root:kelompok_a FILE` | Sets file owner/group. |
| `chmod 660 FILE` | Owner `rw-`, group `rw-`, others `---`. |
| `setfacl -m u:guru:rx DIR` | Adds access ACL for named user `guru`: read and execute/traverse. |
| `setfacl -m d:u:guru:rx DIR` | Adds default ACL for new entries in the directory. |
| `setfacl -m u:guru:r-- FILE` | Grants `guru` read-only access to the file. |
| `getfacl PATH` | Shows ACL entries, mask, and default ACL. |

Why `660` is suitable: group members can read and update the group’s assignment file, while other groups have no access.

Why the teacher needs `rx` on directories and `r` on files: directory `x` allows traversal and `r` allows listing; file `r` allows reading contents. No `w` is granted, so the teacher cannot modify file contents or create/remove entries.

Driver note: `chmod` can recalculate the ACL mask. If ACL is applied before the final `chmod`, the effective teacher permission can change. Reapply the file ACL after `chmod 660` and verify with `getfacl`.

Default ACL note: default ACL is an intent for new entries. Actual effective permissions depend on the ACL mask and creation mode; verify new files with `getfacl`.

## Verification

- `getfacl` on directories should show `user:guru:r-x` and `default:user:guru:r-x` entries (subject to mask visibility and system output).
- `getfacl` on files should show `user:guru:r--`.
- Check the `mask::` lines; effective permissions are limited by the mask.
- Student test: `siswa1` can list/create in `kelompok-a`; listing `kelompok-b` should be denied.
- Teacher test: `guru` can `cat` all three `tugas.txt`; `touch` in a group directory should be denied.

## Expected Results

Student expectations:

- `siswa1` can list `kelompok-a` and create `hasil.txt` there.
- `siswa1` cannot list `kelompok-b`; a `Permission denied` message is expected.

Teacher expectations:

- `guru` can read all `tugas.txt` files.
- `guru` cannot create `file-baru.txt`.
- `guru` cannot modify file contents.

These are expected behaviors from the configuration. Actual pass/fail must be supported by captured evidence; this document does not claim results that are not evidenced.

## Analysis

Reading and writing depend on different permission checks: reading a file requires file read permission and directory traversal; creating a file requires directory write and execute. The teacher’s `rx` on directories and `r--` on files are therefore intentional: it allows reading but blocks creation. ACL is necessary because the teacher is not a group member; adding the teacher to groups would grant group write rights. Denied operations are meaningful evidence that the rules work, not a failure.

## Evidence

Evidence files in `evidence/`:

| File | Shows |
|---|---|
| `isi-file-tugas.png` | The three `echo ... \| sudo tee .../tugas.txt` commands and the file contents they write |
| `chown-chmod-660.png` | `chown root:kelompok_*` and `chmod 660` applied to each `tugas.txt` |
| `student-own-other-group-access-denied.png` | `su - siswa1`: listing `kelompok-a` and creating `hasil.txt` succeed, listing `kelompok-b` is denied |
| `teacher-read-access.jpg` | The `setfacl -m u:guru:r--` commands applied to the three `tugas.txt` files |
| `teacher-write-denied.png` | The `setfacl -m u:guru:rx` commands applied to the three group directories |
| `configure-acl.png` | `getfacl` output for the three directories showing `user:guru:r-x` (and `getfacl` on the files, denied without root) |
| `verify-acl-in guru-session.png` | `su - guru`: `cat` of all three `tugas.txt` files succeeds, `touch file-baru.txt` is denied |

Screenshots:

![isi-file-tugas.png](evidence/isi-file-tugas.png)

![chown-chmod-660.png](evidence/chown-chmod-660.png)

![student-own-other-group-access-denied.png](evidence/student-own-other-group-access-denied.png)

![teacher-read-access.jpg](evidence/teacher-read-access.jpg)

![teacher-write-denied.png](evidence/teacher-write-denied.png)

![configure-acl.png](evidence/configure-acl.png)

![verify-acl-in guru-session.png](evidence/verify-acl-in%20guru-session.png)

If any file is missing, it is not yet available. Do not create placeholder or fabricated screenshots.

## Conclusion

Combining file permissions, directory permissions, and ACL produces the intended behavior: students are confined to their own group directory, while the teacher receives read-only access without group membership. ACL masks and `chmod` ordering must be verified, and default ACL effects on new files should be checked rather than assumed.
