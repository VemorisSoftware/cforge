use std::collections::HashMap;
fn main() {
    let n = 400000; let mut m: HashMap<String, i64> = HashMap::new();
    for i in 0..n { m.insert(format!("k{}", i), i); }
    let mut suma: i64 = 0; for i in 0..n { suma += m[&format!("k{}", i)]; }
    let mut i = 0; while i < n { *m.get_mut(&format!("k{}", i)).unwrap() += 1; i += 2; }
    println!("{}", suma + m.len() as i64 + m["k0"]);
}
