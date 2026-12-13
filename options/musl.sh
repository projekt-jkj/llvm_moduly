# shellcheck shell=bash
# shellcheck disable=SC2034

MUSL_OPTIONS=(
	"--prefix=${SYSROOT_DIR}"
	"--syslibdir=${INSTALL_RUNTIME_BASE}/dll"
	"--target=${MUSL_TARGET}"
);


if [ "${STATIC_LIBS}" = "OFF" ]
then
	MUSL_OPTIONS+=(--disable-static);
fi
if [ "${DYNAMIC_LIBS}" = "OFF" ]
then
	MUSL_OPTIONS+=(--disable-shared);
fi