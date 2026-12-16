#!/usr/bin/env bash
# Build the embedded package's locked dependency graph. Nothing is published.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd -P)
tool_dir=${1:-"$HOME/Documents/Github/miniextendr/rust-llm-docs"}
for file in rustdoc_megadoc.py rustdoc_impl_inventory.py; do
    [[ -f "$tool_dir/$file" ]] || { echo "Missing $tool_dir/$file" >&2; exit 1; }
done
tool_dir=$(cd "$tool_dir" && pwd -P)
out="$root/audit/rustdoc"
mkdir -p "$out/.cache"
export CARGO_TARGET_DIR="$out/.cache/target"
export RUSTDOCFLAGS="-Z unstable-options --output-format json"
export PYTHONDONTWRITEBYTECODE=1
manifest="$root/dvs-rpkg/src/rust/Cargo.toml"
doc() {
    cargo "+${RUSTDOC_TOOLCHAIN:-nightly}" doc --lib --locked --no-deps --manifest-path "$manifest" "$@"
}
render() {
    local package=$1 file="$CARGO_TARGET_DIR/doc/$2.json"
    local dir="$out/$package"
    mkdir -p "$dir"
    python3 "$tool_dir/rustdoc_megadoc.py" "$file" "$dir/DEFAULT.md"
    python3 "$tool_dir/rustdoc_impl_inventory.py" "$file" --source-label "$package" --out "$dir/IMPLS.md"
    python3 "$root/tools/rustdoc-macros.py" "$tool_dir" "$file" "$dir/MACROS.md"
}
# The core crate and the R static library are both named dvs. Keep separate
# rustdoc outputs so even a warm Cargo cache cannot swap the two inventories.
doc -p dvs -p miniextendr-api -p miniextendr-macros
render dvs dvs
render miniextendr-api miniextendr_api
render miniextendr-macros miniextendr_macros
export CARGO_TARGET_DIR="$out/.cache/bridge"
doc -p dvs-rpkg --document-private-items
render dvs-rpkg dvs
