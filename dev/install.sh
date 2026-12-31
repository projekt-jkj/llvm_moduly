#!/bin/bash

set -ue

FROM="$(pwd)/install";
TO="$(pwd)/dist";

components=();

for a in "$@"
do
	case ${a} in
		-from=*)
			FROM="${a#*=}";
			;;
		-to=*)
			TO="${a#*=}";
			;;
		-target=*)
			TARGET="${a#*=}";
			;;
		*)
			components+=("${a}");
	esac
done

mkdir -p "${TO}";

install()
{
	cp -R "-t${TO}" "$1"/*;
}

if [ "${#components[@]}" = 0 ]
then
	# install all components of the target (if set)

	if [ -v TARGET ]
	then
		pattern="${FROM}/*.${TARGET}";
	else
		pattern="${FROM}/*";
	fi

	shopt -s nullglob;
	for c in ${pattern}
	do
		install "${c}";
	done
	shopt -u nullglob;
else
	# install all specified components

	for c in "${components[@]}"
	do
		if [ -v TARGET ]
		then
			install "${FROM}/${c}.${TARGET}";
		else
			install "${FROM}/${c}";
		fi
	done
fi