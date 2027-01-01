# raBTC

A Bitcoin full node written from scratch in [Rattle](https://github.com/anthropics/rattle). Research only: do not use it with real funds.

The aim is the behaviour of Bitcoin Core's node with as little code as possible: consensus validation, chain state, P2P, mempool, mining templates and JSON-RPC. [rBTC](https://github.com/n42blockchain/rBTC), the Rust node beside it, is a reference for design. Bitcoin Core decides where the two differ.

[The plan](docs/PLAN.md) has the stages. Six are done: transactions, blocks, signatures and addresses; scripts; the chain with its coins on the disk; loading it from other nodes; the pool of transactions that wait for a block; and JSON-RPC. So a node runs on regtest beside those of Core and answers as they do. It has no wallet.

## Building

You need x86-64 Linux, and beside this folder a clone of [n42-ra](https://github.com/n42blockchain/n42-ra) and one of Rattle with its compiler built from source. The script uses only one commit of n42-ra, whatever is checked out there.

```sh
./build.sh test  # all tests, or those of the crates named after it
./build.sh release  # a node to use; `build` compiles faster, but its node checks signatures at half the speed
build/tree/build/release/node -datadir=FOLDER -connect=127.0.0.1:18444 -port=18555 -rpcport=18554  # on regtest
```

With `-prune=550` or more, old blocks go once all of them take more MiB than that. With `-txindex=1`, `getrawtransaction` finds every transaction of the chain.

As in Core, scripts and signatures aren't checked up to a block that Core's release names, once the best headers have it with two weeks of work on top. All else is checked. `-assumevalid=0` checks them all, `-assumevalid=HASH` names another block, and regtest has none.

With Core's method `loadtxoutset`, the node begins with the coins after a block whose hash is in Core's list, from a file of Core's `dumptxoutset`. It takes them once it has the headers up to there and nothing in its pool, and goes on at once, while the full chain checks all blocks behind it. Until that is through, `getchainstates` says `"validated": false`, and there is no index of transactions. Then the full chain takes over. If its coins are others, the node ends, and says what to do. While it loads the file, and while it compares the coins at the end, it answers nobody: on mainnet that takes some minutes each.

The node takes questions from this computer only, by default on the port of Core's network. Its password is new at each start, in `FOLDER/.cookie`, so Core's own client works too:

```sh
bitcoin-cli -regtest -rpcport=18554 -rpccookiefile=FOLDER/.cookie getblockchaininfo
```

## License

Licensed under either of [Apache License 2.0](LICENSE-APACHE) or [MIT](LICENSE-MIT), at your option.
