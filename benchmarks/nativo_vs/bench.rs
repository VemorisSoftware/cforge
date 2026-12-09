// benchmarks/nativo_vs/bench.rs — mismas pruebas que bench.cfv.
use std::hint::black_box;
use std::time::Instant;
#[inline(never)]
fn fib(n: i64) -> i64 { if n < 2 { n } else { fib(n - 1) + fib(n - 2) } }
#[inline(never)]
fn primos(n: i64) -> i64 {
    let mut cantidad = 0;
    let mut c = 2;
    while c <= n {
        let mut d = 2; let mut primo = true;
        while d * d <= c && primo { if c % d == 0 { primo = false; } d += 1; }
        if primo { cantidad += 1; }
        c += 1;
    }
    cantidad
}
#[inline(never)]
fn adler(datos: &[u8]) -> i64 {
    let (mut a, mut b) = (1i64, 0i64);
    for &x in datos { a = (a + x as i64) % 65521; b = (b + a) % 65521; }
    b * 65536 + a
}
#[inline(never)]
fn bucle_suma(n: i64) -> i64 { let mut s = 0; let mut i = 0; while i < n { s = (s * 31 + i % 7) % 1000000007; i += 1; } s }
#[inline(never)]
fn ordenar_lcg(n: i64) -> i64 {
    let mut l = Vec::new(); let mut x: i64 = 12345;
    for _ in 0..n { x = (x * 1103515245 + 12345) % 2147483648; l.push(x); }
    l.sort_unstable();
    l[0] + l[(n / 2) as usize] + l[(n - 1) as usize]
}
fn medir(nombre: &str, f: &dyn Fn() -> i64) {
    let mut mejor = f64::MAX; let mut r = 0;
    for _ in 0..3 { let a = Instant::now(); r = f(); let t = a.elapsed().as_secs_f64() * 1e3; if t < mejor { mejor = t; } }
    println!("BENCH {} {:.0} {}", nombre, mejor, r);
}
fn main() {
    let datos: Vec<u8> = (0..16777216i64).map(|k| ((k * 7 + 3) % 256) as u8).collect();
    medir("fib", &|| black_box(fib(black_box(38))));
    medir("primos", &|| black_box(primos(black_box(1000000))));
    medir("adler", &|| black_box(adler(black_box(&datos))));
    medir("bucle_suma", &|| black_box(bucle_suma(black_box(100000000))));
    medir("ordenar", &|| black_box(ordenar_lcg(black_box(1000000))));
}
