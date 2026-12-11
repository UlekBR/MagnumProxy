#!/bin/bash
set -euo pipefail

if [[ $(uname -m) != x86_64 ]]; then
    printf '%s\n' 'O MagnumProxy requer Linux x86_64.' >&2
    exit 1
fi

if (( EUID != 0 )); then
    printf '%s\n' 'Execute o instalador como root.' >&2
    exit 1
fi

install_dir=/opt/magnumproxy
command_dir=/usr/local/bin
base_url=https://raw.githubusercontent.com/UlekBR/MagnumProxy/refs/heads/main
binaries=(proxy sslproxy udpgw menu)

mkdir -p "$install_dir" "$command_dir"
staging_dir=$(mktemp -d "$install_dir/.magnumproxy.XXXXXX")
trap 'rm -rf -- "$staging_dir"' EXIT

for file in "${binaries[@]}" cert.pem key.pem; do
    curl --fail --silent --show-error --location --output "$staging_dir/$file" "$base_url/$file"
done

chmod 755 "${binaries[@]/#/$staging_dir/}"
chmod 644 "$staging_dir/cert.pem"
chmod 600 "$staging_dir/key.pem"

for file in "${binaries[@]}" cert.pem key.pem; do
    mv -fT -- "$staging_dir/$file" "$install_dir/$file"
done

ln -sfnT -- "$install_dir/menu" "$command_dir/magnumproxy"
printf '%s\n' 'Para iniciar o menu, digite: magnumproxy'
