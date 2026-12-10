trait Figura { fn area(&self) -> i64; }
struct Rectangulo { a: i64, b: i64 }
struct Triangulo { a: i64, b: i64 }
struct Marco { a: i64, b: i64 }
impl Figura for Rectangulo { fn area(&self) -> i64 { self.a * self.b } }
impl Figura for Triangulo { fn area(&self) -> i64 { self.a * self.b / 2 } }
impl Figura for Marco { fn area(&self) -> i64 { 2 * (self.a + self.b) } }
fn main() {
    let mut figuras: Vec<Box<dyn Figura>> = Vec::new();
    let mut i: i64 = 0;
    while i < 999 {
        figuras.push(Box::new(Rectangulo { a: i % 7 + 2, b: i % 5 + 2 }));
        figuras.push(Box::new(Triangulo { a: i % 9 + 2, b: 4 }));
        figuras.push(Box::new(Marco { a: i % 3 + 1, b: i % 11 + 1 }));
        i += 3;
    }
    let mut total: i64 = 0;
    for _ in 0..30000 { for k in 0..999 { total = (total + figuras[k].area()) % 1000003; } }
    println!("{}", total);
}
