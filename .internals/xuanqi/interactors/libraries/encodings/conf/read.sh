#!/bin/sh
# Copyright 2026 The (Holloway) Chew, Kean Ho's XuanQi Project Team (https://doi.org/10.5281/zenodo.24331455)
#
# The above unified aliases have one or more actual legal entities listed
# outside of this document: (1) 'CREATORS.txt' or 'AUTHORS.txt'; and
# (2) 'CONTRIBUTORS.txt'. They are located usually placed next to this document
# in their respective project repository. Please refer to them for compiling the
# complete list accordingly.
#
#
# Zero-Clause BSD
# ===============
#
# Permission to use, copy, modify, and/or distribute this software for
# any purpose with or without fee is hereby granted.
#
# THE SOFTWARE IS PROVIDED “AS IS” AND THE AUTHOR DISCLAIMS ALL
# WARRANTIES WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES
# OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE
# FOR ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY
# DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN
# AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT
# OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.




# Description:
#	`XUANQI_interactors_libraries_encodings_conf_read` is to parse a given
#	configuration file or directory path into the current runtime for
#	extending environment variables in execution. This function will
#	judiciously reject the following cases:
#		(1) Incompatible file extension (e.g. not '.conf').
#		(2) Filename containing '_test[.ext]' test script suffix. The
#			'[.ext]' is optional so directory with '_test' suffix
#			is also affected.
#		(3) Filename containing '.' hidden file prefix.
#		(4) Filename containing '~' prefix, `.tmp` suffix, or '.temp'
#			suffix indicating a temporary file directory.
#		(5) Variable name begins with number (0-9).
#		(6) Variable name has lowercase 'a-z'.
#		(7) Variable name is not ASCII 'A-Z' and Underscore '_' only.
#		(8) Dangling entry (no closer) at the end-of-file (EOF).
#		(9) Variable name is one of the restricted list entry.
#
#	This function **ALWAYS** overwrite the existing variables including
#	among the '.conf' files themselves where the last one survives. Hence,
#	perform variable backups and restorations before calling this function.
#
#	The .conf file format is as follows:
#			# comment
#			[KEY_NAME_1] = """
#			[VALUE LINE 1]
#			[VALUE LINE 2]
#			...
#			"""
#
#			[KEY_NAME_2] = """
#			[VALUE LINE 1]
#			[VALUE LINE 2]
#			...
#			"""
#
#			...
#	*	Comment indicator is '#' and anything after are discarded except
#		when it is part of value.
#	*	The delimiter for opener is ' = """' (space included).
#	*	The delimiter for closer is '"""'.
#	*	A correct key name is uppercase ASCII 'A-Z', underscore
#		separator ('_'), and not begin with number ('0-9'). Example:
#			'LONG_NAME_HERE_1'
#	*	Value is the next line after a valid opener.
#	*	Multi-lines value is supported.
#	*	Any invalid character outside a valid entry is ignored.
#
#	A restricted list in a multi-line string format is accepted for
#	restricting one or more environment variables from being overwritten.
#	They are **STRICTLY** rejected as invalid. Only the following variables
#	are built-in for security measures:
#		* IFS (shell)
#		* UID (shell)
#		* EUID (shell)
#		* LD_PRELOAD (shell)
#		* BASH_ENV (shell)
#		* ENV (shell)
#		* PROMPT_COMMAND (shell)
#		* PATH (shell)
#		* HOME (shell)
#		* XDG_CONFIG_HOME (shell)
#		* XDG_DATA_HOME (shell)
#		* DOTNET_STARTUP_HOOKS (powershell)
#		* PSMODULEPATH (powershell)
#
#	When the given path is a directory, this function can scan it both
#	recursively and non-recursively with safety level.
#
#	This function's guarantees hold under the caller's default shell option
#	state. Callers running 'set -e', 'set -f', or non-default globbing
#	options are out of scope.
# Parameters:
#	(1) Path			REQUIRED.
#					The path to read from. It can be a file
#					or directory.
#	(2) Restricted List		OPTIONAL.
#					Restricted variable list. Only variable
#					name is suffice.
#
#					One variable per line. Each line is
#					separated by newline ('\n').
#	(3) Recursive Depth		OPTIONAL.
#					The depth of recursive levels below the
#					given path. in base-10 number data type.
#
#					Set '0' to disable recursiveness or '10'
#					for 10-levels deep.
#
#					Default is '10'.
# Outputs:
#	(1) Parsed Variables		The variables are implicitly parsed.
#	(2) Error Conf Path		The conf filepath containing an error.
#					Empty when successful.
# Exit Codes:
#	'0'
#		*	means ok.
#	'1'
#		*	means the given path is empty.
#	'2'
#		*	means the given path or the conf itself is invalid
#			(e.g. not a file or a directory).
#		*	means the given recursive depth is invalid (e.g. not a
#			valid whole number).
#	'3'
#		*	means there are errors in parsing execution.
XUANQI_interactors_libraries_encodings_conf_read() {
	#____path="$1"
	#____restricted_list="$2"
	#____recursive_depth="$3"


	# validate inputs
	if [ "${1:-}" = "" ]; then
		return 1
	fi

	____runtime_parse_target="${1:-}"
	if [ -L "${1:-}" ]; then
		## resolve symbolic link
		____runtime_parse_target="$( \
			readlink -f "${1:-}" 2> /dev/null \
		)" || {
			unset ____runtime_parse_target
			return 2
		}
	fi

	if [ ! -d "$____runtime_parse_target" ] &&
	[ ! -f "$____runtime_parse_target" ]; then
		# not a file or directory
		unset ____runtime_parse_target
		return 2
	fi

	while [ ! "$____runtime_parse_target" = "" ]; do
		case "${____runtime_parse_target##"${____runtime_parse_target%?}"}" in
		"/")
			____runtime_parse_target="${____runtime_parse_target%"/"}"
			continue
			;;
		*)
			break
			;;
		esac
	done

	if [ "$____runtime_parse_target" = "" ]; then
		# '/' or drive root input - refuse to scan the filesystem root
		unset ____runtime_parse_target
		return 2
	fi

	case "${3:-}" in
	"")
		# unspecified - use default
		;;
	*[!0-9]*|0[0-9]*)
		# not a whole number
		unset ____runtime_parse_target
		return 2
		;;
	*)
		# whole number value
		;;
	esac


	# execute
	____runtime_scan_directory=true
	if [ -f "$____runtime_parse_target" ]; then
		____runtime_scan_directory=false
	fi

	for ____runtime_parse_item in "${____runtime_parse_target}/"*; do
		if [ "$____runtime_scan_directory" = "false" ]; then
			## single-file mode: the glob above cannot match, so
			## strip the literal '/*' suffix to recover the path.
			____runtime_parse_item="${____runtime_parse_item%"/*"}"
		elif [ ! -e "$____runtime_parse_item" ]; then
			## unmatched glob (empty directory) or broken node
			continue
		fi

		## resolve symbolic link
		if [ -L "$____runtime_parse_item" ]; then
			____runtime_parse_item="$( \
				readlink -f "$____runtime_parse_item" \
					2> /dev/null \
			)" || continue
		fi

		## reject common patterns
		case "${____runtime_parse_item##*/}" in
		"."*)
			### do not import hidden node
			continue
			;;
		*"_test"|*"_test."*)
			### do not import test node
			continue
			;;
		"~"*|*".tmp"|*".temp")
			### do not import temporary node
			continue
			;;
		*)
			### accepted
			;;
		esac

		## it is a directory
		if [ -d "$____runtime_parse_item" ]; then
			if [ "${3:-10}" -le 0 ]; then
				### arrived at limited level
				continue
			fi

			XUANQI_interactors_libraries_encodings_conf_read \
				"$____runtime_parse_item" \
				"${2:-}" \
				"$(( ${3:-10} - 1 ))"
			case $? in
			0)
				### good - do nothing
				;;
			*)
				unset ____runtime_scan_directory \
					____runtime_parse_item \
					____runtime_parse_target
				return 3
				;;
			esac
			continue
		elif [ ! -f "$____runtime_parse_item" ]; then
			### not a file
			continue
		fi

		## it is a file
		case "$____runtime_parse_item" in
		*".conf")
			;;
		*)
			### not a conf file
			continue
			;;
		esac

		## ensure the file is readable
		if [ ! -r "$____runtime_parse_item" ]; then
			printf -- "%s\n" "$____runtime_parse_item"
			unset ____runtime_scan_directory \
				____runtime_parse_item \
				____runtime_parse_target
			return 3
		fi

		## all good - import now
		____runtime_parse_state="opener"
		____runtime_parsed_key=""
		____runtime_parsed_value=""
		while IFS="" read -r ____line || [ -n "$____line" ]; do
			## clean CR if any
			____cr="$(printf -- "\r")"
			____line="${____line%"$____cr"}"
			unset ____cr

			case "$____runtime_parse_state" in
			opener)
				case "${____line%%"#"*}" in
				"")
					### comment - do nothing
					;;
				*' = """')
					### opener
					____runtime_parse_state="content"
					____runtime_parsed_key="${____line%%" = "*}"

					case "$____runtime_parsed_key" in
					""|\
					[0123456789]*|\
					*[!ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_]*)
						### error - invalid name
						printf -- "%s\n" "$____runtime_parse_item"
						unset ____line \
							____runtime_parse_state \
							____runtime_parsed_key \
							____runtime_parsed_value \
							____runtime_scan_directory \
							____runtime_parse_item \
							____runtime_parse_target
						return 3
						;;
					IFS|\
					UID|\
					EUID|\
					LD_PRELOAD|\
					BASH_ENV|\
					ENV|\
					PROMPT_COMMAND|\
					PATH|\
					HOME|\
					XDG_CONFIG_HOME|\
					XDG_DATA_HOME|\
					DOTNET_STARTUP_HOOKS|\
					PSMODULEPATH)
						### error - restricted variable
						printf -- "%s\n" "$____runtime_parse_item"
						unset ____line \
							____runtime_parse_state \
							____runtime_parsed_key \
							____runtime_parsed_value \
							____runtime_scan_directory \
							____runtime_parse_item \
							____runtime_parse_target
						return 3
						;;
					*)
						### good case - do nothing
						;;
					esac

					case "${2:-}" in
					"")
						### no restriction - do nothing
						;;
					*"$____runtime_parsed_key"*)
						### error - restricted variable
						printf -- "%s\n" "$____runtime_parse_item"
						unset ____line \
							____runtime_parse_state \
							____runtime_parsed_key \
							____runtime_parsed_value \
							____runtime_scan_directory \
							____runtime_parse_item \
							____runtime_parse_target
						return 3
						;;
					*)
						### good case - do nothing
						;;
					esac
					;;
				*)
					### do nothing
					;;
				esac
				;;
			content)
				case "$____line" in
				'"""')
					### closer
					### clean up value (additional newline)
					____runtime_parsed_value="${____runtime_parsed_value%"
