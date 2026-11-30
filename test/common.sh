# shellcheck shell=bash
# shellcheck disable=SC1111
# shellcheck disable=SC2034
# shellcheck source=/dev/null

mode="$1";
root="$2";
test_path="./test/$3";
build_path="./test/build";

CC="/c/Users/Saša/scoop/apps/mingw-mstorsjo-llvm-ucrt/current/bin/clang";
CXX="${root}/bin/clang++";
MODULE_STD="${root}/sysroot/share/libc++/v1/std.cppm";

CFLAGS=(
	--sysroot=./install/runtime.win_x64/sysroot
	-resource-dir=./install/runtime.win_x64/resource
	-std=c23
);
CXXFLAGS=(
	--sysroot=./install/runtime.win_x64/sysroot
	-resource-dir=./install/runtime.win_x64/resource
	-std=c++23
);

if [ "$mode" = "static" ]
then
	build_path="${build_path}_static";

	CFLAGS+=(-static);
	CXXFLAGS+=(-static);
elif [ "$mode" = "dynamic" ]
then
	PATH="$(pwd)/install/runtime.win_x64/dll:$PATH";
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