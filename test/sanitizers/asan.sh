#!/bin/bash
# shellcheck disable=SC1111
# shellcheck disable=SC2154
# shellcheck source=/dev/null

set -ue;

source "./test/common.sh";

mkdir -p "${build_path}";

CFLAGS+=(-fsanitize=address);
CXXFLAGS+=(-fsanitize=address);

echo ""
echo "---------------------------"
echo "       asan C check        "
echo "---------------------------"
echo ""

EXE="${build_path}/asan_c.exe";
"${CC}" "${CFLAGS[@]}" "${test_path}/asan.c" -o "${EXE}";

log_run;
"${EXE}" || true;

log_dependencies;
"${LDD}" "${EXE}" || true;

if [ "${system}" = "lin" ]
then
	echo ""
	echo "---------------------------"
	echo "      asan C++ check       "
	echo "---------------------------"
	echo ""

	EXE="${build_path}/asan_cpp.exe";
	"${CXX}" "${CXXFLAGS[@]}" "${test_path}/asan.cpp" -o "${EXE}";

	log_run;
	"${EXE}" || true;

	log_dependencies;
	"${LDD}" "${EXE}" || true;

	echo ""
	echo "---------------------------"
	echo "     memory leak check     "
	echo "---------------------------"
	echo ""

	EXE="${build_path}/asan_leak.exe";
	"${CC}" "${CFLAGS[@]}" "${test_path}/lsan.c" -o "${EXE}";

	log_run;
	"${EXE}" || true;

	log_dependencies;
	"${LDD}" "${EXE}" || true;
fi

shopt -s nullglob;
rm -f "${root}/sanitizers.${target}/resource/lib"/*/libclang_rt.builtins-*.a;
rm -f "${root}/sanitizers.${target}/resource/lib"/*/clang_rt.crt*.o;