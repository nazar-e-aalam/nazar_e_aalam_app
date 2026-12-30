#!/usr/bin/env python3
"""Encrypt and sign a Lottie file for the app.  pip install cryptography

1. Once:      python3 encrypt_animation.py keys
   Put AES and PUBLIC into lib/data/remote_fx/remote_fx_config.dart.
   Keep AES and PRIVATE secret on your server.
2. Each time: AES_KEY=... PRIVATE_KEY=... python3 encrypt_animation.py make \
       eid.json eid2027 home,splash 2027-03-10T00:00:00Z 2027-03-13T00:00:00Z \
       https://your.server/fx/eid2027.bin
   Upload the .bin and add the printed item to your manifest:
   {"items": [ ... ]}
"""
import base64
import json
import os
import sys

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from cryptography.hazmat.primitives.ciphers.aead import AESGCM

RAW = serialization.Encoding.Raw
b64 = lambda data: base64.b64encode(data).decode()


def keys():
    private = Ed25519PrivateKey.generate()
    print("AES    ", b64(os.urandom(32)))
    print("PUBLIC ", b64(private.public_key().public_bytes(
        RAW, serialization.PublicFormat.Raw)))
    print("PRIVATE", b64(private.private_bytes(
        RAW, serialization.PrivateFormat.Raw, serialization.NoEncryption())))


def make(source, item_id, placements, start, end, url):
    aes = base64.b64decode(os.environ["AES_KEY"])
    private = Ed25519PrivateKey.from_private_bytes(
        base64.b64decode(os.environ["PRIVATE_KEY"]))
    with open(source, "rb") as f:
        clear = f.read()
    nonce = os.urandom(12)
    blob = nonce + AESGCM(aes).encrypt(nonce, clear, None)
    header = f"{item_id}|{placements}|{start}|{end}|".encode()
    with open(f"{item_id}.bin", "wb") as f:
        f.write(blob)
    print(json.dumps({
        "id": item_id, "placements": placements.split(","),
        "start": start, "end": end, "url": url,
        "sig": b64(private.sign(header + blob)),
        "mode": "overlay", "loop": False,
    }, indent=2))


if __name__ == "__main__":
    if sys.argv[1:] == ["keys"]:
        keys()
    elif len(sys.argv) == 8 and sys.argv[1] == "make":
        make(*sys.argv[2:])
    else:
        print(__doc__)
