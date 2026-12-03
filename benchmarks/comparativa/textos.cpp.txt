#include <cstdio>
#include <string>
#include <vector>
int main() {
    int n = 300000; std::vector<std::string> partes; partes.reserve(16);
    for (int i = 0; i < n; i++) partes.push_back("elemento-" + std::to_string(i));
    std::string unido; for (size_t i = 0; i < partes.size(); i++) { if (i) unido += ','; unido += partes[i]; }
    std::vector<std::string> trozos; size_t p = 0; while (true) { size_t q = unido.find(',', p); if (q == std::string::npos) { trozos.push_back(unido.substr(p)); break; } trozos.push_back(unido.substr(p, q - p)); p = q + 1; }
    long total = 0; for (auto& t : trozos) total += t.size();
    std::string s; for (int i = 0; i < 200000; i++) s = s + "ab";
    printf("%ld\n", total + (long)unido.size() + (long)s.size());
}
