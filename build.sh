#!/bin/bash
# build.sh [build|release|test [CRATE...]]: runs n42-ra's build script on the crates of crates.list, its own and ours.
#
# n42-ra stands beside this repository, as Rattle does. Its files are taken at one commit, so that work in that folder
# never gets in here. Its test vectors come too, so that a test covers all that we use.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"

N42_RA=863a4f22
REUSED=(prim crypto secp store)

export RATTLE_SOURCE=${RATTLE_SOURCE:-$(realpath ../rattle/rattle)}
tree=$PWD/build/tree
mkdir -p "$tree"
rm -rf "$tree/crates" "$tree/testdata"
git -C "${N42_RA_SOURCE:-../n42-ra}" archive "$N42_RA" build.sh watched.sh testdata "${REUSED[@]/#/crates/}" | tar -x -C "$tree"
cp -r crates crates.list testdata "$tree"
exec "$tree/build.sh" "$@"
