#!/bin/bash
# build.sh [build|release|test [CRATE...]]: runs n42-ra's build script on the crates of crates.list, its own and ours.
# build.sh prove [OPTION...]: checks the proofs of all of them with Bazel, by n42-ra's rules. docs/PROOFS.md says more.
#
# n42-ra stands beside this repository, as Rattle does. Its files are taken at one commit, so that work in that folder
# never gets in here. Its test vectors come too, so that a test covers all that we use.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"

N42_RA=5bcae723
REUSED=(prim crypto secp store wire)

export RATTLE_SOURCE=${RATTLE_SOURCE:-$(realpath ../rattle/rattle)}
tree=$PWD/build/tree
mkdir -p "$tree"
rm -rf "$tree/crates" "$tree/testdata"
git -C "${N42_RA_SOURCE:-../n42-ra}" archive "$N42_RA" build.sh bazel-rules.sh MODULE.bazel MODULE.bazel.lock .bazelversion watched.sh testdata "${REUSED[@]/#/crates/}" | tar -x -C "$tree"
# What we add to its `store`, until it may have that itself.
patch -s -d "$tree" -p1 < store-by-heads.patch
cp -r crates crates.list testdata "$tree"
[ "${1:-}" = prove ] || exec "$tree/build.sh" "$@"
cd "$tree"
bash bazel-rules.sh
exec bazel ${BAZEL_OUT:+--output_base="$BAZEL_OUT"} build --override_module=rattle="$RATTLE_SOURCE" "${@:2}" //crates/...
