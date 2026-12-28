#!/bin/bash
# shellcheck source=/dev/null
set -ue;
shopt -s nullglob;

source "./argument_parser.sh";
source "./helpers.sh";
source "./options/components.sh";
source "./options/llvm_runtime.sh";

log_header "LLVM runtime";

# --------------------
#    static runtime
# --------------------

log_begin "LLVM static runtime configure";

mkcd "${LLVM_STATIC_RUNTIME_DIR}";
cmake -G Ninja \
	-Wno-dev \
	"-DLLVM_ENABLE_RUNTIMES=libunwind;libcxxabi;libcxx" \
	"-DCMAKE_INSTALL_PREFIX=${SYSROOT_DIR}" \
	"${CMAKE_RUNTIME_OPTIONS[@]}" \
	"${LIBUNWIND_OPTIONS[@]}" \
	"${LIBCXX_ABI_OPTIONS[@]}" \
	"${LIBCXX_OPTIONS[@]}" \
	"${STATIC_OPTIONS[@]}" \
	"${LLVM_SOURCE}/runtimes" \
	>>"${LOG_FILE}";

log_end "LLVM static runtime configure";

LLVM_STATIC_BUILD=();
LLVM_STATIC_INSTALL=(cxx-headers cxx-modules cxxabi-headers unwind-headers);

if [ "${STATIC_LIBS}" = "ON" ]
then
	LLVM_STATIC_BUILD+=(cxx cxxabi unwind);
	LLVM_STATIC_INSTALL+=(cxx cxxabi unwind)
else
	LLVM_STATIC_BUILD+=(unwind generate-cxx-headers generate-cxxabi-headers);
fi

log_begin "LLVM static runtime build";
ninja_clean;
build "${LLVM_STATIC_BUILD[@]}";
log_end "LLVM static runtime build";

log_begin "LLVM static runtime install";
install "${SYSROOT_DIR}" "${LLVM_STATIC_INSTALL[@]}";
log_end "LLVM static runtime install";

mkdir -p "${INSTALL_RUNTIME_BASE}/licences";
cp -T "${LLVM_SOURCE}/libcxx/LICENSE.TXT" "${INSTALL_RUNTIME_BASE}/licences/libc++.txt";
cp -T "${LLVM_SOURCE}/libcxxabi/LICENSE.TXT" "${INSTALL_RUNTIME_BASE}/licences/libc++abi.txt";
cp -T "${LLVM_SOURCE}/libunwind/LICENSE.TXT" "${INSTALL_RUNTIME_BASE}/licences/libunwind.txt";
log_licence "LLVM runtime" >>"${LOG_FILE}";

# ---------------------
#    dynamic runtime
# ---------------------

if [ "${DYNAMIC_LIBS}" = "ON" ]
then
	log_begin "LLVM dynamic runtime configure";

	mkcd "${LLVM_DYNAMIC_RUNTIME_DIR}";
	cmake -G Ninja \
		-Wno-dev \
		"-DLLVM_ENABLE_RUNTIMES=libunwind;libcxxabi;libcxx" \
		"-DCMAKE_INSTALL_PREFIX=${SYSROOT_DIR}" \
		"${CMAKE_RUNTIME_OPTIONS[@]}" \
		"${LIBUNWIND_OPTIONS[@]}" \
		"${LIBCXX_ABI_OPTIONS[@]}" \
		"${LIBCXX_OPTIONS[@]}" \
		"${DYNAMIC_OPTIONS[@]}" \
		"${LLVM_SOURCE}/runtimes" \
		>>"${LOG_FILE}";

	log_end "LLVM dynamic runtime configure";

	log_begin "LLVM dynamic runtime build";
	ninja_clean;
	build cxx unwind;
	log_end "LLVM dynamic runtime build";

	log_begin "LLVM dynamic runtime install";

	rm -f "${SYSROOT_DIR}/lib/libc++.so" "${SYSROOT_DIR}/lib/libunwind.so"
	install "${SYSROOT_DIR}" cxx unwind;

	mkdir -p "${INSTALL_RUNTIME_BASE}/dll";
	move_dll libunwind "${SYSROOT_DIR}/${DLL_DIR}";
	move_dll libc++ "${SYSROOT_DIR}/${DLL_DIR}";

	patch_dll "${INSTALL_RUNTIME_BASE}/dll" libunwind.dll libc.dll
	patch_dll "${INSTALL_RUNTIME_BASE}/dll" libc++.dll libunwind.dll libc.dll

	log_end "LLVM dynamic runtime install";
fi

# ----------------
#    sanitizers
# ----------------

if [ "${BUILD_SANITIZERS}" = ON ]
then
	INSTALL_SANITIZERS_DIR="$(install_dir sanitizers)";
	SANITIZERS_RESOURCE_DIR="${INSTALL_SANITIZERS_DIR}/resource/lib/${OS_NAME}"

	log_begin "LLVM sanitizers configure";

	mkcd "${LLVM_SANITIZERS_DIR}";
	cmake -G Ninja \
		-Wno-dev \
		"-DCMAKE_INSTALL_PREFIX=$(install_dir sanitizers)/resource" \
		"${FULL_RUNTIME_OPTIONS[@]}" \
		"${COMPILER_RT_OPTIONS[@]}" \
		"${LLVM_SOURCE}/compiler-rt" \
		>>"${LOG_FILE}";

	log_end "LLVM sanitizers configure";

	log_begin "LLVM sanitizers build";
	ninja_clean;
	build "${SANITIZERS[@]}";
	log_end "LLVM sanitizers build";

	log_begin "LLVM sanitizers install";

	rm -f "${SANITIZERS_RESOURCE_DIR}/*.so";
	install_ninja "${SANITIZERS[@]}";

	mkdir -p "${INSTALL_SANITIZERS_DIR}/dll";
	SANITIZERS_DLL="$(find "${SANITIZERS_RESOURCE_DIR}" -maxdepth 1 -regex '.*\.\(so\|dll\)')";

	shopt -s extglob;
	while read -r dll
	do
		name="${dll##*/}";
		core_name="${name%.*}";
		move_dll "${core_name}" "${SANITIZERS_RESOURCE_DIR}" "${INSTALL_SANITIZERS_DIR}/dll";
		patch_dll "${INSTALL_SANITIZERS_DIR}/dll" "${core_name}.dll" libc++.dll libunwind.dll libc.dll;
	done <<<"${SANITIZERS_DLL}";

	log_end "LLVM sanitizers install";

	mkdir -p "${INSTALL_SANITIZERS_DIR}/licences";
	cp -T "${LLVM_SOURCE}/compiler-rt/LICENSE.TXT" "${INSTALL_SANITIZERS_DIR}/licences/compiler-rt.txt";
	log_licence "LLVM sanitizers" >>"${LOG_FILE}";
fi