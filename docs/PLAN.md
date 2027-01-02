# Plan

The aim is the behaviour of Bitcoin Core's node in as little Rattle as possible. Core v32.2 (commit 361336edc54e) decides every question of consensus. A stage is done when it works, is tested and is pushed.

| Stage | Crate | What | Lines, without tests | How it is shown |
|---|---|---|---|---|
| 1 | `base` | Encoding, transactions, blocks, merkle roots, ECDSA, Schnorr, Taproot tweaks, addresses, JSON | 900, done | Core's vectors for Base58, addresses and blocks, BIP 173/350, BIP 340, BIP 341, and answers of libsecp256k1 to damaged signatures |
| 2 | `script` | Interpreter with all consensus flags, the three signature hashes, checks of a lone transaction | 1,200, done | `script_tests`, `tx_valid`, `tx_invalid` and `sighash` of Core, all of each, the spending vectors of BIP 341, and 11,580 spends that Core's own test of Taproot made beside a node on regtest, of which 674 are in the repository |
| 3 | `chain` | Headers, difficulty, activation heights, limits, UTXO set with undo, reorgs, storage | 1,200, done | The 228 blocks of Core's `feature_block.py`, with the verdict and the tip of a Core node on regtest after each; 4,100 real headers each of testnet4 and signet; each limit from both sides; a crash or a power loss at every write to a simulated disk; and `kill -9` some 900 times on a real one, at random moments |
| 4 | `peer`, `node` | Handshake, headers first, blocks, inventory, limits for each peer, and a program that runs it | 1,400, done | 4,500 blocks from a Core on regtest to ours, on to another of ours, and from there to another Core, then new blocks, a reorg of 24 blocks and a `kill -9` with the same tip on all four; damaged, oversized and wrong messages; every time limit from both sides |
| 5 | `pool`, `peer` | Mempool, policy, replacement, fee estimate, block templates, and transactions from and to other nodes | 1,600, done | What Core's nodes were given and said in seven of its functional tests, with the same verdicts, pools and estimates from ours; the order of clusters against trying all; every limit from both sides; and 240 transactions, replacements, blocks and an orphan between two Cores that only our two nodes connect, with the same pools in the end |
| 6 | `rpc`, `node` | JSON-RPC with Core's names, fields and errors, a password, loopback only; the program itself | 1,500, done | 430 questions to a Core and to ours on the same regtest chain, right, wrong and damaged ones, with status and answer compared field by field, of which nearly all are recorded in the repository; a block from our template that both take; every limit of the server from both sides |
| 7a | `chain` | The coins in a table on the disk, with only the latest changes in memory | 350, done | The table against a map, with random changes, restarts and steps back; the crashes of stage 3; and `kill -9` some 900 times |
| 7b | `chain`, `peer`, `rpc` | Pruning: `-prune` with a size, as in Core, and never the last 288 blocks | 100, done | Which blocks are left after each block, to the block; the size of the log; a reorg of 288 blocks; restarts |
| 7c | `chain`, `rpc` | The index of transactions, `-txindex`, with `getindexinfo` | 110, done | Every transaction of a chain with a reorg, asked of Core and of ours; restarts, with and without the index |
| 7f | `chain`, `peer`, `rpc`, `node` | `loadtxoutset`: a chain that begins with the coins of Core's file, and the check of all blocks behind it | 300, done | Core's three files for regtest, each through the whole way with Core's coins in the end; the file cut short or changed in some 300 places; a `kill -9` at 53 steps from the load to the stop after the change-over; wrong coins that the check behind has to find; the file of mainnet at 935,000, without a connection |
| 7d | `wallet`, `rpc` | Wallet | open | Beside Core's wallet on regtest |
| 7e | | Mainnet sync, pruned, as the disk here has no room for the whole chain | | The coins' hash at a height beside Core's own; the owner's word comes before the first connection |

Tests come to about half as much again.

## What comes from n42-ra

`build.sh` takes n42-ra's files from the folder beside this one at a fixed commit and builds them with ours. Nothing is copied into this repository, and later work there can't change a build here.

