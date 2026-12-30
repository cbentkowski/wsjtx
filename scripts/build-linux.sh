#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail

source_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
build_dir=${BUILD_DIR:-"$HOME/wsjtx-build"}
hamlib=${HAMLIB_PREFIX:-"$HOME/hamlib-prefix"}

# Keep Ubuntu's compiler suite together even if Homebrew precedes it in PATH.
export PATH="/usr/bin:/bin:$PATH"
cmake -S "$source_dir" -B "$build_dir" \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_PREFIX_PATH="$hamlib" \
  -DWSJT_BUILD_TESTS=ON -DWSJT_SKIP_MANPAGES=ON
cmake --build "$build_dir" --parallel "${JOBS:-8}"
QT_QPA_PLATFORM=offscreen ctest --test-dir "$build_dir" --output-on-failure

# Keep decoder scratch files outside the checkout.
cd "$build_dir"
./jt9 -8 "$source_dir/samples/FT8/210703_133430.wav" | tee ft8-smoke.log
grep -Eq '^133430 .*~ ' ft8-smoke.log
