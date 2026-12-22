#!/bin/bash
# shellcheck disable=SC1111
# shellcheck disable=SC2154
# shellcheck source=/dev/null

set -ue;

source "./test/common.sh";

mkdir -p "${build_path}";

CFLAGS+=(-fsanitize=thread);
CXXFLAGS+=(-fsanitize=thread -fno-exceptions);

echo ""
echo "---------------------------"
echo "       tsan C check        "
echo "---------------------------"
echo ""

EXE="${build_path}/tsan_c.exe";
"${CC}" "${CFLAGS[@]}" "${test_path}/tsan.c" -o "${EXE}";

log_run;
"${EXE}" || true;

log_dependencies;
"${LDD}" "${EXE}" || true;

echo ""
echo "---------------------------"
echo "       tsan POSIX check        "
echo "---------------------------"
echo ""

EXE="${build_path}/tsan_posix.exe";
"${CC}" "${CFLAGS[@]}" "${test_path}/tsan_posix.c" -o "${EXE}";

log_run;
"${EXE}" || true;

log_dependencies;
"${LDD}" "${EXE}" || true;

echo ""
echo "---------------------------"
echo "      tsan C++ check       "
echo "---------------------------"
echo ""

EXE="${build_path}/tsan_cpp.exe";
"${CXX}" "${CXXFLAGS[@]}" "${test_path}/tsan.cpp" -o "${EXE}";

log_run;
"${EXE}" || true;

log_dependencies;
"${LDD}" "${EXE}" || true;

shopt -s nullglob;
rm -f "${root}/sanitizers.${target}/resource/lib"/*/libclang_rt.builtins-*.a;
rm -f "${root}/sanitizers.${target}/resource/lib"/*/clang_rt.crt*.o;