use std::env;
use std::fs;
use std::path::Path;

fn main() {
    let args: Vec<String> = env::args().collect();
    let file = Path::new(&args[1]);
    let name = file.file_name().expect("Expected a filename");
    let folder = file.with_file_name(".backupx").join(name);

    fs::create_dir_all(&folder).expect("Could not create the backup directory");
    let timestamp = chrono::Utc::now().format("%Y-%m-%d_%H-%M-%S%.9f").to_string();
    let destination = folder.join(timestamp);
    fs::copy(file, &destination).expect("Could not copy the file");
    println!("Saved {}", destination.display());
}
