// benchmarks/wasm_js/funciones.rs — las mismas funciones en Rust (wasm32,
// sin wasm-bindgen): rustc --target wasm32-unknown-unknown -O --crate-type=cdylib
use std::alloc::{alloc as reservar, Layout};

#[no_mangle]
pub extern "C" fn fib(n: i64) -> i64 { if n < 2 { n } else { fib(n - 1) + fib(n - 2) } }

#[no_mangle]
pub extern "C" fn primos(n: i64) -> i64 {
    let mut cantidad = 0;
    let mut c = 2;
    while c <= n {
        let mut d = 2;
        let mut primo = true;
        while d * d <= c && primo { if c % d == 0 { primo = false; } d += 1; }
        if primo { cantidad += 1; }
        c += 1;
    }
    cantidad
}

#[no_mangle]
pub extern "C" fn reservar_bytes(n: usize) -> *mut u8 {
    unsafe { reservar(Layout::from_size_align(n.max(1), 1).unwrap()) }
}

#[no_mangle]
pub extern "C" fn adler(p: *const u8, n: usize) -> i64 {
    let datos = unsafe { std::slice::from_raw_parts(p, n) };
    let (mut a, mut b) = (1i64, 0i64);
    for &x in datos { a = (a + x as i64) % 65521; b = (b + a) % 65521; }
    b * 65536 + a
}

#[no_mangle]
pub extern "C" fn sumar(a: i64, b: i64) -> i64 { a + b }