- **`prim`:** reading and writing little-endian integers.
- **`crypto`:** SHA-256, RIPEMD-160 and SHA-1.
- **`secp`:** ECDSA, and the curve's arithmetic for Schnorr and tweaks, which it doesn't have.
- **`store`, from stage 3:** the log with snapshots. `store-by-heads.patch` adds a second way to open it, which `build.sh` puts in and which changes nothing that is there: of closed segments it reads only the heads of the records. A block is one record, below its limit of 8 MiB. A snapshot may have 1 GiB, which the headers of mainnet don't come near. The coins would, so they are in a table of our own.
- **Its build script and the watcher** that gives way when another client measures.

Not used: its JSON, which refuses negative numbers and brings the BLS crate along, and its HTTP server, which brings the EVM along. Its libp2p streams have no use here.

## The coins on the disk

- **Format:** files that never change after they are written, in a folder of their own. A file has the coins in the order of their ids, in pages of some 4 KiB with a checksum, then the first id of each page and a filter of 10 bits for each coin. An entry is a coin in the form of Core's database, or says that one is gone. Of its key it has only what differs from the one before in the page. A later file counts before an earlier one.
- **Memory:** the changes since the last snapshot, and of each file the first ids and the filter. A snapshot comes after 256 MiB of the log or 3.4 million changes, whichever is first, also while many blocks join or leave at once. So the changes in memory are bounded: reckoned, some 0.9 GB with the copy that is sorted to save them, and as much again for the index with `-txindex`. Measured: when 1,024 usual blocks, of 7,000 coins spent and 8,000 made, join at once, the process takes 0.93 GB at the most, blocks and filters included, and 0.16 s for each. With `-txindex` and 3,500 transactions in each it is 1.26 GB. There is no cache of our own for reading, as the kernel has one.
- **Snapshot:** the changes go to a new file. Then the log's snapshot names the files, and those go that neither it nor the one before needs. It replaces the one with all coins in it.
- **Joining:** the latest files are joined to one as long as each has less than twice what those after it have. So there are few files, and an entry is written again only a few times. This goes on beside the work, some entries after each block, at least 8 for each change and more if files would pile up. The old files don't change meanwhile, and no snapshot names the new one before it is whole. With 24 files all else would wait, which only happens if the node is started anew again and again before a join is done.
- **Reorg:** the block and the coins that it spent are in the log, both compressed with Snappy. Undoing it changes the memory only.
- **Restart, also after a crash:** the files of the last snapshot, and the log's records after it once more. A file that no snapshot names is removed. In the long sync below, up to some 240 full blocks come between two snapshots, against 170 before the log was compressed, and so many may have to be gone through again. Of what is older, a start checks that all records are there, but not what is in them: each is checked when it is read. So a block that the disk has damaged no longer stops the start, but ends the node once somebody asks for it, with the number of the record. With the 1,702 blocks below, 1.8 GB of log and nothing of it in the kernel's memory, a start takes 2.8 s, and took 7.0 s when all was read.
- **Cost, measured with 20 million coins on this computer, all in the kernel's memory:** 0.25 s for a block that spends 7,000 coins of the files and makes 8,000, one after the other, with its part of the joining. 3 s for a snapshot of 3.4 million changes, which is the longest that all else waits. No part of the joining took more than 0.24 s. 0.95 GB of memory at the most.
- **Mainnet, measured with Core's file of height 935,000:** its 164,241,311 coins take 9.59 GB, which is 58.4 bytes a coin. It took 252 s to read the file and write them, with 0.8 GB of memory, and 146 s to read them back. Both times they had the hash that Core names. Files of the snapshot before and a join under way come on top: by a model of the rule for joining, 1.4 times that in the middle and 2.7 times at the most.

## Beginning with known coins

- **Two chains:** the one in use is in the folder `quick` and begins with the coins of the file. The full one stays where it was and goes on from there, with its own connections and its own thread. Every 10 s they are compared.
- **The end:** once both have the same tip and the same coins, the full one takes over and `quick` goes. If the coins differ, or one chain has a block that the other refused, the node ends, and `quick` stays until somebody removes it.
- **The folders:** a file is read into `quick.new`, which gets the name `quick` once it is whole and durable. At the change-over `quick` becomes `quick.old` and is then removed. So each of the two is one step, and a start removes `quick.new` and `quick.old`.
- **What it takes:** each chain may have the whole size of `-prune`, and there is no index of transactions before the change-over. While the file is read and while the coins are compared, the node answers nobody.

