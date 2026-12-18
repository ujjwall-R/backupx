use std::env;
use std::error::Error;
use std::fs;
use std::path::Path;
use std::process;

use backupx::newest_first;

fn main() {
    let args: Vec<String> = env::args().collect();

    let config = Config::build(&args).unwrap_or_else(|err| {
        eprintln!("Problem parsing arguments: {err}");
        process::exit(1);
    });

    if let Err(e) = run(config) {
        eprintln!("Application error: {e}");
        process::exit(1);
    }
}

struct Config {
    file_path: String,
    command: String,
    number: usize,
}

impl Config {
    fn build(args: &[String]) -> Result<Config, &'static str> {
        if args.len() < 2 || args.len() > 4 {
            return Err("usage: backupx FILE [--list | --restore [N]]");
        }

        let file_path = args[1].clone();
        let mut command = String::from("save");
        let mut number = 1;

        if args.len() >= 3 {
            command = args[2].clone();
            if command != "--list" && command != "--restore" {
                return Err("expected --list or --restore");
            }
        }

        if args.len() == 4 {
            if command != "--restore" {
                return Err("only --restore takes a number");
            }
            if let Ok(n) = args[3].parse::<usize>() {
                number = n;
            } else {
                return Err("expected a positive number");
            }
            if number == 0 {
                return Err("backup numbers start at 1");
            }
        }

        Ok(Config { file_path, command, number })
    }
}

fn save(file: &Path, folder: &Path) -> Result<(), Box<dyn Error>> {
    if !file.is_file() {
        return Err("expected an existing file".into());
    }

    fs::create_dir_all(folder)?;
    let name = chrono::Utc::now().format("%Y-%m-%d_%H-%M-%S%.9f").to_string();
    let destination = folder.join(name);

    if destination.exists() {
        return Err("backup already exists, try again".into());
    }

    fs::copy(file, &destination)?;
    println!("Saved {}", destination.display());
    Ok(())
}

fn run(config: Config) -> Result<(), Box<dyn Error>> {
    let file = Path::new(&config.file_path);
    let name = file.file_name().ok_or("expected a filename")?;
    let folder = file.with_file_name(".backupx").join(name);

    if config.command == "save" {
        return save(file, &folder);
    }

    let mut names = Vec::new();
    if folder.exists() {
        for entry in fs::read_dir(&folder)? {
            let entry = entry?;
            if entry.path().is_file() {
                let name = entry.file_name();
                names.push(name.to_string_lossy().to_string());
            }
        }
    }
    let names = newest_first(names);

    if config.command == "--list" {
        if names.is_empty() {
            println!("No backups yet");
        }
        let mut number = 1;
        for name in names {
            println!("{number}  {name}");
            number += 1;
        }
        return Ok(());
    }

    if config.number > names.len() {
        return Err("no such backup, check --list".into());
    }

    let selected = folder.join(&names[config.number - 1]);

    if file.exists() {
        save(file, &folder)?;
    }

    fs::copy(&selected, file)?;
    println!("Restored {}", selected.display());
    Ok(())
}

