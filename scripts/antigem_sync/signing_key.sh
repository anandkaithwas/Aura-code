#!/usr/bin/env bash
# Aura-Code's signing key. Android installs an update only when it is signed with the same key, so the key must never
# get lost. It is kept in the repository, encrypted with a passphrase only the owner knows (the repository secret
# SIGNING_PASSPHRASE): without the passphrase the file is useless, and without the file the passphrase is.
#
# Usage: signing_key.sh encrypt <keystore>    writes the encrypted file
#        signing_key.sh decrypt <keystore>    writes the keystore
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
FILE=.github/signing/aura-code-key.enc
CIPHER=(-aes-256-cbc -pbkdf2 -iter 1000000 -md sha512 -pass env:SIGNING_PASSPHRASE)
[ "${#SIGNING_PASSPHRASE}" -ge 20 ] || { echo "::error::SIGNING_PASSPHRASE must have at least 20 characters"; exit 1; }
export SIGNING_PASSPHRASE
umask 077
readable() { keytool -list -keystore "$1" -storepass android -alias androiddebugkey > /dev/null 2>&1; }
case "$1" in
    encrypt)
        [ ! -e "$FILE" ] || { echo "$FILE exists: a new key would break every installed Aura-Code"; exit 1; }
        readable "$2" || { echo "$2 is not a usable keystore"; exit 1; }
        mkdir -p "$(dirname "$FILE")"
        openssl enc "${CIPHER[@]}" -salt -base64 -in "$2" -out "$FILE"
        chmod 644 "$FILE"
        ;;
    decrypt)
        mkdir -p "$(dirname "$2")"
        if ! openssl enc -d "${CIPHER[@]}" -base64 -in "$FILE" -out "$2" 2> /dev/null || ! readable "$2"; then
            rm -f "$2"
            echo "::error::SIGNING_PASSPHRASE does not open $FILE. Was the secret changed?"
            exit 1
        fi
        ;;
    *) exit 2 ;;
esac
