#!/usr/bin/env bash
set -euo pipefail
# Official immutable-version archives, isolated in CI's temporary directory.
root="${RUNNER_TEMP:?}/moonframe-rc2"
mkdir -p "$root/lib"
curl --fail --location --retry 2 'https://cli.moonbitlang.com/binaries/1.0.0-rc2%2Bca74ebe6d/moonbit-linux-x86_64.tar.gz' -o "$root/toolchain.tar.gz"
curl --fail --location --retry 2 'https://cli.moonbitlang.com/cores/core-1.0.0-rc2%2Bca74ebe6d.tar.gz' -o "$root/core.tar.gz"
echo 'bfc70b6806cc3f4bee8a15ef5ead4b74f152982801168cee663de4cc77d2d4ca  '"$root/toolchain.tar.gz" | sha256sum --check
echo '34512ac4ba2847b4c372424dd068baf82a862a7c103bedac259f5b977cff8b64  '"$root/core.tar.gz" | sha256sum --check
tar -xzf "$root/toolchain.tar.gz" -C "$root"
tar -xzf "$root/core.tar.gz" -C "$root/lib"
chmod u+x "$root/bin/moon" "$root/bin/moonc" "$root/bin/moonrun" "$root/bin/moon-wasm-opt"
export MOON_HOME="$root" MOON_TOOLCHAIN_ROOT="$root"
export PATH="$root/bin:$PATH"
moon -C "$root/lib/core" bundle --all
printf 'MOON_HOME=%s\nMOON_TOOLCHAIN_ROOT=%s\n' "$root" "$root" >> "$GITHUB_ENV"
printf '%s\n' "$root/bin" >> "$GITHUB_PATH"
moon version --all
