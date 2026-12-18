# backupx

`backupx` makes timestamped backups of files and restores earlier versions.

## Usage

### Download

Download the archive for your computer from the [latest release](../../releases/latest), then extract it. The archive name identifies its operating system and processor type.

Open Terminal (macOS or Linux) or PowerShell (Windows) in the folder containing the extracted program. Replace the example file path below with the file you want to back up.

### Save a backup

macOS or Linux:

```sh
./backupx "/path/to/notes.txt"
```

Windows PowerShell:

```powershell
.\backupx.exe "C:\path\to\notes.txt"
```

### List backups

macOS or Linux:

```sh
./backupx "/path/to/notes.txt" --list
```

Windows PowerShell:

```powershell
.\backupx.exe "C:\path\to\notes.txt" --list
```

### Restore a backup

Restore the newest backup:

macOS or Linux:

```sh
./backupx "/path/to/notes.txt" --restore
```

Windows PowerShell:

```powershell
.\backupx.exe "C:\path\to\notes.txt" --restore
```

To restore an older backup, add its number from the list. For example, `2` restores the second-newest backup:

macOS or Linux:

```sh
./backupx "/path/to/notes.txt" --restore 2
```

Windows PowerShell:

```powershell
.\backupx.exe "C:\path\to\notes.txt" --restore 2
```

If the file currently exists, its contents are saved as a new backup before the selected version is restored.

Backups are stored beside the original file in a hidden `.backupx` folder, grouped by filename. For example, backups of `docs/notes.txt` are kept in `docs/.backupx/notes.txt/`. The list is newest first, and backup number `1` is the latest.

## For developers

### Requirements

- Rust and Cargo with support for the Rust 2024 edition

### Build and install

Build the project from its root directory:

```sh
cargo build --release
```

The executable will be at `target/release/backupx`. To install it into Cargo's binary directory, run:

```sh
cargo install --path .
```

### Automated releases

Every push to the `master` branch runs the GitHub Actions release workflow. It builds packages for Linux, macOS, and Windows, then publishes them as assets on a GitHub Release tagged with the commit SHA. If a workflow run is retried, it updates that commit's existing release packages.
