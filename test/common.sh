# shellcheck shell=bash
# shellcheck disable=SC1111
# shellcheck disable=SC2034
# shellcheck source=/dev/null

mode="$1";
target="$2";
test_path="./test/$3";
build_path="./test/build";
root="$(pwd)/install";

CC="${root}/llvm_clang.${target}/bin/clang";
CXX="${root}/llvm_clang.${target}/bin/clang++";
MODULE_STD="${root}/runtime.${target}/sysroot/share/libc++/v1/std.cppm";

CFLAGS=(
	"--sysroot=${root}/runtime.${target}/sysroot"
	"-resource-dir=${root}/runtime.${target}/resource"
	-std=c23
);
CXXFLAGS=(
	"--sysroot=${root}/runtime.${target}/sysroot"
	"-resource-dir=${root}/runtime.${target}/resource"
	-std=c++23
);

if [ "$mode" = "static" ]
then
	build_path="${build_path}_static";

	CFLAGS+=(-static);
	CXXFLAGS+=(-static);
elif [ "$mode" = "dynamic" ]
then
	PATH="${root}/runtime.${target}/dll:$PATH";
	build_path="${build_path}_dynamic";
else
	echo "Invalid mode „$mode“.";
	exit 1;
fi

log_run()
{
	printf "=== Test run\n";
}
log_dependencies()
{
	printf "\n=== Dynamic dependencies:\n";
}