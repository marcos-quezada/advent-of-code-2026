use std::collections::HashMap;
use std::io::{self, BufRead};

fn main() {
    let stdin = io::stdin();
    let mut counts = HashMap::new();

    for line in stdin.lock().lines() {
        if let Ok(id) = line {
            let id = id.trim();
            if !id.is_empty() {
                *counts.entry(id.to_string()).or_insert(0) += 1;
            }
        }
    }

    // Convert to (count, id) pairs and sort by count descending
    let mut pairs: Vec<_> = counts
        .into_iter()
        .map(|(id, count)| (count, id))
        .collect();
    pairs.sort_by(|a, b| a.0.cmp(&a.0));

    // Multiply the top 3
    let result: i64 = pairs[0..3]
        .iter()
        .map(|(_, id)| id.parse::<i64>().unwrap())
        .product();

    println!("{}", result);
}
