# Lab 03 — Permission Analysis (C3)

## Objective

Create the assignment directory structure and analyze the initial ownership and permission before applying the final configuration.

## Background

Creating directories with `mkdir` only establishes the structure. The initial owner, group, and mode usually come from the creating user and the system `umask`. Before changing permissions, it is important to inspect the actual initial state so that later changes can be compared and explained.

## Linux Concepts

- Permission string format: file type + owner + group + others (for example, `drwxr-xr-x`).
- On directories: `r` allows listing, `w` allows creating/deleting entries, `x` allows traversal/entering.
- Numeric values: `r=4`, `w=2`, `x=1`.
- `umask` affects newly created directories/files and can change from system to system.
- `ls -ld` shows the directory itself; `ls -l` lists contents; `stat` shows detailed metadata.

## Tools and Commands

Create the structure:

```bash
sudo mkdir -p /srv/pengumpulan-tugas/kelompok-a
sudo mkdir -p /srv/pengumpulan-tugas/kelompok-b
sudo mkdir -p /srv/pengumpulan-tugas/kelompok-c
```

Inspect initial state:

```bash
ls -ld /srv/pengumpulan-tugas
ls -l /srv/pengumpulan-tugas

stat /srv/pengumpulan-tugas/kelompok-a
stat /srv/pengumpulan-tugas/kelompok-b
stat /srv/pengumpulan-tugas/kelompok-c
```

## Implementation Steps

1. Create the main and group directories.
2. Run `ls -ld` and `ls -l` to view directory metadata and contents.
3. Run `stat` on each group directory.
4. Record owner, group, and mode (octal and symbolic) as observed.

## Command Explanation

| Command | Explanation |
|---|---|
| `sudo mkdir -p PATH` | Creates directories and parents if needed; `-p` avoids errors if they already exist. |
| `ls -ld PATH` | Shows metadata of the directory itself. |
| `ls -l PATH` | Lists contents with permissions. |
| `stat PATH` | Shows inode/metadata details, numeric IDs, and mode. |

What to look for in output:

- Owner and group names (or numeric UID/GID).
- Symbolic mode (for example `drwxr-xr-x`).
- Octal mode (for example `0755`).
- Inode, link count, and timestamps.

Do not invent `stat` output. If actual output is not captured, describe how to read it and record it later.

## Verification

- Confirm `/srv/pengumpulan-tugas` and the three subdirectories exist.
- Confirm you can identify owner, group, and mode from `ls`/`stat`.
- Note whether the initial mode allows others to read or traverse.

## Expected Results

- Directories exist in the required layout.
- Initial permissions are typically based on the environment (often `755` for directories under a default `022` umask).
- The directories are not yet configured with final group ownership and `2770`; that is Lab 04.

## Analysis

The initial state is useful as a baseline. If others can read/traverse the directory, it is too open for group submissions. The next lab tightens access by setting group ownership and mode `2770`. Recording actual initial values also helps explain why changes are needed.

## Evidence

Evidence files in `evidence/`:

| File | Shows |
|---|---|
| `initial-folder-permission.jpg` | The `sudo mkdir -p` commands that create `/srv/pengumpulan-tugas` and the three group directories |
| `permission-analysis.png` | `ls -ld`, `ls -l`, and `stat` output for `/srv/pengumpulan-tugas` and each group directory (owner, group, and mode) |

Screenshots:

![initial-folder-permission.jpg](evidence/initial-folder-permission.jpg)

![permission-analysis.png](evidence/permission-analysis.png)

If evidence is missing, it is not yet available. Do not create placeholders.

## Conclusion

The directory structure is now ready for configuration. Analyzing initial permissions shows why ownership and mode must be set explicitly instead of relying on defaults.