## A long sync beside Core

1,700 blocks on regtest, nearly all of the full weight: 2.1 GiB, 5 million transactions and 8.9 million inputs of six kinds, each with real signatures, which leave 2.9 million coins. Both load from the same Core on the same computer and check all signatures with 8 threads. `release` build.

| | Ours | Core 32.2 |
|---|---|---|
| Time | 150 s | 93 s |
| Processor | 808 s | 526 s |
| Memory at the most | 780 MiB | 442 MiB |
| Disk after the stop | 2,256 MiB | 2,618 MiB |
| Open files at the most | 16 | 19 |

- Time and processor are from before the log was compressed. Since then, six runs each of the build before and the one after, by turns on 16 CPUs of their own, took 136 s both, and 764 s and 762 s of processor. The log went from 2,526 MB to 1,796 MB. A snapshot comes after as many bytes of it as before, so after more blocks, and up to 200 MiB more of changed coins wait in memory.
- The coins have Core's hash at the heights 110, 600, 1200 and 1700, also with `-prune=550` and `-txindex=1`, after 20 kills with `kill -9` on the way, and after a change to another branch, 300 blocks off and 302 on. All 2.7 million coins of a snapshot are byte for byte those of Core's `dumptxoutset`. 3,000 random transactions are the same from both.
- The longest wait for an answer was 1 s, at a snapshot. It grows with the coins changed since the last one, not with all.
- With three peers, one slow, one that stops and one with a bad block, the chain comes from the others, and the last two are dropped.
- With these three, ours took up to 768 MiB, against 561 with one, both before the log was compressed. Blocks that come before their turn wait in the log: with 1.3 GiB of them there, the process took 69 MiB. But once the slow peer fills a gap, some 900 blocks join at once. They are in the log already, so the next snapshot comes only after 3.4 million changed coins and not after 256 MiB of blocks, and until then those coins are in memory. The bound is the one named above, some 0.9 GB.

## Signet beside Core

Ours was connected only to a Core 32.2 on the same computer, which had signet from the public network. `release` build of 96306c3, so before the log is opened by the heads of its records.

- From nothing, ours had all 337,660 blocks after 1,664 s, with at most 1.5 GiB of memory. Core's 1,558 s don't compare, as its blocks came from elsewhere.
- Then it followed 135 tips in 20.6 hours, up to height 337,819. No block was judged differently. The coins have Core's hash at both ends of that time, 82,125,690 of them at the last. Ours had 416 MiB of memory and 31.1 GB on disk, nearly all of it the log.
- After a `kill -9` on the way it was at Core's tip again after 89 s, most of it for reading the log as a whole. The start by heads isn't timed on signet yet.

## What stays open