"}"

					### export the environment variable
					### using 'command' prefix to prevent
					### a failed export aborting a shell
					### runtime via special-builtin rules.
					command export "$____runtime_parsed_key"="$____runtime_parsed_value"
					if [ $? -ne 0 ]; then
						printf -- "%s\n" "$____runtime_parse_item"
						unset ____line \
							____runtime_parse_state \
							____runtime_parsed_key \
							____runtime_parsed_value \
							____runtime_scan_directory \
							____runtime_parse_item \
							____runtime_parse_target
						return 3
					fi

					### all good - set to opener again for
					### chained values
					____runtime_parse_state="opener"
					____runtime_parsed_key=""
					____runtime_parsed_value=""
					;;
				*)
					____runtime_parsed_value="\
${____runtime_parsed_value}${____line}
"
					;;
				esac
				;;
			*)
				;;
			esac
		done < "$____runtime_parse_item"

		## error - dangling entry
		case "$____runtime_parse_state" in
		content)
			printf -- "%s\n" "$____runtime_parse_item"
			unset ____line \
				____runtime_parse_state \
				____runtime_parsed_key \
				____runtime_parsed_value \
				____runtime_scan_directory \
				____runtime_parse_item \
				____runtime_parse_target
			return 3
			;;
		*)
			unset ____line \
				____runtime_parse_state \
				____runtime_parsed_key \
				____runtime_parsed_value
			;;
		esac
	done
	unset ____runtime_scan_directory \
		____runtime_parse_item \
		____runtime_parse_target


	# report status
	return 0
}




# report import status
return 0
