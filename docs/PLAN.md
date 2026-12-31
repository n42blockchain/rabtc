# Plan

The aim is the behaviour of Bitcoin Core's node in as little Rattle as possible. Core v32.2 (commit 361336edc54e) decides every question of consensus. A stage is done when it works, is tested and is pushed.

| Stage | Crate | What | Lines, without tests | How it is shown |
|---|---|---|---|---|
| 1 | `base` | Encoding, transactions, blocks, merkle roots, ECDSA, Schnorr, Taproot tweaks, addresses, JSON | 900, done | Core's vectors for Base58, addresses and blocks, BIP 173/350, BIP 340, BIP 341, and answers of libsecp256k1 to damaged signatures |
| 2 | `script` | Interpreter with all consensus flags, the three signature hashes, checks of a lone transaction | 1,200, done | `script_tests`, `tx_valid`, `tx_invalid` and `sighash` of Core, all of each, the spending vectors of BIP 341, and 11,580 spends that Core's own test of Taproot made beside a node on regtest, of which 674 are in the repository |
| 3 | `chain` | Headers, difficulty, activation heights, limits, UTXO set with undo, reorgs, storage | 1,200, done | The 228 blocks of Core's `feature_block.py`, with the verdict and the tip of a Core node on regtest after each; 4,100 real headers each of testnet4 and signet; each limit from both sides; a crash or a power loss at every write to a simulated disk; and `kill -9` some 900 times on a real one, at random moments |
| 4 | `peer`, `node` | Handshake, headers first, blocks, inventory, limits for each peer, and a program that runs it | 1,400, done | 4,500 blocks from a Core on regtest to ours, on to another of ours, and from there to another Core, then new blocks, a reorg of 24 blocks and a `kill -9` with the same tip on all four; damaged, oversized and wrong messages; every time limit from both sides |
| 5 | `pool`, `peer` | Mempool, policy, replacement, fee estimate, block templates, and transactions from and to other nodes | 1,600, done | What Core's nodes were given and said in seven of its functional tests, with the same verdicts, pools and estimates from ours; the order of clusters against trying all; every limit from both sides; and 240 transactions, replacements, blocks and an orphan between two Cores that only our two nodes connect, with the same pools in the end |
| 6 | `node` | JSON-RPC with Core's names, fields and errors, a password, loopback only; the program itself | 900 | The same questions to Core and to ours, with the answers compared field by field |
| 7 | | Wallet, indexes, pruning, mainnet sync | | Only on the owner's word |

The numbers of lines of the other stages are guesses. Tests come to about half as much again.

## What comes from n42-ra

`build.sh` takes n42-ra's files from the folder beside this one at a fixed commit and builds them with ours. Nothing is copied into this repository, and later work there can't change a build here.

- **`prim`:** reading and writing little-endian integers.
- **`crypto`:** SHA-256, RIPEMD-160 and SHA-1; later HMAC for the password.
- **`secp`:** ECDSA, and the curve's arithmetic for Schnorr and tweaks, which it doesn't have.
- **`store`, from stage 3:** the log with snapshots. A block is one record, below its limit of 8 MiB. The UTXO set stays in memory, and a snapshot may have 1 GiB. That is enough for regtest and probably for signet, but not for mainnet, so stage 7 needs a table on the disk.
- **Its build script and the watcher** that gives way when another client measures.

Not used: its JSON, which refuses negative numbers and brings the BLS crate along, and its HTTP server, which brings the EVM along. Its libp2p streams have no use here.

## What stays open

- The build is unproved: the Rust dialect checks indices and overflow while running, and an error there ends the process. So no input from outside may reach one. Proofs come after the behaviour is right.
- Testnet4 and signet need the owner's word before the first connection, as mainnet does. Until then their rules are tested with recorded headers.
- An input whose many signatures each sign with another kind of hash makes us hash the transaction for each. Core keeps SHA-256 half done for this, which `crypto` can't copy yet. The verdict is the same, only later.
- The log keeps every block and is never cut. Opening reads what came after the last snapshot.
- What Core's node does and ours doesn't: finding peers by itself (it calls only those of `-connect`), the encrypted transport of BIP 324, compact blocks, `getblocks`, choosing whom to drop when all places for callers are taken, and remembering the addresses of peers that misbehaved. Core speaks to ours without all of these.
- What Core's pool does and ours doesn't: packages, so a parent that pays too little by itself doesn't come in with its child; keeping the pool and the past of the fees over a restart; telling again and again of a transaction of the owner until a peer asks for it; and changed priorities. Core also has one limit for news to peers that called and a higher one for the others, where ours has one for all.
