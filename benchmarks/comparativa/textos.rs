fn main() {
    let n = 300000; let mut partes: Vec<String> = Vec::new();
    for i in 0..n { partes.push(format!("elemento-{}", i)); }
    let unido = partes.join(",");
    let trozos: Vec<String> = unido.split(',').map(|s| s.to_string()).collect();
    let mut total: i64 = 0; for t in &trozos { total += t.len() as i64; }
    let mut s = String::new(); for _ in 0..200000 { s = s + "ab"; }
    println!("{}", total + unido.len() as i64 + s.len() as i64);
}
