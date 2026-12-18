pub fn newest_first(mut names: Vec<String>) -> Vec<String> {
    names.sort();
    names.reverse();
    names
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn puts_newest_first() {
        let older = String::from("2026-12-18_09-00-00.000000000");
        let newer = String::from("2026-12-18_10-00-00.000000000");
        let names = vec![older.clone(), newer.clone()];

        assert_eq!(newest_first(names), vec![newer, older]);
    }
}
