#!/bin/bash
# shellcheck source=/dev/null

source "target/common.sh";

"${COMMAND}" \
	-architectures=X86 \
	-target=win_x64 \
	-toolset=clang \
	-clang_tools \
	-lldb \
	-sanitizers \
	-clang_libraries \
	-llvm_libraries \
	-use_static_llvm_libraries \
	"$@";