# Secret-key cryptography

## Notes

Known quantum attacks offer no practical advantage against the symmetric constructions documented here when used as recommended.

Use keys with sufficient entropy, keep them secret, and establish them securely against quantum adversaries.

[Grover’s algorithm does not make exhaustive search of 128-bit symmetric keys practical](https://words.filippo.io/128-bits/). Its full speedup requires a long sequence of quantum operations, and parallelizing the search reduces that speedup.
