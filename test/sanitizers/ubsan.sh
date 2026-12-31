#!/bin/bash
# shellcheck disable=SC1111
# shellcheck disable=SC2154
# shellcheck source=/dev/null

set -ue;

source "./test/common.sh";

mkdir -p "${build_path}";

CFLAGS+=(-fsanitize=undefined);
CXXFLAGS+=(-fsanitize=vptr);

echo ""
echo "---------------------------"
echo "      ubsan C check        "
echo "---------------------------"
echo ""

EXE="${build_path}/ubsan_c.exe";
"${CC}" "${CFLAGS[@]}" "${test_path}/ubsan.c" -o "${EXE}";

log_run;
"${EXE}" || true;

log_dependencies;
"${LDD}" "${EXE}" || true;

echo ""
echo "----------------------------"
echo "      ubsan C++ check       "
echo "----------------------------"
echo ""

EXE="${build_path}/ubsan_cpp.exe";
"${CXX}" "${CXXFLAGS[@]}" "${test_path}/ubsan.cpp" -o "${EXE}";

log_run;
"${EXE}" || true;

log_dependencies;
"${LDD}" "${EXE}" || true;

shopt -s nullglob;
rm -f "${root}/sanitizers.${target}/resource/lib"/*/libclang_rt.builtins-*.a;
rm -f "${root}/sanitizers.${target}/resource/lib"/*/clang_rt.crt*.o;