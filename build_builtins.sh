#!/bin/bash
# shellcheck source=/dev/null
set -ue;

source "./argument_parser.sh";
source "./helpers.sh";
source "./options/components.sh";
source "./options/llvm_runtime.sh";

log_header "Compiler-rt builtins";

mkcd "${LLVM_BUILTINS_DIR}";

log_begin "Compiler-rt builtins configure";
cmake -G Ninja \
	-Wno-dev \
	"-DCMAKE_INSTALL_PREFIX=${RESOURCE_DIR}" \
	"${CMAKE_RUNTIME_OPTIONS[@]}" \
	"${BUILTINS_OPTIONS[@]}" \
	"${LLVM_SOURCE}/compiler-rt" \
	>>"${LOG_FILE}";

log_end "Compiler-rt builtins configure";

log_begin "Compiler-rt builtins build";
ninja_clean;
build "${COMPILER_BUILTINS[@]}";
log_end "Compiler-rt builtins build";

log_begin "Compiler-rt builtins install";
install_ninja "${COMPILER_BUILTINS[@]}";
log_end "Compiler-rt builtins install";

mkdir -p "${INSTALL_RUNTIME_BASE}/licences";
cp -T "${LLVM_SOURCE}/compiler-rt/LICENSE.TXT" "${INSTALL_RUNTIME_BASE}/licences/compiler-rt.txt";
log_licence "Compiler-rt" >>"${LOG_FILE}";