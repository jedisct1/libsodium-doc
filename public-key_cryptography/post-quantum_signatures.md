# Post-quantum signatures

Libsodium provides two NIST-standardized post-quantum digital signature schemes:

- **ML-DSA-44** (`crypto_pqsign_mldsa44_*()`), a module-lattice-based scheme specified in [FIPS 204](https://csrc.nist.gov/pubs/fips/204/final)
- **SLH-DSA-SHA2-128s** (`crypto_pqsign_slhdsa_sha2128s_*()`), a stateless hash-based scheme specified in [FIPS 205](https://csrc.nist.gov/pubs/fips/205/final)

## Choosing an algorithm

| Algorithm | Public key | Secret key | Seed | Signature | Security basis | Availability |
| :-- | :-- | :-- | :-- | :-- | :-- | :-- |
| ML-DSA-44 | 1,312 bytes | 2,560 bytes | 32 bytes | 2,420 bytes | Module lattices ([FIPS 204](https://csrc.nist.gov/pubs/fips/204/final)) | Default builds (`!SODIUM_LIBRARY_MINIMAL`), `sumo` JS/Wasm builds |
| SLH-DSA-SHA2-128s | 32 bytes | 64 bytes | 48 bytes | 7,856 bytes | SHA-256 ([FIPS 205](https://csrc.nist.gov/pubs/fips/205/final)) | All builds |

ML-DSA-44 offers fast key generation, signing, and verification with 2,420-byte signatures, making it a good fit for general-purpose protocol authentication and frequent signing. It is excluded when libsodium is compiled with `--enable-minimal` (where `SODIUM_LIBRARY_MINIMAL` is defined), and in Emscripten builds it is included only in `sumo` packages.

SLH-DSA-SHA2-128s has two main advantages: conservative security assumptions, since its security relies solely on properties of SHA-256 rather than structured algebraic problems, and very short public keys (32 bytes, the same size as Ed25519 public keys). Secret keys are also compact at 64 bytes. The trade-off is larger signatures (7,856 bytes) and slower signing. It is available in all builds, including minimal builds, and is well suited for software distribution, firmware updates, and long-lived root keys where public keys need to stay small and easy to distribute.

## Example

``` c
#define MESSAGE ((const unsigned char *) "test")
#define MESSAGE_LEN 4

unsigned char pk[crypto_pqsign_mldsa44_PUBLICKEYBYTES];
unsigned char sk[crypto_pqsign_mldsa44_SECRETKEYBYTES];
unsigned char sig[crypto_pqsign_mldsa44_BYTES];

if (crypto_pqsign_mldsa44_keypair(pk, sk) != 0) {
    return -1;
}

if (crypto_pqsign_mldsa44_detached(sig, NULL, MESSAGE, MESSAGE_LEN, sk) != 0) {
    return -1;
}

if (crypto_pqsign_mldsa44_verify_detached(sig, MESSAGE, MESSAGE_LEN, pk) != 0) {
    /* Incorrect signature. */
}
```

Replacing `crypto_pqsign_mldsa44_` with `crypto_pqsign_slhdsa_sha2128s_` uses SLH-DSA-SHA2-128s with the same call sequence.

## Key pair generation

``` c
int crypto_pqsign_mldsa44_keypair(unsigned char *pk, unsigned char *sk);

int crypto_pqsign_slhdsa_sha2128s_keypair(unsigned char *pk,
                                          unsigned char *sk);
```

These functions generate a random key pair, storing the public key into `pk` (`*_PUBLICKEYBYTES` bytes) and the secret key into `sk` (`*_SECRETKEYBYTES` bytes).

They return `0` on success and `-1` on failure.

``` c
int crypto_pqsign_mldsa44_seed_keypair(unsigned char *pk, unsigned char *sk,
                                       const unsigned char *seed);

int crypto_pqsign_slhdsa_sha2128s_seed_keypair(unsigned char *pk,
                                               unsigned char *sk,
                                               const unsigned char *seed);
```

These functions deterministically derive a key pair from `seed` (`*_SEEDBYTES` bytes: 32 bytes for ML-DSA-44, 48 bytes for SLH-DSA-SHA2-128s).

They return `0` on success and `-1` on failure.

For ML-DSA-44, the 2,560-byte secret key is the standard FIPS 204 expanded key and does not store the original seed. For compact long-term storage, generate a 32-byte seed with `randombytes_buf()`, keep it secret, and call `crypto_pqsign_mldsa44_seed_keypair()` to regenerate the key pair when needed.

## Detached signatures

Only detached signatures are provided: the signature is stored in a separate fixed-size buffer rather than prepended to a copy of the message.

``` c
int crypto_pqsign_mldsa44_detached(unsigned char *sig,
                                   unsigned long long *siglen_p,
                                   const unsigned char *m,
                                   unsigned long long mlen,
                                   const unsigned char *sk);

int crypto_pqsign_slhdsa_sha2128s_detached(unsigned char *sig,
                                           unsigned long long *siglen_p,
                                           const unsigned char *m,
                                           unsigned long long mlen,
                                           const unsigned char *sk);
```

These functions sign a message `m` of `mlen` bytes using the secret key `sk` and write the signature (`*_BYTES` bytes) to `sig`.

Both implementations use the hedged (randomized) signing mode recommended by FIPS 204 and FIPS 205, drawing fresh randomness internally for each signature.

If `siglen_p` is not `NULL`, `*siglen_p` is set to `*_BYTES` on success and `0` on failure. Signatures always have a fixed length of `*_BYTES` bytes, so `siglen_p` can safely be `NULL`.

On failure, `sig` is zeroed and `-1` is returned. On success, `0` is returned.

``` c
int crypto_pqsign_mldsa44_verify_detached(const unsigned char *sig,
                                          const unsigned char *m,
                                          unsigned long long mlen,
                                          const unsigned char *pk);

int crypto_pqsign_slhdsa_sha2128s_verify_detached(const unsigned char *sig,
                                                  const unsigned char *m,
                                                  unsigned long long mlen,
                                                  const unsigned char *pk);
```

These functions verify that `sig` (`*_BYTES` bytes) is a valid signature for the message `m` of `mlen` bytes under the public key `pk`.

They return `0` if the signature is valid and `-1` if verification fails.

## Domain separation with context strings

FIPS 204 and FIPS 205 define an optional context string of up to 255 bytes (`*_CONTEXTBYTES_MAX`) to bind signatures to a specific protocol, role, or purpose.

``` c
int crypto_pqsign_mldsa44_detached_ctx(unsigned char *sig,
                                       unsigned long long *siglen_p,
                                       const unsigned char *m,
                                       unsigned long long mlen,
                                       const unsigned char *ctx,
                                       size_t ctxlen,
                                       const unsigned char *sk);

int crypto_pqsign_slhdsa_sha2128s_detached_ctx(unsigned char *sig,
                                               unsigned long long *siglen_p,
                                               const unsigned char *m,
                                               unsigned long long mlen,
                                               const unsigned char *ctx,
                                               size_t ctxlen,
                                               const unsigned char *sk);
```

``` c
int crypto_pqsign_mldsa44_verify_detached_ctx(const unsigned char *sig,
                                              const unsigned char *m,
                                              unsigned long long mlen,
                                              const unsigned char *ctx,
                                              size_t ctxlen,
                                              const unsigned char *pk);

int crypto_pqsign_slhdsa_sha2128s_verify_detached_ctx(
    const unsigned char *sig, const unsigned char *m,
    unsigned long long mlen, const unsigned char *ctx, size_t ctxlen,
    const unsigned char *pk);
```

Verification succeeds only when the verifier passes the exact same `ctx` bytes and `ctxlen` that were used when signing.

Contexts do not have to be secret. Calling `*_detached()` or `*_verify_detached()` is equivalent to passing an empty context (`ctx = NULL`, `ctxlen = 0`).

If `ctxlen` exceeds 255 bytes (`*_CONTEXTBYTES_MAX`), signing zeroes `sig`, sets `*siglen_p` to `0` if non-`NULL`, and returns `-1`, and verification returns `-1`.

## Constants

- `crypto_pqsign_mldsa44_BYTES`
- `crypto_pqsign_mldsa44_PUBLICKEYBYTES`
- `crypto_pqsign_mldsa44_SECRETKEYBYTES`
- `crypto_pqsign_mldsa44_SEEDBYTES`
- `crypto_pqsign_mldsa44_CONTEXTBYTES_MAX`
- `crypto_pqsign_mldsa44_MESSAGEBYTES_MAX`
- `crypto_pqsign_slhdsa_sha2128s_BYTES`
- `crypto_pqsign_slhdsa_sha2128s_PUBLICKEYBYTES`
- `crypto_pqsign_slhdsa_sha2128s_SECRETKEYBYTES`
- `crypto_pqsign_slhdsa_sha2128s_SEEDBYTES`
- `crypto_pqsign_slhdsa_sha2128s_CONTEXTBYTES_MAX`
- `crypto_pqsign_slhdsa_sha2128s_MESSAGEBYTES_MAX`

## Notes

Output buffers must not overlap each other or the input buffers (`pk` and `sk` must not overlap, and `sig` must not overlap `m`, `ctx`, or `sk`).

Only pass secret keys produced by `*_keypair()` or `*_seed_keypair()`. ML-DSA-44 signing validates secret polynomial coefficient encodings, but does not recompute the public key to check the internal consistency of an untrusted secret key.

These functions implement the pure FIPS 204 and FIPS 205 modes rather than the pre-hashed `HashML-DSA` or `HashSLH-DSA` variants. If a message is too large to fit in memory, hash it in chunks with a collision-resistant function such as [`crypto_generichash`](../hashing/generic_hashing.md), [SHA-3](../advanced/sha-3_hash_function.md), or [SHAKE256](../hashing/xof.md), and sign the digest using a distinct context string via `*_detached_ctx()`.

Unlike [`crypto_kem`](key_encapsulation.md), which combines ML-KEM768 with X25519, neither signature primitive includes an elliptic-curve component. SLH-DSA-SHA2-128s relies solely on SHA-256; protocols that want a hybrid lattice and elliptic-curve signature can pair ML-DSA-44 with [Ed25519 (`crypto_sign_detached`)](public-key_signatures.md) using independent keys and require both verifications to pass.

These functions were introduced in libsodium 1.0.23.
