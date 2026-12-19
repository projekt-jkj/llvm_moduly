# shellcheck shell=bash
# shellcheck disable=SC1111
# shellcheck disable=SC2034
# shellcheck source=/dev/null

shopt -s extglob;

mode="$1";
target="$2";
test_path="./test/$3";
build_path="./test/build";
root="$(pwd)/install";
system=${target%%_+([^_])};

CC="${root}/llvm_clang.${target}/bin/clang";
CXX="${root}/llvm_clang.${target}/bin/clang++";
MODULE_STD="${root}/runtime.${target}/sysroot/share/libc++/v1/std.cppm";

CFLAGS=(
	"--sysroot=${root}/runtime.${target}/sysroot"
	-std=c23
);
CXXFLAGS=(
	"--sysroot=${root}/runtime.${target}/sysroot"
	-std=c++23
);

if [ "${mode}" = "static" ]
then
	build_path="${build_path}_static";

	CFLAGS+=(-static);
	CXXFLAGS+=(-static);
elif [ "${mode}" = "static_sanitizer" ]
then
	build_path="${build_path}_static";

	CFLAGS+=(-static-libsan);
	CXXFLAGS+=(-static-libsan);
	export LD_LIBRARY_PATH="${root}/runtime.${target}/dll";
elif [ "${mode}" = "dynamic" ]
then
	build_path="${build_path}_dynamic";

	CFLAGS+=(
		"-Wl,--dynamic-linker=${root}/runtime.${target}/dll/ld-musl-x86_64.so.1"
	);
	CXXFLAGS+=(
		"-Wl,--dynamic-linker=${root}/runtime.${target}/dll/ld-musl-x86_64.so.1"
	);
	PATH="${root}/runtime.${target}/dll:${PATH}";
	export LD_LIBRARY_PATH="${root}/runtime.${target}/dll";
elif [ "${mode}" = "dynamic_sanitizer" ]
then
	build_path="${build_path}_dynamic";

	CFLAGS+=(
		-shared-libsan
		"-Wl,--dynamic-linker=${root}/runtime.${target}/dll/ld-musl-x86_64.so.1"
	);
	CXXFLAGS+=(
		-shared-libsan
		"-Wl,--dynamic-linker=${root}/runtime.${target}/dll/ld-musl-x86_64.so.1"
	);
	PATH="${root}/sanitizers.${target}/dll:${root}/runtime.${target}/dll:${PATH}";
	export LD_LIBRARY_PATH="${root}/sanitizers.${target}/dll:${root}/runtime.${target}/dll";
else
	echo "Invalid mode „${mode}“.";
	exit 1;
fi

if [ "${mode}" = "static_sanitizer" ] || [ "${mode}" = "dynamic_sanitizer" ]
then
	cp "${root}/runtime.${target}/resource/lib"/*/*.a "${root}/sanitizers.${target}/resource/lib"/*;
	cp "${root}/runtime.${target}/resource/lib"/*/*.o "${root}/sanitizers.${target}/resource/lib"/* || true;

	CFLAGS+=(
		"-idirafter" "${root}/runtime.${target}/resource/include"
		"-resource-dir=${root}/sanitizers.${target}/resource"
	);
	CXXFLAGS+=(
		"-idirafter" "${root}/runtime.${target}/resource/include"
		"-resource-dir=${root}/sanitizers.${target}/resource"
	);
else
	CFLAGS+=("-resource-dir=${root}/runtime.${target}/resource");
	CXXFLAGS+=("-resource-dir=${root}/runtime.${target}/resource");
fi

if [ "${system}" = "lin" ]
then
	LDD="${root}/runtime.${target}/dll/ldd";
	CXXFLAGS+=(-isystem "${root}/runtime.${target}/sysroot/include/c++/v1");
elif [ "${system}" = "win" ]
then
	LDD="ldd";
fi

log_run()
{
	printf "=== Test run\n";
}
log_dependencies()
{
	printf "\n=== Dynamic dependencies:\n";
}