#!/bin/bash
# shellcheck disable=SC2154
# shellcheck source=/dev/null

set -ue;

source "./test/common.sh";

CFLAGS+=(-lpthread);

mkdir -p "${build_path}";

echo "";
echo "---------------------------"
echo "    standard C threads     "
echo "---------------------------"

EXE="${build_path}/c_threads.exe";
"$CC" "${CFLAGS[@]}" "${test_path}/c_threads.c" -o "$EXE";

log_run;
"$EXE";

log_dependencies;
ldd "$EXE" || true;

echo ""
echo "---------------------------"
echo "   standard C++ threads    "
echo "---------------------------"

EXE="${build_path}/cpp_threads.exe";
"$CXX" "${CXXFLAGS[@]}" "${test_path}/cpp_threads.cpp" -o "$EXE";

log_run;
"$EXE";

log_dependencies;
ldd "$EXE" || true;

echo ""
echo "---------------------------"
echo "       POSIX threads       "
echo "---------------------------"

EXE="${build_path}/posix_threads.exe"
"$CC" "${CFLAGS[@]}" "${test_path}/posix_threads.c" -o "$EXE";

log_run;
"$EXE";

log_dependencies;
ldd "$EXE" || true;