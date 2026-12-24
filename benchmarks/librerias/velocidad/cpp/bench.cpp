// medicion/velocidad2/cpp — mismas tareas que bench.cfv: simdjson y nlohmann/json,
// std::regex y PCRE2 (JIT), zlib, OpenSSL (SHA-256, ChaCha20-Poly1305). Mediana de 3.
#include "../simdjson/singleheader/simdjson.h"
#include "../nlohmann/single_include/nlohmann/json.hpp"
#define PCRE2_CODE_UNIT_WIDTH 8
#include <pcre2.h>
#include <zlib.h>
#include <openssl/evp.h>
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <fstream>
#include <functional>
#include <regex>
#include <sstream>
#include <vector>
using namespace std;
static string leer(const string &p) { ifstream f(p, ios::binary); stringstream s; s << f.rdbuf(); return s.str(); }
static double medir(function<void()> f) {
  vector<double> t;
  for (int r = 0; r < 3; r++) {
    auto s = chrono::steady_clock::now(); int n = 0; double e = 0;
    while (n == 0 || e < 1.0) { f(); n++; e = chrono::duration<double>(chrono::steady_clock::now() - s).count(); }
    t.push_back(e * 1000 / n);
  }
  sort(t.begin(), t.end()); return t[1];
}
static double mbs(size_t b, double ms) { return b / 1048576.0 / (ms / 1000.0); }
volatile size_t sumidero;
int main() {
  for (string n : {"twitter.json", "canada.json", "citm_catalog.json"}) {
    string d = leer(n);
    simdjson::dom::parser p; simdjson::padded_string ps(d);
    printf("simdjson_%s\t%.2f MB/s\n", n.c_str(), mbs(d.size(), medir([&] { auto r = p.parse(ps); sumidero = r.error(); })));
    printf("nlohmann_%s\t%.2f MB/s\n", n.c_str(), mbs(d.size(), medir([&] { auto j = nlohmann::json::parse(d); sumidero = j.size(); })));
  }
  string sh = leer("sherlock.txt");
  for (string pat : {"Sherlock Holmes", "Sherlock|Holmes|Watson|Irene|Adler", "[a-zA-Z]+ing", "\\w+\\s+Holmes", "[0-9]+"}) {
    regex re(pat);
    size_t c = distance(sregex_iterator(sh.begin(), sh.end(), re), sregex_iterator());
    printf("std_regex /%s/\t%.2f MB/s\t(%zu coincidencias)\n", pat.c_str(), mbs(sh.size(), medir([&] { sumidero = distance(sregex_iterator(sh.begin(), sh.end(), re), sregex_iterator()); })), c);
    int err; PCRE2_SIZE off;
    pcre2_code *code = pcre2_compile((PCRE2_SPTR)pat.c_str(), PCRE2_ZERO_TERMINATED, PCRE2_UTF, &err, &off, nullptr);
    pcre2_jit_compile(code, PCRE2_JIT_COMPLETE);
    pcre2_match_data *md = pcre2_match_data_create_from_pattern(code, nullptr);
    auto contar = [&] { size_t k = 0; PCRE2_SIZE pos = 0; while (pos <= sh.size() && pcre2_jit_match(code, (PCRE2_SPTR)sh.data(), sh.size(), pos, 0, md, nullptr) > 0) { PCRE2_SIZE *o = pcre2_get_ovector_pointer(md); k++; pos = o[1] > o[0] ? o[1] : o[1] + 1; } return k; };
    size_t c2 = contar();
    printf("pcre2_jit /%s/\t%.2f MB/s\t(%zu coincidencias)\n", pat.c_str(), mbs(sh.size(), medir([&] { sumidero = contar(); })), c2);
  }
  for (string f : {"dickens", "xml", "x-ray"}) {
    string d = leer("silesia/" + f), gz = leer(f + ".gz");
    vector<unsigned char> o(d.size() + 64);
    auto gunzip = [&] { z_stream z{}; inflateInit2(&z, 31); z.next_in = (Bytef *)gz.data(); z.avail_in = gz.size(); z.next_out = o.data(); z.avail_out = o.size(); inflate(&z, Z_FINISH); sumidero = z.total_out; inflateEnd(&z); };
    printf("zlib_gunzip_%s\t%.2f MB/s\n", f.c_str(), mbs(d.size(), medir(gunzip)));
    vector<unsigned char> c(compressBound(d.size()) + 64); size_t clen = 0;
    auto gzip = [&] { z_stream z{}; deflateInit2(&z, 6, Z_DEFLATED, 31, 8, Z_DEFAULT_STRATEGY); z.next_in = (Bytef *)d.data(); z.avail_in = d.size(); z.next_out = c.data(); z.avail_out = c.size(); deflate(&z, Z_FINISH); clen = z.total_out; deflateEnd(&z); };
    double ms = medir(gzip);
    printf("zlib_gzip_%s\t%.2f MB/s\trazón %.3f\n", f.c_str(), mbs(d.size(), ms), (double)d.size() / clen);
  }
  vector<unsigned char> m(16384, 7), dig(32), out(16384 + 16), k(32, 1), n(12, 0);
  printf("openssl_sha256_16k\t%.2f MB/s\n", mbs(16384, medir([&] { unsigned int l; EVP_Digest(m.data(), m.size(), dig.data(), &l, EVP_sha256(), nullptr); })));
  EVP_CIPHER_CTX *cx = EVP_CIPHER_CTX_new();
  printf("openssl_chacha20poly1305_16k\t%.2f MB/s\n", mbs(16384, medir([&] { int l; EVP_EncryptInit_ex(cx, EVP_chacha20_poly1305(), nullptr, k.data(), n.data()); EVP_EncryptUpdate(cx, out.data(), &l, m.data(), m.size()); EVP_EncryptFinal_ex(cx, out.data() + l, &l); })));
}