- Only a part is proved, which [PROOFS.md](PROOFS.md) names. In all else, an index or an overflow is checked while running, and an error there ends the process. So no input from outside may reach one.
- Testnet4 and mainnet need the owner's word before the first connection, which signet has. Until then their rules are tested with recorded headers.
- Without `-prune` the log keeps every block. With it, blocks go by themselves; Core can also be told when, with `pruneblockchain`. The size counts blocks and spent coins, and up to 5% more is taken by what frames them.
- While a snapshot is written, the node does nothing else, for some 3 s at the most. That comes after each 256 MiB of the log. Nor does it answer while a reorg goes on: 36 s for the 300 blocks above.
- What Core's node does and ours doesn't: two more connections for blocks only and the file `anchors` for them, short calls that only test an address, a list of fixed addresses if no name answers, giving addresses to who asks, `addrv2`, the encrypted transport of BIP 324, asking peers to send new blocks with short ids unasked (BIP 152; it takes, gives and sends such blocks, but asks for each), `getblocks`, choosing whom to drop when all places for callers are taken, and remembering the addresses of peers that misbehaved. Core speaks to ours without all of these.
- Of an address that it hears of, Core may keep up to eight entries, and ours has one. If two nodes that it was connected to fall on one place, Core calls the old one once more and drops it if there is no answer. Ours keeps the old one until it is hopeless by Core's rule.
- Without `-connect`, the node finds eight others of different networks by itself, but on signet and regtest only. On testnet4 and the main network it then calls nobody, also if the file `peers` has addresses, until the owner's word lets it call strangers there. On signet, the first addresses come from the two names that Core 32.2 has for it. Tried on regtest beside nine Cores, and not yet on signet.
- What Core's pool does and ours doesn't: changed priorities. Core also has one limit for news to peers that called and a higher one for the others, where ours has one for all.
- After a kill, the index of transactions may have lost what is only in blocks that left the best chain since the last snapshot: such a transaction isn't found, or an earlier of its blocks is named, where Core names the last one. What is in the best chain is always found.
- The signatures of a block are checked by up to 8 threads. Measured on this computer with 7,000 signatures in 3,500 transactions: 0.66 s with one, 0.36 s with 2, 0.21 s with 4 and 0.14 s with 8. Good signatures are remembered, half a million of them in 16 MiB beside the pool's memory, as in Core. A block of that size whose transactions were all in the pool takes 0.05 s instead of 0.13 s.
- Of a reorg that takes back more than 20 million of weight, only the first blocks up to there come back to the pool. Core counts 20 million bytes of its memory instead, so more come back there: 8,444 transactions against 7,516 in the reorg above. What spends from the others goes too, but counts before in the clusters, so a few more may go than have to.
- A transaction may have to wait 0 seconds after a parent in the pool (BIP 68). Core keeps the median time from when it came, so when a reorg lets that time fall, it drops the transaction, though it would take it again at once. Ours reckons anew and keeps it. Shown on regtest beside Core 32.2.
- The pool and the past of the fees are written to the file `pool` when the node is stopped by `stop`, in our own form. After a kill, the file of the last stop is read. Core also writes the fees each hour. As in Core, each transaction comes back alone, so a parent that pays too little by itself is lost with its child. With a full pool of 205,000 small transactions without signatures, a start stands still for 0.15 s on this computer, and all are back after 2 s, during which others are served. The file (31 MB) is read whole and its transactions are held beside the pool while it fills: 402 MB at the most for that pool, which counts as 299 MB.
- Far below the best header, blocks aren't read for an empty pool, and count with a weight of 0 for the fees. If something comes into the pool while the node is still more than 6 blocks behind, `estimatesmartfee` may give a guess from the pool where Core has none, until 6 more blocks were read.
- Of chunks that pay the same rate, Core puts the one first that has less of that rate before it in its cluster, then goes by the ids. Ours goes by the age of the cluster. So `getrawmempool` may name such transactions in another order, and a template may choose others among them.
- What Core's RPC does and ours doesn't:
  - **Methods:** ours has 32, those that a miner, a wallet or a watcher of the chain needs most. The list is at the top of `crates/rpc/src/methods.rt`.
  - **Arguments:** `getblocktemplate` neither waits (`longpollid`) nor checks proposals, `getrawmempool` has no sequence, `gettxspendingprevout` only knows the pool, and `estimatesmartfee` has no options.
  - **All coins:** `gettxoutsetinfo` only knows `hash_serialized_3`, for the tip. The node does nothing else meanwhile: 16 s for 20 million coins on this computer, so minutes on the main network.
  - **Fields:** `size_on_disk`, `disk_size`, `optimal`, `reject-details`, the numbers of the last template in `getmininginfo`, the state of the news in `getnetworkinfo`, and in `getpeerinfo` all that counts bytes, messages and times. `verificationprogress` is reckoned from blocks and not from transactions, and `usage` is our own memory.
  - **`submitblock`:** for a block on top of one that turns out to be bad only now, ours gives the bad one's reason, and Core `inconclusive`.
  - **Texts:** a refusal has Core's reason without the numbers behind it, a wrong number of arguments gives one line and not the whole help, and a wrong address isn't explained.
  - **HTTP:** a body has to come with its length, not in chunks, and JSON may be nested 64 deep, where Core allows 512. In a list of questions, something that is no question gets the id null, where Core repeats the id before it.
