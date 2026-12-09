//! herramientas/videos/interop/rust/pila — crate con genéricos y un trait genérico.
#[derive(Debug, Clone, Default)]
pub struct Pila<T> { items: Vec<T> }

impl<T: Clone> Pila<T> {
    pub fn new() -> Self { Pila { items: Vec::new() } }
    pub fn len(&self) -> usize { self.items.len() }
    pub fn todos(&self) -> Vec<T> { self.items.clone() }
}

pub trait Contenedor<T> {
    fn meter(&mut self, x: T);
    fn sacar(&mut self) -> Option<T>;
}

impl<T: Clone> Contenedor<T> for Pila<T> {
    fn meter(&mut self, x: T) { self.items.push(x); }
    fn sacar(&mut self) -> Option<T> { self.items.pop() }
}
