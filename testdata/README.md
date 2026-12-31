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
| `feature_block.txt`, `feature_block.bin` | `test/functional/feature_block.py --skipreorg`, against the released `bitcoind` on regtest | The 228 blocks that it sends. The text has for each its length, the tip after it, and Core's reason, where `-` is not known and `other` is a refusal without one. The other file has the blocks one after the other, packed: a length and a distance of four bytes each, then so many bytes, or for a distance other than 0 none, since they repeat those that far back |
| `testnet4.headers`, `signet.headers`, `signet-*.block` | The public networks, over the HTTP interface of mempool.space | The headers from the first block on, 80 bytes each, and two blocks with their heights |
| `pool-*.txt` | `test/functional/NAME.py`, and for `fee_small` and `reorg_cut` runs of our own, against the released `bitcoind` on regtest | What its first node was given and said, up to where a test changes a priority: `T TIME`, `B BLOCK`, `H TIP`, `C TX VERDICT` of `testmempoolaccept`, `X TX VERDICT` of `sendrawtransaction`, `I TX` for one that came another way, `P COUNT IDS` for the pool with all ids joined by XOR, `E TARGET MODE RATE BLOCKS ESTIMATOR`, and `N` after a new start. Left out are a transaction of 3 MB, one refused for a setting that isn't the default, and one refused by the RPC itself |
| `rpc.txt` | A run of our own against the released `bitcoind` on regtest, with the clock at 1800000000 | What a node was asked and said: `B BLOCK` for a block that came in between, `Q REQUEST`, and `A STATUS REPLY`. Fields that raBTC doesn't have were taken out, and where Core gives its help for a wrong number of arguments only the error's number is here. Keys are throwaway ones |
| `rpc-package.txt` | The same | Questions about packages, and at the end about all coins, in the form of `rpc.txt`. What Core puts after a comma behind the reasons for a package and its transactions was cut off |
