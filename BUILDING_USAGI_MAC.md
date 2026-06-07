# TETI macOS Usagi source workflow

This repository is set up so TETI can build, run, and package from the TETI
directory while using the local Usagi engine source at:

```text
/Users/user/CodeX/usagi
```

Build products stay under:

```text
/Users/user/CodeX/TETI/.build/usagi-target
```

That keeps the Usagi source checkout clean.

## One-time machine setup

The macOS Command Line Tools must be installed. This machine already has:

```sh
xcode-select -p
```

Rust and Just are installed with Homebrew:

```sh
env HOMEBREW_NO_AUTO_UPDATE=1 /opt/homebrew/bin/brew install rust just
```

## Commands from TETI root

Check the environment:

```sh
make env
```

Build Usagi from local source:

```sh
make usagi
```

Run Teti in Usagi dev mode:

```sh
make run
```

Run without live reload:

```sh
make run-built
```

Package a macOS zip:

```sh
make package-mac
```

Package a portable `.usagi` bundle:

```sh
make package-bundle
```

## Overrides

Use a different Usagi source checkout:

```sh
USAGI_SRC=/path/to/usagi make run
```

Use a different game directory:

```sh
TETI_GAME=/path/to/game make package-mac
```

Build debug instead of release:

```sh
TETI_BUILD_PROFILE=debug make run
```

Release packaging always uses the release profile.
