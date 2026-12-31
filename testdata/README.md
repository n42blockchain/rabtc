# Test vectors

Unless it says otherwise, a file is from Bitcoin Core v32.2, commit 361336edc54e2215eb48f2f0bbd8974327817145, under the MIT license in `LICENSE-BITCOIN-CORE`.

| File | From | What it is |
|---|---|---|
| `base58_encode_decode.json` | `src/test/data` | As they are |
| `key_io_valid.json`, `key_io_invalid.json` | `src/test/data` | As they are |
| `script_tests.json`, `tx_valid.json`, `tx_invalid.json`, `sighash.json` | `src/test/data` | As they are |
| `bech32.txt` | The arrays of `src/test/bech32_tests.cpp` | The kind, the verdict, and the string in UTF-8 as hex, where a byte from 0x80 on became the character with that number |
| `bip341_wallet_vectors.json` | `src/test/data`, which has them from BIP 341 | As they are |
| `blockfilters.json` | `src/test/data` | As they are. Blocks of testnet with their hashes |
| `rpc_getblockstats.json` | `test/functional/data` | As they are. Blocks of a regtest chain with witnesses |
| `bip340_test_vectors.csv` | `test/functional/test_framework`, which has them from BIP 340 | As they are |
| `signatures.txt` | Our own, with the answers of libsecp256k1 in `src/secp256k1` and of its `contrib/lax_der_parsing.c` | Random, damaged and extreme signatures: `ecdsa KEY HASH SIGNATURE VERDICT`, where every sixth has an r that is x less the order, `schnorr KEY HASH SIGNATURE VERDICT`, and `tweak KEY ROOT OUTPUT IS_ODD`. All keys are throwaway ones. The C program that made it isn't here |
| `taproot.json` | `test/functional/feature_taproot.py --dumptests` with the seeds 1 to 4, against the released `bitcoind` on regtest | Spends of all witness versions: the shortest one for each comment, set of flags and verdicts. Keys are throwaway ones |
