#!/bin/bash
# shellcheck disable=SC1111
# shellcheck disable=SC2154
# shellcheck source=/dev/null

set -ue;

source "./test/common.sh";

mkdir -p "${build_path}";

echo ""
echo "---------------------------"
echo "     filesystem check      "
echo "---------------------------"
echo ""

EXE="${build_path}/filesystem.exe";
"$CXX" "${CXXFLAGS[@]}" "${test_path}/filesystem.cpp" -o "$EXE";
"$EXE";

echo ""
echo "---------------------------"
echo "     exceptions check      "
echo "---------------------------"
echo ""

EXE="${build_path}/exceptions.exe";
"$CXX" "${CXXFLAGS[@]}" "${test_path}/exceptions.cpp" -o "$EXE";
"$EXE";

echo ""
echo "---------------------------"
echo "     import std check      "
echo "---------------------------"
echo ""

MODULE_STD="./install/runtime.win_x64/sysroot/share/libc++/v1/std.cppm";

EXE="${build_path}/module_std.exe";
"$CXX" "${CXXFLAGS[@]}" -x c++-module "${MODULE_STD}" --precompile \
	-Wno-reserved-module-identifier \
	-o "${build_path}/std.pcm";
"$CXX" "${CXXFLAGS[@]}" "-fprebuilt-module-path=${build_path}" \
	"${test_path}/module_std.cpp" -o "$EXE";
"$EXE";