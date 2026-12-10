use serde_json::{json, Value};
fn main() {
    let mut registros: Vec<Value> = Vec::new();
    for i in 0..100000i64 {
        registros.push(json!({"id": i, "nombre": format!("usuario {}", i), "activo": i % 3 == 0, "puntos": [i, i + 1, i + 2]}));
    }
    let registros = Value::Array(registros);
    let mut total: i64 = 0; let mut largo = 0usize;
    for _ in 0..3 {
        let t = serde_json::to_string(&registros).unwrap();
        largo = t.len();
        let de_vuelta: Value = serde_json::from_str(&t).unwrap();
        for r in de_vuelta.as_array().unwrap() {
            if r["activo"].as_bool().unwrap() { total += r["id"].as_i64().unwrap() + r["puntos"][1].as_i64().unwrap(); }
        }
    }
    println!("{}", total + largo as i64);
}
