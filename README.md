# raBTC

A Bitcoin full node written from scratch in [Rattle](https://github.com/anthropics/rattle). Research only: do not use it with real funds.

The aim is the behaviour of Bitcoin Core's node with as little code as possible: consensus validation, chain state, P2P, mempool, mining templates and JSON-RPC. [rBTC](https://github.com/n42blockchain/rBTC), the Rust node beside it, is a reference for design. Bitcoin Core decides where the two differ.

Nothing runs yet. [The plan](docs/PLAN.md) has the stages. The first three are done: transactions, blocks, signatures and addresses, then scripts, then the chain with its coins on the disk.

## Building

You need x86-64 Linux, and beside this folder a clone of [n42-ra](https://github.com/n42blockchain/n42-ra) and one of Rattle with its compiler built from source. The script uses only one commit of n42-ra, whatever is checked out there.

```sh
./build.sh test  # all tests, or those of the crates named after it
```

## License

Licensed under either of [Apache License 2.0](LICENSE-APACHE) or [MIT](LICENSE-MIT), at your option.
