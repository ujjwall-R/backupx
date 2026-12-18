# backupx

`backupx` is a small command-line tool for creating timestamped copies of a file and restoring an earlier copy when needed.

## Requirements

- Rust and Cargo with support for the Rust 2024 edition

## Build and install

Build the project from its root directory:

```sh
cargo build --release
```

The executable will be at `target/release/backupx`. To install it into Cargo's binary directory so you can run `backupx` from your shell, use:

```sh
cargo install --path .
```

## Usage

```text
backupx <FILE> [--list | --restore [N]]
```

With only a file path, `backupx` saves a snapshot of that existing file:

```sh
backupx notes.txt
```

Use `--list` to show available snapshots, newest first:

```sh
backupx notes.txt --list
```

Use `--restore` to restore the newest snapshot. Pass a one-based number to restore an older snapshot from the list; for example, `2` restores the second-newest snapshot:

```sh
backupx notes.txt --restore
backupx notes.txt --restore 2
```

You can also run the commands without installing the executable by using `cargo run`:

```sh
cargo run -- notes.txt
cargo run -- notes.txt --list
cargo run -- notes.txt --restore 2
```

Quote paths that contain spaces:

```sh
backupx "project notes/meeting notes.txt" --list
```

## Where snapshots are stored

Snapshots are stored beside the source file in a hidden `.backupx` directory, grouped by the original filename. For example, snapshots for `docs/notes.txt` are stored in `docs/.backupx/notes.txt/`.

Each snapshot has a UTC timestamp in its filename. The list is ordered newest first, so snapshot number `1` is the latest one.

When restoring over a file that already exists, `backupx` first saves that current version as a new snapshot, then restores the selected snapshot. This keeps the version being replaced available in the backup list.
