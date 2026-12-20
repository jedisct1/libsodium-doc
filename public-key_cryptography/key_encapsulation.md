# Key encapsulation

## Example

For new public-key encryption applications, use `crypto_kem` to establish a key and [authenticated encryption](../secret-key_cryptography/secretbox.md) to encrypt the message.

The KEM ciphertext is not the encrypted message: the recipient needs both ciphertexts and the public nonce.

``` c
const unsigned char message[] = "Message";
unsigned char pk[crypto_kem_PUBLICKEYBYTES], sk[crypto_kem_SECRETKEYBYTES];
unsigned char kem_ct[crypto_kem_CIPHERTEXTBYTES];
unsigned char sender_key[crypto_kem_SHAREDSECRETBYTES];
unsigned char recipient_key[crypto_kem_SHAREDSECRETBYTES];
unsigned char nonce[crypto_secretbox_NONCEBYTES];
unsigned char box[crypto_secretbox_MACBYTES + sizeof message - 1];
unsigned char decrypted[sizeof message - 1];
int ret;

/* Recipient generates a key pair once. Sender obtains an authentic copy of pk. */
if (crypto_kem_keypair(pk, sk) != 0) {
    return -1;
}

if (crypto_kem_enc(kem_ct, sender_key, pk) != 0) {
    return -1;
}
randombytes_buf(nonce, sizeof nonce);
ret = crypto_secretbox_easy(box, message, sizeof message - 1, nonce, sender_key);
sodium_memzero(sender_key, sizeof sender_key);
if (ret != 0) {
    return -1;
}

/* Sender transmits kem_ct || nonce || box. */
if (crypto_kem_dec(recipient_key, kem_ct, sk) != 0) {
    return -1;
}
ret = crypto_secretbox_open_easy(decrypted, box, sizeof box, nonce, recipient_key);
sodium_memzero(recipient_key, sizeof recipient_key);
if (ret != 0) {
    return -1; /* Reject the message. */
}
```

When parsing a received message, read exactly `crypto_kem_CIPHERTEXTBYTES` bytes for `kem_ct` and `crypto_secretbox_NONCEBYTES` bytes for `nonce`. The remaining bytes are `box`, including its authentication tag.

Reject truncated inputs before calling either decryption function: `box` must contain at least `crypto_secretbox_MACBYTES` bytes.

Never send the shared secret.

## Purpose

A key encapsulation mechanism creates a shared secret for a recipient using the public key of that recipient.

The sender obtains the shared secret directly during encapsulation. The recipient obtains the same shared secret by decapsulating the ciphertext with the secret key.

This is useful for bootstrapping session keys or building hybrid encryption schemes.

For most applications, the high-level `crypto_kem_*()` API should be preferred. In libsodium, it uses X-Wing, a hybrid post-quantum KEM combining ML-KEM768 and X25519.

## Usage

``` c
int crypto_kem_keypair(unsigned char *pk, unsigned char *sk);
```

The `crypto_kem_keypair()` function creates a new key pair. It puts the public key into `pk` and the secret key into `sk`.

``` c
int crypto_kem_seed_keypair(unsigned char *pk, unsigned char *sk,
                            const unsigned char *seed);
```

The `crypto_kem_seed_keypair()` function computes a deterministic key pair from `seed` (`crypto_kem_SEEDBYTES` bytes).

``` c
int crypto_kem_enc(unsigned char *ct, unsigned char *ss,
                   const unsigned char *pk);
```

The `crypto_kem_enc()` function creates a ciphertext `ct` for the recipient public key `pk` and stores the shared secret into `ss`.

It returns `0` on success and `-1` on failure.

``` c
int crypto_kem_dec(unsigned char *ss, const unsigned char *ct,
                   const unsigned char *sk);
```

The `crypto_kem_dec()` function decapsulates the ciphertext `ct` using the recipient secret key `sk`, and stores the shared secret into `ss`.

It returns `0` on success and `-1` on failure.

Successful decapsulation alone does not prove that the ciphertext is valid. Only use the plaintext after the authenticated decryption succeeds.

## Using the shared secret

The 32-byte shared secret (`crypto_kem_SHAREDSECRETBYTES`) can be used directly as a `crypto_secretbox` key. The example creates a fresh shared secret for each message.

Never reuse a nonce with the same key. The 24-byte `crypto_secretbox` nonce can safely be generated with `randombytes_buf()` for each encryption and sent in the clear.

If the message has a cleartext header that must also be authenticated, use an AEAD such as [XChaCha20-Poly1305](../secret-key_cryptography/xchacha20-poly1305_construction.md) and pass the header as additional data.

If the protocol needs multiple keys, the 32-byte KEM shared secret can serve directly as the master key for [`crypto_kdf_derive_from_key()`](../key_derivation/README.md).

Use a fixed 8-byte context for the protocol and a distinct subkey ID for each purpose.

Use [HKDF](../key_derivation/hkdf.md) instead when the protocol specifies it.

## Algorithm details

The high-level `crypto_kem_*()` API uses X-Wing and reports `"xwing"` via `crypto_kem_PRIMITIVE`.

X-Wing combines ML-KEM768 with X25519 in order to provide protection against both classical and quantum adversaries.

For libsodium applications, it should be the default choice.

## Constants

- `crypto_kem_PUBLICKEYBYTES`
- `crypto_kem_SECRETKEYBYTES`
- `crypto_kem_CIPHERTEXTBYTES`
- `crypto_kem_SHAREDSECRETBYTES`
- `crypto_kem_SEEDBYTES`
- `crypto_kem_PRIMITIVE`

## Notes

Anyone with the recipient’s public key can create a new encapsulation and a valid encrypted message. The authentication tag detects tampering, but does not identify the sender.

If the application needs sender authentication, use a protocol with [post-quantum signatures](post-quantum_signatures.md) or an authenticated key exchange.

This API was introduced in libsodium 1.0.22.

X-Wing is designed to provide post-quantum confidentiality through ML-KEM768.
