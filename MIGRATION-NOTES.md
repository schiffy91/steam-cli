# Migrate to btrc's restructured standard library (Wave 10)

## What changed

- `src/SteamShortcuts.btrc` and `tests/SteamShortcuts.btrc` went through btrc's migration codemod (`python3 -m src.devex.migrate`).
  - `import Library.FileSystem;` is now `import Library.System.FileSystem;`.
  - The imports of `Library.Bytes`, `Library.Strings` and `Library.Vector` are gone, because the Core prelude brings those modules into every program.
  - `.length()` is now the `.length` property.
  - `Bytes.equals(other)` is now `==`.
- `btrc.toml`, `tests/btrc.toml`, `tests/btrc.lock`, `src/Steam.btrc` and `tests/SteamFacade.btrc` are unchanged. The codemod of btrc `a299d644c` removed the `Steam` export and the tests' `Steam = { path = ".." }` dependency, because it treated every `Steam` as the retired stdlib module. Both are restored here: this repository is where that package now lives. The improved codemod of btrc `8525f5920` keeps a package's own exports and its path dependencies, and changes nothing on this branch.

## What was checked

Both test programs transpile with no diagnostics through the Python reference compiler of the new btrc tree (btrc `a299d644c` for the first pass, rechecked with `8525f5920`, which adds the stdlib and codemod fix pass, on macOS aarch64):

```sh
python3 -m src.compiler.python.main tests/SteamShortcuts.btrc -o out.c
python3 -m src.compiler.python.main tests/SteamFacade.btrc -o out.c
```

The run resolves `import Steam;` and `import Steam.SteamShortcuts;` through `tests/btrc.toml` and the existing `tests/btrc.lock`, so the lock still matches both manifests.

The emitted C was then compiled with `cc -std=c11` and run on macOS:

- `SteamShortcuts` prints exactly `tests/expected/SteamShortcuts.stdout`.
- `SteamFacade` prints `PASS: steam_facade (1 cases)`.

Both results are the same with `8525f5920`.

## What was not checked

- `nix flake check` was not run. It builds against the btrc flake input, which still points at the old stdlib.
- The Linux builds were not made. Nothing here is specific to an operating system, so this is the same code the macOS run exercised.

## Remaining steps

1. Bump the `btrc` flake input to the revision that lands the restructured stdlib (`nix flake update btrc`) and commit `flake.lock`.
2. Run `nix flake check --print-build-logs` and `./ci/checks.sh`. `unit-steam-shortcuts` must print `tests/expected/SteamShortcuts.stdout` and `PASS: steam_facade (1 cases)`.

## Merge order

This one merges first. btrc removed `Library.Steam` from its stdlib, and semu and nixos take this repository as a flake input for it, so their migrations depend on this branch being on `main`.
