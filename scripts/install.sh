#!/bin/bash
set -e

# Installs the latest dvs release into ~/.local/bin.

repo="A2-ai/dvs2"
install_dir="$HOME/.local/bin"

case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) target="x86_64-unknown-linux-gnu" ;;
    Darwin-arm64) target="aarch64-apple-darwin" ;;
    *)
        echo "Error: there is no dvs release for $(uname -s) $(uname -m)." >&2
        echo "Build it from source instead:" >&2
        echo "  cargo install --git https://github.com/$repo --locked --force --all-features dvs-cli" >&2
        exit 1
        ;;
esac

echo "Fetching download URL for $target..."
asset_url=$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" |
    grep -o "https://github.com/$repo/releases/download/[^\"]*$target.tar.gz" || true)

if [ -z "$asset_url" ]; then
    echo "Error: could not find a release asset for $target." >&2
    echo "Check the available assets at https://github.com/$repo/releases/latest" >&2
    exit 1
fi

echo "Downloading dvs from $asset_url"
mkdir -p "$install_dir"
curl -fsSL "$asset_url" | tar -xz -C "$install_dir" dvs

# The Linux binary needs glibc 2.28 or later: make sure it runs here.
if ! "$install_dir/dvs" --version; then
    echo "Error: dvs was installed to $install_dir but does not run on this system." >&2
    exit 1
fi
echo "dvs installed successfully to $install_dir"

case ":$PATH:" in
    *":$install_dir:"*) ;;
    *) echo "$install_dir is not in your PATH. Add it to run dvs from anywhere." ;;
esac
