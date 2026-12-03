struct Nodo { i: Option<Box<Nodo>>, d: Option<Box<Nodo>> }
fn crear(d: i32) -> Box<Nodo> { if d == 0 { Box::new(Nodo { i: None, d: None }) } else { Box::new(Nodo { i: Some(crear(d - 1)), d: Some(crear(d - 1)) }) } }
fn contar(t: &Nodo) -> i64 { match (&t.i, &t.d) { (Some(i), Some(d)) => 1 + contar(i) + contar(d), _ => 1 } }
fn main() {
    let maximo = 18; let largo = crear(maximo); let mut total: i64 = 0;
    let mut d = 4; while d <= maximo { let veces = (1i64 << (maximo - d + 4)) / 16; for _ in 0..veces { total += contar(&crear(d)); } d += 2; }
    println!("{}", total + contar(&largo));
}
