# `cforge` commands to maintain it and review projects

Every command has a Spanish name and an English name that do the same; the
messages come out in the language of the name you use. Español:
[`ordenes.md`](ordenes.md).

## `cforge update` (`actualizar`)

Downloads and installs the latest C-Forge, or the version you ask for:

```sh
cforge update                    # the latest
cforge update --version 6.25.0   # a specific version (6.25.0 or later)
cforge update --force            # reinstall the same version
```

Before touching anything it checks the signature of `SHA256SUMS` with the
C-Forge public key built into `cforge` (the same one `install.sh` and
`install.ps1` use, RSA-4096 with SHA-256) and the SHA-256 of the package.
Then it tests the new binary, and only then replaces the binary and the
standard library, with the same steps as the installer. If anything fails,
nothing changes and no temporary files are left behind.

- It downloads with `curl` (it ships with macOS and Windows 10 or later).
- It only updates a `cforge` installed with `install.sh` or `install.ps1`.
  If it came from the `.deb` package, use `apt`; if you built it, use `git`.
- If it was installed in `/usr/local` with `sudo`: `sudo cforge update`.
- Versions before 6.25.0 are not signed and are not installed this way; use
  the installer with `CFORGE_VERSION` for those.

## `cforge uninstall` (`desinstalar`)

```sh
cforge uninstall               # shows what it would delete; deletes nothing
cforge uninstall --yes         # deletes cforge, c-forge, the library and the .cfv file types
cforge uninstall --yes --all   # also the package cache (~/.cforge)
```

In Spanish: `cforge desinstalar --si --todo`. On Windows it also removes the
folder from the user PATH and the `.cfv` file association.
