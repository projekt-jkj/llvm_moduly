#!/bin/bash
# shellcheck source=/dev/null
set -ue;

source "./argument_parser.sh";
source "./options/crt_tools_selection.sh";
source "./options/musl.sh";
source "./helpers.sh";

log_header "Musl";

MUSl_DIR="${BUILD_BASE}/musl_${MUSL_TAG}";
mkcd "${MUSl_DIR}";

log_begin "Musl configure";
"${MUSL_SOURCE}/configure" \
	"${MUSL_OPTIONS[@]}" \
>>"$LOG_FILE";
log_end "Musl configure";

log_begin "Musl build";
make "-j$CORES" >>"$LOG_FILE";
log_end "Musl build";

log_begin "Musl install";

rm -f "${SYSROOT_DIR}/lib/libc.so"
make install >>"$LOG_FILE";

mkdir -p "${INSTALL_RUNTIME_BASE}/dll";
move_dll libc "${SYSROOT_DIR}";

log_end "Musl install";

mkdir -p "$INSTALL_RUNTIME_BASE/licences";
cp -T \
	"${MUSL_SOURCE}/COPYRIGHT" \
	"$INSTALL_RUNTIME_BASE/licences/musl.txt";
log_licence "Musl" >>"$LOG_FILE";