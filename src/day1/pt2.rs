use std::io::{self, BufRead, BufReader};

fn main() {
    let mut counts = [0u32; 1000];

    let stdin = io::stdin();
    let reader = BufReader::with_capacity(65536, stdin.lock());

    for line in reader.lines() {
        if let Ok(line) = line {
            line.trim().parse::<usize>()
                .ok()
                .filter(|&id| id < counts.len())
                .map(|id| counts[id] += 1);
        }
    }

    let mut all_counts: Vec<_> = counts
        .iter()
        .enumerate()
        .filter(|(_, &count)| count > 0)
        .map(|(id, &count)| (count, id))
        .collect();

    all_counts.sort_unstable_by_key(|&(count, _)| count);

    let result = (all_counts[0].1 as u64)
               * (all_counts[1].1 as u64)
               * (all_counts[2].1 as u64);

    println!("{}", result);
}
