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
- `bits_of`: it gives what Core's `GetCompact` makes of the number. It never panics, and it ends.

**Not proved**: that anything is correct, but for the contracts above, and that the code doesn't panic, end or run for ever. The
tests and the runs beside Core speak for that.

**Trusted**: what [Rattle's threat model](https://github.com/anthropics/rattle/blob/main/rattle/docs/THREAT_MODEL.md) lists.
