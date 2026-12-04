# Public-key cryptography

Public-key cryptography uses a key pair: the public key can be shared, but the secret key must remain private.

To encrypt for a recipient, use [key encapsulation (`crypto_kem`)](key_encapsulation.md) with the recipient’s authenticated public key to establish a shared secret.

Use that secret as the key for an [AEAD](../secret-key_cryptography/aead.md) such as XChaCha20-Poly1305, or for [`crypto_secretbox`](../secret-key_cryptography/secretbox.md).

The KEM uses X-Wing, which combines ML-KEM768 with X25519 for post-quantum protection.

Anyone with the recipient’s public key can encapsulate a secret. If the recipient must verify who sent the message, use a protocol that also authenticates the sender.

For protocols that require X25519 key exchange, boxes, or Ed25519 signatures, see [Classical cryptography](../classical_cryptography/README.md).

## Notes

X-Wing provides post-quantum key encapsulation through ML-KEM768. If the protocol needs post-quantum authentication, that must be provided separately.
