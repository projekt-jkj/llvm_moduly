#!/bin/bash
# shellcheck source=/dev/null
set -ue;

source "./argument_parser.sh";
source "./helpers.sh";
source "./options/llvm_runtime.sh";
source "./options/mingw.sh";
source "./options/musl.sh";

log_header "Base headers installation";

log_begin "Clang resource headers";
{
	mkcd "${LLVM_RESOURCE_HEADERS_DIR}";
	cmake -G Ninja \
		-Wno-dev \
		"-DCMAKE_INSTALL_PREFIX=${INSTALL_RUNTIME_BASE}" \
		-DLLVM_ENABLE_PROJECTS=clang \
		-DCLANG_RESOURCE_DIR=../resource \
		"${LLVM_SOURCE}/llvm";

	HEADERS=(core-resource-headers utility-resource-headers);
	case "${PLATFORM}" in
		x64)
			HEADERS+=(x86-resource-headers);
			;;
	esac
	if [ "${SYSTEM}" = "win" ]
	then
		HEADERS+=(windows-resource-headers);
	fi

	ninja_clean;
	install_ninja "${HEADERS[@]}";
} \
	>>"${LOG_FILE}";
log_end "Clang resource headers";

if [ "${SYSTEM}" = "win" ]
then
	MINGW_HEADERS_DIR="${BUILD_BASE}/mingw_headers_${MINGW_TAG}";
	mkcd "${MINGW_HEADERS_DIR}";

	log_begin "MinGW headers";
	{
		"${MINGW_SOURCE}/mingw-w64-headers/configure" \
			"${MINGW_COMMON_OPTIONS[@]}" \
			"${MINGW_HEADERS_OPTIONS[@]}";

		make_clean;
		make install;
	} \
		>>"${LOG_FILE}";
	log_end "MinGW headers";
elif [ "${SYSTEM}" = "lin" ]
then
	log_begin "Linux kernel headers";
	{
		make LLVM=1 \
			"ARCH=${LINUX_ARCH}" \
			"INSTALL_HDR_PATH=${SYSROOT_DIR}" \
			-C "${LINUX_SOURCE}" \
			headers_install;

		mkdir -p "${INSTALL_RUNTIME_BASE}/licences";
		cp -T \
			"${LINUX_SOURCE}/COPYING" \
			"${INSTALL_RUNTIME_BASE}/licences/linux.txt";
		log_licence "Linux";
	} \
		>>"${LOG_FILE}";
	log_end "Linux kernel headers";

	log_begin "Musl headers";
	{
		"${MUSL_SOURCE}/configure" "${MUSL_OPTIONS[@]}";

		make_clean;
		make install-headers;
	} \
		>>"${LOG_FILE}";
	log_end "Musl headers";
fi