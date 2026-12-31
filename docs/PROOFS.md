# What is proved

`./build.sh prove` checks the proofs of our crates and of those that we take from n42-ra, by n42-ra's rules for Bazel. It needs
Bazel 9.4.0. `BAZEL_OUT` names its output folder, which takes 11 GB. The first run took 4 minutes with 40 jobs, and 15 GB of
memory were enough. `./build.sh build` and `test` check no proof, so nothing here speaks for what they build.

**Proved**, tests included: no undefined behaviour. Whatever bytes come in, the code reads and writes only its own memory, with
no use after free and no data race. That is what Rattle's Rust dialect proves without contracts. There are no axioms.

**Not proved**: that anything is correct, but for the contracts below, and that the code doesn't panic, end or run for ever. The
tests and the runs beside Core speak for that.

**Trusted**: what [Rattle's threat model](https://github.com/anthropics/rattle/blob/main/rattle/docs/THREAT_MODEL.md) lists.
