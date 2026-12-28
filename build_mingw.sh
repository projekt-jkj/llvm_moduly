#!/bin/bash
# shellcheck source=/dev/null
set -ue;

CORES=4;

source "./argument_parser.sh";
source "./options/crt_tools_selection.sh";
source "./options/mingw.sh";
source "./helpers.sh";

log_header "MinGW CRT";

MINGW_BUILD_DIR="${BUILD_BASE}/mingw_crt_${MINGW_TAG}";
mkcd "${MINGW_BUILD_DIR}";

log_begin "MinGW CRT configure";
"${MINGW_SOURCE}/mingw-w64-crt/configure" \
	"${MINGW_COMMON_OPTIONS[@]}" \
	"${MINGW_CRT_OPTIONS[@]}" \
	>>"${LOG_FILE}";
log_end "MinGW CRT configure";

log_begin "MinGW CRT build";
make_clean;
make "-j${CORES}">>"${LOG_FILE}";
log_end "MinGW CRT build";

log_begin "MinGW CRT install";
make install >>"${LOG_FILE}";
log_end "MinGW CRT install";

mkdir -p "${INSTALL_RUNTIME_BASE}/licences";
cp -T \
	"${MINGW_SOURCE}/COPYING" \
	"${INSTALL_RUNTIME_BASE}/licences/mingw_w64_root.txt";
cp -T \
	"${MINGW_SOURCE}/COPYING.MinGW-w64/COPYING.MinGW-w64.txt" \
	"${INSTALL_RUNTIME_BASE}/licences/mingw_w64.txt";
cp -T \
	"${MINGW_SOURCE}/COPYING.MinGW-w64-runtime/COPYING.MinGW-w64-runtime.txt" \
	"${INSTALL_RUNTIME_BASE}/licences/mingw_w64_runtime.txt";
log_licence "MinGW" >>"${LOG_FILE}";