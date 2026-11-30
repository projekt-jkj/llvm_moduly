#!/bin/bash
# shellcheck disable=SC2154
# shellcheck source=/dev/null

set -ue;

source "./test/common.sh";

mkdir -p "${build_path}";

EXE="${build_path}/cpp.exe";
"$CXX" "${CXXFLAGS[@]}" -v "${test_path}/main.cpp" -o "$EXE";

echo ""
echo "---------------------------"
echo "        run output         "
echo "---------------------------"
echo ""

"$EXE";

echo ""
echo "---------------------------"
echo "     dynamic libraries     "
echo "---------------------------"
echo ""

ldd "$EXE" || true;