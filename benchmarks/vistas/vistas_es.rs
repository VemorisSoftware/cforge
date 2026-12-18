// Vistas en español: como vistas.rs, con tildes y ñ; cuenta caracteres.
fn suma(v: &[i64]) -> i64 { v.iter().sum() }
fn main() {
    let n = 200000;
    let mut csv = String::new();
    for i in 0..n { csv.push_str(&format!("{},señor-ñandú-{},{}\n", i, i, i % 1000)); }
    let (mut largo, mut total) = (0i64, 0i64);
    for linea in csv.lines() {
        let mut c = linea.split(',');
        c.next();
        largo += c.next().unwrap().chars().count() as i64;
        total += c.next().unwrap().parse::<i64>().unwrap();
    }
    let v: Vec<i64> = (0..1000000).collect();
    let mut ventanas = 0i64;
    let mut i = 0;
    while i + 16 <= v.len() { ventanas += suma(&v[i..i + 16]); i += 4; }
    println!("{}", largo + total + ventanas);
}
