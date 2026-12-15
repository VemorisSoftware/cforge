# tests/limite.sh — limite SEGUNDOS COMANDO [ARGS…]
# Corre COMANDO con un tope de tiempo y, si lo pasa, lo corta y devuelve 124
# (igual que GNU timeout). Usa `timeout` o `gtimeout` si existen; si no
# (macOS sin coreutils), usa el perl del sistema con alarm. Se carga con:
#   . tests/limite.sh
limite() {
  _lim_s=$1; shift
  if command -v timeout >/dev/null 2>&1; then timeout "$_lim_s" "$@"; return; fi
  if command -v gtimeout >/dev/null 2>&1; then gtimeout "$_lim_s" "$@"; return; fi
  # El comando va en su propio grupo de procesos: al pasar el tope se corta
  # él y lo que haya lanzado (cforge compila y luego corre el programa en
  # otro proceso), y perl sigue vivo para devolver 124.
  perl -e '
    my $s = shift;
    my $pid = fork;
    die "limite: no se pudo crear el proceso: $!\n" unless defined $pid;
    if ($pid == 0) { setpgrp(0, 0); exec { $ARGV[0] } @ARGV; exit 127 }
    setpgrp($pid, $pid);
    $SIG{ALRM} = sub {
      kill "TERM", -$pid; select(undef, undef, undef, 0.5); kill "KILL", -$pid;
      waitpid $pid, 0;
      exit 124;
    };
    alarm $s;
    waitpid $pid, 0;
    exit(($? & 127) ? 128 + ($? & 127) : $? >> 8);
  ' "$_lim_s" "$@"
}
