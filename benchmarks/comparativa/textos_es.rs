// Textos en español: cuenta caracteres (chars().count()), como longitud().
fn main() {
    let n = 300000; let mut partes: Vec<String> = Vec::new();
    for i in 0..n { partes.push(format!("canción-ñandú-{}", i)); }
    let unido = partes.join(",");
    let trozos: Vec<String> = unido.split(',').map(|s| s.to_string()).collect();
    let mut total: i64 = 0; for t in &trozos { total += t.chars().count() as i64; }
    let mut s = String::new(); for _ in 0..200000 { s = s + "ñá"; }
    println!("{}", total + unido.chars().count() as i64 + s.chars().count() as i64);
}
