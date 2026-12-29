# shellcheck shell=bash
# shellcheck disable=SC2034

MUSL_OPTIONS=(
	"--prefix=${SYSROOT_DIR}"
	"--syslibdir=${SYSROOT_DIR}"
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
export LDFLAGS="${LDFLAGS:-} -Wl,-soname,libc.dll";