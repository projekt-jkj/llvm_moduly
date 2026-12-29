#!/bin/bash
# shellcheck source=/dev/null
set -ue;

source "argument_parser.sh";
source "helpers.sh";
source "./options/llvm_libraries.sh";

log_header "LLVM libraries";
mkcd "${LLVM_LIBRARIES_DIR}";

# -------------------
#    configuration
# -------------------

log_begin "LLVM libraries configure";

cmake -G Ninja \
	-Wno-dev \
	"${FULL_RUNTIME_OPTIONS[@]}" \
	"${LLVM_OPTIONS[@]}" \
	"${CLANG_OPTIONS[@]}" \
	"${LIBCLANG_OPTIONS[@]}" \
	"${LLVM_SOURCE}/llvm" \
	>>"${LOG_FILE}";

log_end "LLVM libraries configure";

# -----------
#    build
# -----------

if [ "${BUILD_TYPE}" = "libraries_test" ]
then
	log_begin "LLVM libraries build";
	ninja_clean;
	build_all;
	log_end "LLVM libraries build";

	log_begin "LLVM libraries tests";
	build check-all;
	log_end "LLVM libraries tests";

	exit 1;
fi

ninja_clean;
for dist in "${DISTRIBUTIONS[@]}"
do
	log_begin "LLVM libraries build ${dist}";
	build_distribution "${dist}";
	log_end "LLVM libraries build ${dist}";
done

if [ "${BUILD_TYPE}" = "libraries_build" ]
then
	exit 1;
fi

# -----------------
#    instalation
# -----------------

log_begin "LLVM libraries install";

for dist in "${DISTRIBUTIONS[@]}"
do
	rm -f "$(install_dir "${dist}")/lib/*.so";
	install_distribution "${dist}" "$(install_dir "${dist}")";
done

if [ "${DYNAMIC_LIBS}" = ON ]
then
	lib_llvm="libLLVM-${LLVM_MAJOR_VERSION}";

	if [ "${BUILD_LLVM_LIBRARIES}" = ON ]
	then
		llvm_install_dir="$(install_dir llvm_libraries)";

		mkdir -p "${llvm_install_dir}/dll";
		move_dll "${lib_llvm}" "${llvm_install_dir}/${DLL_DIR}" "${llvm_install_dir}/dll";
		patch_dll "${llvm_install_dir}/dll" "${lib_llvm}.dll" libc++.dll libunwind.dll libc.dll;
	fi
	if [ "${BUILD_CLANG_LIBRARIES}" = ON ]
	then
		clang_install_dir="$(install_dir clang_libraries)";
		mkdir -p "${clang_install_dir}/dll";

		move_dll "${lib_llvm}" "${clang_install_dir}/${DLL_DIR}" "${clang_install_dir}/dll";
		move_dll libclang "${clang_install_dir}/${DLL_DIR}" "${clang_install_dir}/dll";
		move_dll libclang-cpp "${clang_install_dir}/${DLL_DIR}" "${clang_install_dir}/dll";

		patch_dll "${clang_install_dir}/dll" "${lib_llvm}.dll" libc++.dll libunwind.dll libc.dll;
		patch_dll "${clang_install_dir}/dll" libclang.dll "${lib_llvm}.dll" libc++.dll libc.dll;
		patch_dll "${clang_install_dir}/dll" libclang-cpp.dll "${lib_llvm}.dll" libc++.dll libc.dll;
	fi
fi

log_end "LLVM libraries install";