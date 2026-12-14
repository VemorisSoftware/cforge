fn sumador(n: i64) -> Box<dyn Fn(i64) -> i64> { Box::new(move |x| x + n) }
fn main() {
    let mut fs: Vec<Box<dyn Fn(i64) -> i64>> = Vec::new();
    for i in 0..1000 { fs.push(sumador(i)); }
    let mut total: i64 = 0;
    for _ in 0..20000 { for k in 0..1000 { total = fs[k](total) % 1000003; } }
    println!("{}", total);
}
