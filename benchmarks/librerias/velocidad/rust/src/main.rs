// medicion/velocidad2/rust — mismas tareas que bench.cfv. Mediana de 3.
use std::{fs, hint::black_box, io::Read, time::Instant};
fn medir<F: FnMut()>(mut f: F) -> f64 {
    let mut t = vec![];
    for _ in 0..3 { let s = Instant::now(); let mut n = 0u32; while n == 0 || s.elapsed().as_secs_f64() < 1.0 { f(); n += 1 } t.push(s.elapsed().as_secs_f64() * 1000.0 / n as f64) }
    t.sort_by(|a, b| a.partial_cmp(b).unwrap()); t[1]
}
fn mbs(b: usize, ms: f64) -> f64 { b as f64 / 1048576.0 / (ms / 1000.0) }
fn main() {
    for n in ["twitter.json", "canada.json", "citm_catalog.json"] {
        let d = fs::read(n).unwrap();
        println!("serde_json_{}\t{:.2} MB/s", n, mbs(d.len(), medir(|| { black_box(serde_json::from_slice::<serde_json::Value>(&d).unwrap()); })));
        println!("simd_json_{}\t{:.2} MB/s", n, mbs(d.len(), medir(|| { let mut c = d.clone(); black_box(simd_json::to_owned_value(&mut c).unwrap()); })));
    }
    let sh = fs::read_to_string("sherlock.txt").unwrap();
    for p in ["Sherlock Holmes", "Sherlock|Holmes|Watson|Irene|Adler", "[a-zA-Z]+ing", r"\w+\s+Holmes", "[0-9]+"] {
        let re = regex::Regex::new(p).unwrap();
        let c = re.find_iter(&sh).count();
        println!("regex /{}/\t{:.2} MB/s\t({} coincidencias)", p, mbs(sh.len(), medir(|| { black_box(re.find_iter(&sh).count()); })), c);
    }
    for f in ["dickens", "xml", "x-ray"] {
        let d = fs::read(format!("silesia/{}", f)).unwrap();
        let gz = fs::read(format!("{}.gz", f)).unwrap();
        let zs = fs::read(format!("{}.zst", f)).unwrap();
        println!("gunzip_{}\t{:.2} MB/s", f, mbs(d.len(), medir(|| { let mut o = vec![]; flate2::read::GzDecoder::new(&gz[..]).read_to_end(&mut o).unwrap(); black_box(o); })));
        let l4 = lz4_flex::compress_prepend_size(&d);
        println!("lz4_descomprimir_{}\t{:.2} MB/s", f, mbs(d.len(), medir(|| { black_box(lz4_flex::decompress_size_prepended(&l4).unwrap()); })));
        println!("zstd_descomprimir_{}\t{:.2} MB/s", f, mbs(d.len(), medir(|| { black_box(zstd::decode_all(&zs[..]).unwrap()); })));
        let c = { let mut e = flate2::write::GzEncoder::new(vec![], flate2::Compression::new(6)); std::io::Write::write_all(&mut e, &d).unwrap(); e.finish().unwrap() };
        println!("gzip_{}\t{:.2} MB/s\trazón {:.3}", f, mbs(d.len(), medir(|| { let mut e = flate2::write::GzEncoder::new(vec![], flate2::Compression::new(6)); std::io::Write::write_all(&mut e, &d).unwrap(); black_box(e.finish().unwrap()); })), d.len() as f64 / c.len() as f64);
        println!("lz4_comprimir_{}\t{:.2} MB/s\trazón {:.3}", f, mbs(d.len(), medir(|| { black_box(lz4_flex::compress_prepend_size(&d)); })), d.len() as f64 / l4.len() as f64);
        let z = zstd::encode_all(&d[..], 3).unwrap();
        println!("zstd_comprimir_{}\t{:.2} MB/s\trazón {:.3}", f, mbs(d.len(), medir(|| { black_box(zstd::encode_all(&d[..], 3).unwrap()); })), d.len() as f64 / z.len() as f64);
    }
    use sha2::Digest; use chacha20poly1305::{aead::{Aead, KeyInit}, ChaCha20Poly1305, Nonce};
    let m = vec![7u8; 16384]; let k = [1u8; 32]; let c = ChaCha20Poly1305::new_from_slice(&k).unwrap(); let n = Nonce::from_slice(&[0u8; 12]);
    println!("sha256_16k\t{:.2} MB/s", mbs(16384, medir(|| { black_box(sha2::Sha256::digest(&m)); })));
    println!("chacha20poly1305_16k\t{:.2} MB/s", mbs(16384, medir(|| { black_box(c.encrypt(n, &m[..]).unwrap()); })));
}
