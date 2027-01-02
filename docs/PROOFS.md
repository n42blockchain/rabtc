# What is proved

`./build.sh prove` checks the proofs of our crates and of those that we take from n42-ra, by n42-ra's rules for Bazel. It needs
Bazel 9.4.0. `BAZEL_OUT` names its output folder, which takes 11 GB. The first run took 4 minutes with 40 jobs, and 15 GB of
memory were enough. `./build.sh build` and `test` check no proof, so nothing here speaks for what they build.

**Proved**, tests included: no undefined behaviour. Whatever bytes come in, the code reads and writes only its own memory, with
no use after free and no data race. That is what Rattle's Rust dialect proves without contracts. There are no axioms.

**Proved** by contracts, whose words are in the `specs/` of each crate and follow Core's rule:

- `Network::subsidy`: what a block may make is that of Core's `GetBlockSubsidy` for each height and each interval, and never more
  than 50 coins. An interval of 0 would panic, and no network has one.
- `check_transaction`: in what passes, each output and the sum up to each is from 0 to 21 million coins, as `CheckTransaction` asks.
- `check_inputs`: in what passes, the same goes for the coins that are spent, as `CheckTxInputs` asks, and the fee is exactly what
  the coins are worth beyond the outputs, and not negative.
- `target_of`: it gives the number that Core's `SetCompact` makes of the bits, and none exactly where Core refuses them: for the
  bit of the sign, for 0 and for more than 256 bits. It never panics, and it ends.
- `write_size` and `read_size`: what is written is the form of Core's `WriteCompactSize`. What is read is that form of the size
  that comes out, so a longer form is refused, and each size up to Core's limit is read back.
- `read_place`: a place in a block that is told as a distance (BIP 152) is not before the one that it is counted from, and below
  2^16. What is read is the form of exactly that distance.
- `bits_of`: it gives what Core's `GetCompact` makes of the number. It never panics, and it ends.

**Proved** for whatever bytes come in: these never panic and always end. In `base` the readers of sizes, lists, transactions,
headers and blocks, in `peer` those of the version message, of items, of locators, of addresses and of the
question for single transactions of a block, and in `script` those of one operation
(`next_op`) and of the strict form of a signature. `last_push` never panics.

**Not proved**: that anything is correct, but for the contracts above, and that the rest of the code doesn't panic and ends. The
tests and the runs beside Core speak for that. Of what reads a peer's bytes this goes for `read_head`, `count_sigops`, `without`,
`without_separators`, `to_number`, `open_leaf`, `read_loose_der` and the machine for scripts, of which none is proved so far.

**Trusted**: what [Rattle's threat model](https://github.com/anthropics/rattle/blob/main/rattle/docs/THREAT_MODEL.md) lists.
