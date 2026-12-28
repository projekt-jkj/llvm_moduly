#!/bin/bash
# shellcheck disable=SC2086

# This skript provides a quick sanity check for the C/C++ toolchain.
# It is a temporary development script intended for local testing and is not configurable for custom installation prefixes.
# Users building with a different layout or install path may need to adjust or replace it.

set -ue;
shopt -s extglob;

TARGET="$1";
SYSTEM=${TARGET%%_+([^_])};
shift;

C_COMPILATION_CHECK=OFF;
CPP_COMPILATION_CHECK=OFF;

THREAD_CHECK=OFF;
ASAN_CHECK=OFF;
UBSAN_CHECK=OFF;
LSAN_CHECK=OFF;
TSAN_CHECK=OFF;

OTHER_CPP=OFF;
ALL_CHECKS=ON;

STATIC_CHECK=OFF;
DYNAMIC_CHECK=OFF;


for arg in "$@"
do
	case "${arg}" in
		static|-static)
			STATIC_CHECK=ON;
			;;
		dynamic|-dynamic)
			DYNAMIC_CHECK=ON;
			;;
		base|-base)
			C_COMPILATION_CHECK=ON;
			CPP_COMPILATION_CHECK=ON;
			ALL_CHECKS=OFF;
			;;
		c|-c)
			C_COMPILATION_CHECK=ON;
			ALL_CHECKS=OFF;
			;;
		cpp|-cpp)
			CPP_COMPILATION_CHECK=ON;
			ALL_CHECKS=OFF;
			;;

		thread|-thread)
			THREAD_CHECK=ON;
			ALL_CHECKS=OFF;
			;;
		asan|-asan)
			ASAN_CHECK=ON;
			ALL_CHECKS=OFF;
			;;
		ubsan|-ubsan)
			UBSAN_CHECK=ON;
			ALL_CHECKS=OFF;
			;;
		lsan|-lsan)
			LSAN_CHECK=ON;
			ALL_CHECKS=OFF;
			;;
		tsan|-tsan)
			TSAN_CHECK=ON;
			ALL_CHECKS=OFF;
			;;

		other|-other)
			OTHER_CPP=ON;
			ALL_CHECKS=OFF;
			;;
		*)
			echo "Unknown argument: ${arg}";
			exit 1;
			;;
	esac
done

if [ "${ALL_CHECKS}" = "ON" ]
then
	C_COMPILATION_CHECK=ON;
	CPP_COMPILATION_CHECK=ON;
	THREAD_CHECK=ON;
	OTHER_CPP=ON;

	ASAN_CHECK=ON;
	UBSAN_CHECK=ON;
	LSAN_CHECK=ON;
	TSAN_CHECK=ON;
fi
if [ "${STATIC_CHECK}" = "OFF" ] && [ "${DYNAMIC_CHECK}" = "OFF" ]
then
	STATIC_CHECK=ON;
	DYNAMIC_CHECK=ON;
fi

if [ "${C_COMPILATION_CHECK}" = "ON" ]
then
	echo "==========================="
	echo "       C compilation       "
	echo "==========================="

	if [ "${STATIC_CHECK}" = "ON" ]
	then
		echo "Static linking";
		./test/base/c.sh static "${TARGET}" "base";
	fi

	if [ "${DYNAMIC_CHECK}" = "ON" ]
	then
		echo "Dynamic linking";
		./test/base/c.sh dynamic "${TARGET}" "base";
	fi
fi

if [ "${CPP_COMPILATION_CHECK}" = "ON" ]
then
	echo ""
	echo "==========================="
	echo "      C++ compilation      "
	echo "==========================="

	if [ "${STATIC_CHECK}" = "ON" ]
	then
		echo "Static linking";
		./test/base/cpp.sh static "${TARGET}" "base";
	fi

	if [ "${DYNAMIC_CHECK}" = "ON" ]
	then
		echo "Dynamic linking";
		./test/base/cpp.sh dynamic "${TARGET}" "base";
	fi
fi

if [ "${THREAD_CHECK}" = "ON" ]
then
	echo ""
	echo "==========================="
	echo "       thread check        "
	echo "==========================="

	if [ "${STATIC_CHECK}" = "ON" ]
	then
		echo "Static linking";
		./test/threads/check.sh static "${TARGET}" "threads";
	fi

	if [ "${DYNAMIC_CHECK}" = "ON" ]
	then
		echo "Dynamic linking";
		./test/threads/check.sh dynamic "${TARGET}" "threads";
	fi
fi

if [ "${ASAN_CHECK}" = "ON" ]
then
	echo ""
	echo "==========================="
	echo "        asan check         "
	echo "==========================="

	if [ "${DYNAMIC_CHECK}" = "ON" ]
	then
		echo "Dynamic sanitizers";
		./test/sanitizers/asan.sh dynamic_sanitizer "${TARGET}" "sanitizers";
	fi
	if [ "${STATIC_CHECK}" = "ON" ] && [ "${SYSTEM}" = "lin" ]
	then
		echo "Static sanitizers";
		./test/sanitizers/asan.sh static_sanitizer "${TARGET}" "sanitizers";
	fi
fi

if [ "${UBSAN_CHECK}" = "ON" ]
then
	echo ""
	echo "==========================="
	echo "       ubsan check         "
	echo "==========================="

	if [ "${DYNAMIC_CHECK}" = "ON" ]
	then
		echo "Dynamic sanitizers";
		./test/sanitizers/ubsan.sh dynamic_sanitizer "${TARGET}" "sanitizers";
	fi
	if [ "${STATIC_CHECK}" = "ON" ] && [ "${SYSTEM}" = "lin" ]
	then
		echo "Static sanitizers";
		./test/sanitizers/ubsan.sh static_sanitizer "${TARGET}" "sanitizers";
	fi
fi

if [ "${LSAN_CHECK}" = "ON" ] && [ "${STATIC_CHECK}" = "ON" ] && [ "${SYSTEM}" = "lin" ]
then
	echo ""
	echo "==========================="
	echo "        lsan check         "
	echo "==========================="

	echo "Static sanitizers";
	./test/sanitizers/lsan.sh static_sanitizer "${TARGET}" "sanitizers";
fi

if [ "${TSAN_CHECK}" = "ON" ] && [ "${SYSTEM}" = "lin" ]
then
	echo ""
	echo "==========================="
	echo "        tsan check         "
	echo "==========================="

	if [ "${DYNAMIC_CHECK}" = "ON" ]
	then
		echo "Dynamic sanitizers";
		./test/sanitizers/tsan.sh dynamic_sanitizer "${TARGET}" "sanitizers";
	fi
	if [ "${STATIC_CHECK}" = "ON" ]
	then
		echo "Static sanitizers";
		./test/sanitizers/tsan.sh static_sanitizer "${TARGET}" "sanitizers";
	fi
fi

if [ "${OTHER_CPP}" = "ON" ]
then
	echo ""
	echo "==========================="
	echo "     other C++ checks      "
	echo "==========================="

	if [ "${STATIC_CHECK}" = "ON" ]
	then
		echo "Static linking";
		./test/other_cpp/check.sh static "${TARGET}" "other_cpp";
	fi

	if [ "${DYNAMIC_CHECK}" = "ON" ]
	then
		echo "Dynamic linking";
		./test/other_cpp/check.sh dynamic "${TARGET}" "other_cpp";
	fi
fi

echo "";
echo "==========================="
echo "";
echo "info.sh ended successfully"
echo "";