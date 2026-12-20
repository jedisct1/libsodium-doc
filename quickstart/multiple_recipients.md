# Multiple recipients

To send a message to several recipients, the simplest approach is to [encrypt a separate copy for each recipient](README.md#how-can-a-and-b-securely-communicate-without-a-pre-shared-secret-key).

Call `crypto_kem_enc()` with each recipient’s authenticated public key.

Use the resulting shared secret with an AEAD or `crypto_secretbox`, and send that recipient the KEM ciphertext, the nonce, and the authenticated message ciphertext.

For a large payload, you can avoid encrypting the entire message repeatedly.

Generate a fresh random content key and encrypt the payload once.

For each recipient, encapsulate a separate shared secret and use it to encrypt the content key instead of the payload.

Each recipient needs their own KEM ciphertext and encrypted content key, plus the common encrypted payload.

Include the nonce and authentication tag for each encryption.

## How does a recipient know who sent the message?

An encryption tag detects tampering, but it does not establish the sender’s identity.

Anyone with a recipient’s public key can create a new encapsulation.

When the payload uses a common content key, any recipient who recovers that key can also create a different payload with a valid tag.

If recipients need to verify authorship, sign the message and its context, including the intended recipient or group and a message identifier.

Encode these fields unambiguously.

Encrypt the signed message, then have each recipient verify the signature with the sender’s trusted signing public key and check the context before accepting the message.

Keep signing keys separate from KEM keys.

Libsodium’s [Ed25519 signatures](../public-key_cryptography/public-key_signatures.md) are classical, even when the encryption uses a hybrid KEM.

For post-quantum signatures, see [Post-quantum signatures](../public-key_cryptography/post-quantum_signatures.md).

Sending one message to several recipients is not a group messaging protocol.

For an ongoing conversation where members can join or leave, use a protocol designed to manage group membership and keys, such as [Messaging Layer Security (RFC 9420)](https://datatracker.ietf.org/doc/rfc9420/).

## Notes

X-Wing provides post-quantum key encapsulation for each recipient. The confidentiality of the payload also depends on the symmetric encryption and on keeping the content key secret.
