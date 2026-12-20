# Public-key cryptography

Public-key cryptography uses a key pair: the public key can be shared, but the secret key must remain private.

To encrypt for a recipient, use [key encapsulation (`crypto_kem`)](key_encapsulation.md) with the recipient’s authenticated public key to establish a shared secret.

Use that secret as the key for an [AEAD](../secret-key_cryptography/aead.md) such as XChaCha20-Poly1305, or for [`crypto_secretbox`](../secret-key_cryptography/secretbox.md).

The KEM uses X-Wing, which combines ML-KEM768 with X25519 for post-quantum protection.

Anyone with the recipient’s public key can encapsulate a secret. To sign messages or authenticate a sender, use [post-quantum signatures (`crypto_pqsign_*`)](post-quantum_signatures.md).

For protocols that require X25519 key exchange, boxes, or Ed25519 signatures, see [Classical cryptography](../classical_cryptography/README.md).

## Notes

X-Wing provides post-quantum key encapsulation through ML-KEM768, and `crypto_pqsign_*` provides post-quantum signatures using ML-DSA-44 or SLH-DSA-SHA2-128s.
