use std::thread;
fn trabajo(k: i64) -> i64 { let mut s = 0; for i in 0..1000 { s += (i * k) % 7; } s }
fn main() {
    let mut ts = Vec::new();
    for k in 0..10000i64 { ts.push(thread::spawn(move || trabajo(k))); }
    let mut total = 0;
    for t in ts { total += t.join().unwrap(); }
    println!("{}", total);
}
