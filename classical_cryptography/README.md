# Classical cryptography

These public-key APIs use Curve25519 or Ed25519 without a post-quantum component. Use them when an existing protocol or file format requires them.

They do not protect against an attacker with a sufficiently powerful quantum computer.

For new public-key encryption, use [key encapsulation (`crypto_kem`)](../public-key_cryptography/key_encapsulation.md) to establish a shared secret, then encrypt the message with an [AEAD](../secret-key_cryptography/aead.md) or [`crypto_secretbox`](../secret-key_cryptography/secretbox.md).

Key encapsulation does not authenticate the sender or replace a digital signature. For new signature applications that require post-quantum protection, see [Post-quantum signatures](../public-key_cryptography/post-quantum_signatures.md).

## Classical public-key APIs

- [Authenticated encryption (`crypto_box`)](../public-key_cryptography/authenticated_encryption.md) encrypts messages between parties that know each other’s public keys.
- [Sealed boxes (`crypto_box_seal`)](../public-key_cryptography/sealed_boxes.md) encrypt to a recipient without identifying the sender.
- [Key exchange (`crypto_kx`)](../key_exchange/README.md) derives separate transmit and receive keys from the peers’ key pairs.
- [Signatures (`crypto_sign`)](../public-key_cryptography/public-key_signatures.md) sign messages and verify Ed25519 signatures.

## Low-level operations

The [X25519 scalar multiplication](../advanced/scalar_multiplication.md), [Ed25519 to Curve25519 key conversion](../advanced/ed25519-curve25519.md), [Edwards25519 arithmetic](../advanced/point-arithmetic.md), and [Ristretto255](../advanced/ristretto.md) pages document building blocks for protocols that specify these operations.
