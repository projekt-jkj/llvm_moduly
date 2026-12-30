# shellcheck shell=bash

export CC="${CLANG}";
export CXX="${CLANG_PP}";
export CPP="${CLANG_CPP}";
export LD="${LLD}";
export AR="${LLVM_AR}";
export RC="${LLVM_WINDRES}"
export RANLIB="${LLVM_RANLIB}";
export DLLTOOL="${LLVM_DLLTOOL}";

export CFLAGS="-resource-dir=${RESOURCE_DIR} --sysroot=${SYSROOT_DIR}";
export CXXFLAGS="-resource-dir=${RESOURCE_DIR} --sysroot=${SYSROOT_DIR}";
export CPPFLAGS="-resource-dir=${RESOURCE_DIR} --sysroot=${SYSROOT_DIR}";
export RCFLAGS="-I ${SYSROOT_DIR}/include -resource-dir=${RESOURCE_DIR}";

if [ "${SYSTEM}" = "lin" ]
then
	export LDFLAGS="${RESOURCE_DIR}/lib/linux/libclang_rt.builtins-${LLVM_PLATFORM_NAME}.a";
fi