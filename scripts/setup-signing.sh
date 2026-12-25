#!/bin/bash
set -euo pipefail
set +x
umask 077
dir="$(cd "$(dirname "$0")/.." && pwd)/signing"
service=local.korilin.Dusk.signing
login="$HOME/Library/Keychains/login.keychain-db"
mkdir -p "$dir"
if [[ -e "$dir/identity.p12" || -e "$dir/fingerprint" || -e "$dir/Dusk.cer" ]] || /usr/bin/security find-generic-password -s "$service" -a p12 "$login" >/dev/null 2>&1; then
  echo "已存在证书或密码，拒绝覆盖。" >&2
  exit 1
fi
tmp=$(mktemp -d "$dir/.setup.XXXXXXXX")
trap 'rm -f "$tmp/key.pem" "$tmp/cert.pem" "$tmp/identity.p12" "$tmp/import.p12"; rmdir "$tmp"' EXIT
export DUSK_PASSWORD=$(/usr/bin/openssl rand -hex 32)
[[ ${#DUSK_PASSWORD} == 64 ]]
name="Dusk Local Signing"
/usr/bin/openssl req -new -x509 -newkey rsa:3072 -days 3650 -sha256 -subj "/CN=$name" \
  -addext "basicConstraints=critical,CA:FALSE" -addext "keyUsage=critical,digitalSignature" \
  -addext "extendedKeyUsage=critical,codeSigning" -passout env:DUSK_PASSWORD \
  -keyout "$tmp/key.pem" -out "$tmp/cert.pem"
/usr/bin/openssl pkcs12 -export -inkey "$tmp/key.pem" -in "$tmp/cert.pem" -name "$name" \
  -certpbe PBE-SHA1-3DES -passin env:DUSK_PASSWORD -passout env:DUSK_PASSWORD -out "$tmp/identity.p12"
fingerprint=$(/usr/bin/openssl x509 -in "$tmp/cert.pem" -noout -fingerprint -sha1 | cut -d= -f2 | tr -d :)
[[ "$fingerprint" =~ ^[0-9A-F]{40}$ ]]
# Stream the random hex password to security, keeping it out of process arguments.
printf 'add-generic-password -a p12 -s %s -w %s "%s"\n' "$service" "$DUSK_PASSWORD" "$login" | /usr/bin/security -i >/dev/null 2>&1
[[ "$(/usr/bin/security find-generic-password -a p12 -s "$service" -w "$login")" == "$DUSK_PASSWORD" ]]
mv "$tmp/identity.p12" "$dir/identity.p12"
printf '%s\n' "$fingerprint" > "$dir/fingerprint"
/usr/bin/openssl x509 -in "$tmp/cert.pem" -outform DER -out "$dir/Dusk.cer"
chmod 644 "$dir/Dusk.cer" "$dir/fingerprint"
echo "签名证书指纹 $fingerprint"
