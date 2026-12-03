#include <cstdio>
#include <string>
#include <unordered_map>
int main() {
    int n = 400000; std::unordered_map<std::string, long> m;
    for (int i = 0; i < n; i++) m["k" + std::to_string(i)] = i;
    long suma = 0; for (int i = 0; i < n; i++) suma += m["k" + std::to_string(i)];
    for (int i = 0; i < n; i += 2) m["k" + std::to_string(i)] += 1;
    printf("%ld\n", suma + (long)m.size() + m["k0"]);
}
