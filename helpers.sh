# shellcheck shell=bash
# shellcheck disable=SC2016
# shellcheck disable=SC2034

mkcd()
{
	mkdir -p "$1";
	cd "$1" || exit 1;
}
mklink()
{
	ln -r -f -s "$2" "$1";
}
join()
{
	local IFS=";";
	echo "$*";
}
reset_dir()
{
	rm -rf "$1";
	mkdir -p "$1";
}
path_conversion()
{
	case "$(uname -s)" in
		MSYS*|MINGW*)
			cygpath -m "$1" ;;
		*)
			echo "$1" ;;
	esac
}

# -------------------
#    ninja helpers
# -------------------

build()
{
	ninja "-j${CORES}" "$@" >>"${LOG_FILE}";
}
build_all()
{
	ninja "-j${CORES}" >>"${LOG_FILE}";
}
build_distribution()
{
	ninja "$1-distribution"  "-j${CORES}" >>"${LOG_FILE}";
}

install()
{
	where="$1";
	shift;

	for c in "$@"
	do
		cmake --install . \
			--prefix "${where}" \
			--strip \
			--component "${c}" \
			>>"${LOG_FILE}";
	done
}
install_ninja()
{
	targets=();
	for t in "$@"
	do
		targets+=("install-${t}-stripped");
	done

	ninja "${targets[@]}" >>"${LOG_FILE}";
}

ninja_clean()
{
	if [ "${CLEAN}" = ON ]
	then
		ninja clean;
	fi
}
make_clean()
{
	if [ "${CLEAN}" = ON ]
	then
		make clean;
	fi
}

# ----------------------
#    DLL manipulation
# ----------------------

move_dll()
{
	local name="$1";
	local from="$2";
	local to="${3-${INSTALL_RUNTIME_BASE}/dll}";

	if [ "${SYSTEM}" = "win" ]
	then
		cp -u -T "${from}/${name}.dll" "${to}/${name}.dll";
	elif [ "${SYSTEM}" = "lin" ]
	then
		local original="${from}/${name}.so";
		local moved="${to}/${name}.dll";
		cp -L -u -T "${original}" "${moved}";

		rm -f "${original}"*;
		echo "INPUT ( $(realpath --relative-to="${from}" "${moved}") )" >"${original}";
	fi
}
patch_dll()
{
	if [ "${SYSTEM}" = "lin" ]
	then
		local path="$1";
		local name="$2";

		patchelf --set-soname "${name}" "${path}/${name}";
		patchelf --set-rpath '$ORIGIN' "${path}/${name}";

		dependencies="$(patchelf --print-needed "${path}/${name}")";
		for dll in ${dependencies}
		do
			echo "${dll}";
			patchelf --remove-needed "${dll}" "${path}/${name}";
		done

		shift 2;
		for dll in "$@"
		do
			patchelf --add-needed "${dll}" "${path}/${name}";
			shift;
		done
	fi
}

#shellcheck disable=SC1087
#shellcheck disable=SC2154
install_distribution()
{
	local dist="$1";
	local dist_install_path="$2";

	eval "local components=(\"\${${dist@U}[@]}\")";

	for c in "${components[@]}"
	do
		cmake --install . \
			--prefix "${dist_install_path}" \
			--strip \
			--component "${c}" \
			>>"${LOG_FILE}";
	done

	mkdir -p "${dist_install_path}/licences";
	cp -T "${LLVM_SOURCE}/LICENSE.TXT" "${dist_install_path}/licences/llvm.txt";
}

# ---------------------
#    logging helpers
# ---------------------

log_header()
{
	echo "-----------------------------------------------------"  | tee -a "${LOG_FILE}";
	echo "    [$1] $(date '+%H:%M:%S')" | tee -a "${LOG_FILE}";
	echo "-----------------------------------------------------"  | tee -a "${LOG_FILE}";
}
log_begin()
{
	echo "=== [$1] BEGIN ===" | tee -a "${LOG_FILE}";
}
log_end()
{
	echo "=== [$1] OK ===" | tee -a "${LOG_FILE}";
}
log_licence()
{
	echo "$1 licence installed.";
}