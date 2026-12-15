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
# Permission to use, copy, modify, and/or distribute this software for any
# purpose with or without fee is hereby granted.
#
# THE SOFTWARE IS PROVIDED “AS IS” AND THE AUTHOR DISCLAIMS ALL WARRANTIES WITH
# REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY
# AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT,
# INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM
# LOSS OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR
# OTHER TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR
# PERFORMANCE OF THIS SOFTWARE.




# locate XUANQI_DIRECTORY.
# This is already set by the scanner Start.sh.ps1 script. Hence, no additional
# work is required.
#
# If it is unset, this means the script is operating using invalid method to
# initialize so it **MUST** be failed at all time.
if [ "$XUANQI_DIRECTORY" = "" ]; then
	1>&2 printf -- "%s" "\
E: '\$XUANQI_DIRECTORY' => ?!?!  <- Dev!!!

"
	return 1
elif [ "${XUANQI_DIRECTORY%"init.sh"}" = "$XUANQI_DIRECTORY" ]; then
	1>&2 printf -- "%s" "\
E: '\$XUANQI_DIRECTORY' => ?!?!  <- Dev!!!

"
	return 1
elif [ ! -f "$XUANQI_DIRECTORY" ]; then
	1>&2 printf -- "%s" "\
E: '\$XUANQI_DIRECTORY' => ?!?!  <- Dev!!!

"
	return 1
fi




# locate the XUANQI_DIRECTORY_ROOT App directory
XUANQI_DIRECTORY_ROOT="${XUANQI_DIRECTORY%"/init.sh"}"
XUANQI_DIRECTORY_ROOT="${XUANQI_DIRECTORY_ROOT%"/presenters"}"




# import libraries
if [ ! -f "${XUANQI_DIRECTORY_ROOT}/interactors/libraries/runtimes/load_modules.sh" ]; then
	1>&2 printf -- "%s" "\
E: 'runtimes/load_modules' => ?!?!  <- Dev!!!

"
	return 1
fi


. "${XUANQI_DIRECTORY_ROOT}/interactors/libraries/runtimes/load_modules.sh"
command -v XUANQI_interactors_libraries_runtimes_load_modules \
	> /dev/null \
	2> /dev/null
if [ $? -ne 0 ]; then
	1>&2 printf -- "%s" "\
E: 'XUANQI_interactors_libraries_runtimes_load_modules' => ?!?!  <- Dev!!!

"
	return 1
fi


for _target in \
"${XUANQI_DIRECTORY_ROOT}/entities" \
"${XUANQI_DIRECTORY_ROOT}/views" \
"${XUANQI_DIRECTORY_ROOT}/interactors" \
; do
	if [ ! -e "$_target" ]; then
		continue
	fi

	1>&2 XUANQI_interactors_libraries_runtimes_load_modules "$_target"
	if [ $? -ne 0 ]; then
		1>&2 printf -- "%s" "\
E: └── '${_target}' => ?!?! <- Dev!!!
"
		unset _target
		return 1
	fi
done
unset _target




# save XUANQI_DIRECTORY_PWD current directory
XUANQI_DIRECTORY_PWD="$PWD"




# locate XUANQI_DIRECTORY_PROJECT directory
XUANQI_DIRECTORY_PROJECT="$XUANQI_DIRECTORY_PWD"
while true; do
	if [ "$XUANQI_DIRECTORY_PROJECT" = "" ] ||
	[ "$XUANQI_DIRECTORY_PROJECT" = "/" ]; then
		1>&2 printf -- "%s" "\
'\$XUANQI_DIRECTORY_PROJECT' => ?!?!  <- Dev!!!

"
		return 1
	elif [ -e "${XUANQI_DIRECTORY_PROJECT}/.git" ]; then
		break
	fi


	XUANQI_DIRECTORY_PROJECT="${XUANQI_DIRECTORY_PROJECT%/*}"
done




# locate XUANQI_DIRECTORY_BLUEPRINT directory
XUANQI_DIRECTORY_BLUEPRINT="\
${XUANQI_DIRECTORY_BLUEPRINT:-"${XUANQI_DIRECTORY_ROOT%/*}/blueprints"}\
"
XUANQI_DIRECTORY_BLUEPRINT="${XUANQI_DIRECTORY_BLUEPRINT%/}"




# locate XUANQI_DIRECTORY_WORKSPACE directory
XUANQI_DIRECTORY_WORKSPACE="\
${XUANQI_DIRECTORY_WORKSPACE:-"${XUANQI_DIRECTORY_BLUEPRINT}/workspaces"}\
"
XUANQI_DIRECTORY_WORKSPACE="${XUANQI_DIRECTORY_WORKSPACE%/}"




# save important variables before parsing configurations
__xuanqi_lang="${XUANQI_LANG:-}"
__xuanqi_color="${XUANQI_COLOR_MODE:-}"
__xuanqi_max_recursion="${XUANQI_MAX_RECURSION:-}"
__xuanqi_run_wait_time="${XUANQI_RUN_WAIT_TIME:-}"
__xuanqi_parallel="${XUANQI_PARALLEL:-}"




# parse all configurations
1>&2 XUANQI_interactors_libraries_encodings_conf_read \
	"${XUANQI_DIRECTORY_BLUEPRINT}/configs" \
	"\
XUANQI_DIRECTORY
XUANQI_DIRECTORY_BLUEPRINT
XUANQI_DIRECTORY_PROJECT
XUANQI_DIRECTORY_PWD
XUANQI_DIRECTORY_ROOT
XUANQI_DIRECTORY_WORKSPACE
XUANQI_LICENSE
XUANQI_OUTPUT_DIRECTORY
XUANQI_OUTPUT_FILENAME
XUANQI_OUTPUT_FILEPATH
XUANQI_OUTPUT_PATH
XUANQI_OUTPUT_STDERR
XUANQI_OUTPUT_STDOUT
XUANQI_OUTPUT_WORKSPACE
XUANQI_VERSION
__xuanqi_lang
__xuanqi_color
__xuanqi_max_recursion
__xuanqi_run_wait_time
__xuanqi_parallel
" \
	"10"
if [ $? -ne 0 ]; then
	1>&2 printf -- "%s" "\
E: └── => !!!
"
	unset __xuanqi_parallel \
		__xuanqi_run_wait_time \
		__xuanqi_max_recursion \
		__xuanqi_color \
		__xuanqi_lang
	return 1
fi




# load important variables after parsing configurations
if [ ! "$__xuanqi_lang" = "" ]; then
	XUANQI_LANG="$__xuanqi_lang"
fi
unset __xuanqi_lang


if [ ! "$__xuanqi_color" = "" ]; then
	XUANQI_COLOR_MODE="$__xuanqi_color"
fi
unset __xuanqi_color

if [ ! "$__xuanqi_max_recursion" = "" ]; then
	XUANQI_MAX_RECURSION="$__xuanqi_max_recursion"
fi
unset __xuanqi_max_recursion

if [ ! "$__xuanqi_run_wait_time" = "" ]; then
	XUANQI_RUN_WAIT_TIME="$__xuanqi_run_wait_time"
fi
unset __xuanqi_run_wait_time

if [ ! "$__xuanqi_parallel" = "" ]; then
	XUANQI_PARALLEL="$__xuanqi_parallel"
fi
unset __xuanqi_parallel




# configure console colors
case "${XUANQI_COLOR_MODE:-}" in
"")
	## invalid or unassigned
	XUANQI_COLOR_MODE="$( \
		XUANQI_interactors_libraries_os_read_terminal_color_mode \
	)"
	;;
*)
	XUANQI_interactors_libraries_numbers_is_positive \
		"${XUANQI_COLOR_MODE:-}" \
		> /dev/null \
		2> /dev/null
	if [ $? -ne 0 ]; then
		XUANQI_interactors_libraries_os_print_error "\
\$XUANQI_COLOR_MODE ('${XUANQI_COLOR_MODE:-}') => ???
" "$XUANQI_COLOR_MODE"
		return 1
	fi

	if [ "${XUANQI_COLOR_MODE:-}" -le 0 ]; then
		XUANQI_interactors_libraries_os_print_error "\
\$XUANQI_COLOR_MODE ('${XUANQI_COLOR_MODE:-}') => ???
" "$XUANQI_COLOR_MODE"
		return 1
	fi
	;;
esac




# configure i18n language
case "${XUANQI_LANG:-}" in
"")
	XUANQI_LANG="$(XUANQI_interactors_libraries_os_read_lang)"
	;;
*)
	XUANQI_LANG="$( \
		XUANQI_interactors_libraries_os_format_lang "${XUANQI_LANG:-}" \
	)"
	;;
esac




# congfigure max recursion
case "${XUANQI_MAX_RECURSION:-}" in
"")
	XUANQI_MAX_RECURSION=100
	;;
*)
	XUANQI_interactors_libraries_numbers_is_positive \
		"${XUANQI_MAX_RECURSION:-}" \
		> /dev/null \
		2> /dev/null
	if [ $? -ne 0 ]; then
		XUANQI_interactors_libraries_os_print_error "\
\$XUANQI_MAX_RECURSION ('${XUANQI_MAX_RECURSION:-}') => ???
" "$XUANQI_COLOR_MODE"
		return 1
	fi

	if [ "${XUANQI_MAX_RECURSION:-}" -le 0 ]; then
		XUANQI_interactors_libraries_os_print_error "\
\$XUANQI_MAX_RECURSION ('${XUANQI_MAX_RECURSION:-}') => ???
" "$XUANQI_COLOR_MODE"
		return 1
	fi
	;;
esac




# congfigure run wait time
case "${XUANQI_RUN_WAIT_TIME:-}" in
"")
	XUANQI_RUN_WAIT_TIME=2400
	;;
*)
	XUANQI_interactors_libraries_numbers_is_positive \
		"${XUANQI_RUN_WAIT_TIME:-}" \
		> /dev/null \
		2> /dev/null
	if [ $? -ne 0 ]; then
		XUANQI_interactors_libraries_os_print_error "\
\$XUANQI_RUN_WAIT_TIME ('${XUANQI_RUN_WAIT_TIME:-}') => ???
" "$XUANQI_COLOR_MODE"
		return 1
	fi

	if [ "${XUANQI_RUN_WAIT_TIME:-}" -le 0 ]; then
		XUANQI_interactors_libraries_os_print_error "\
\$XUANQI_RUN_WAIT_TIME ('${XUANQI_RUN_WAIT_TIME:-}') => ???
" "$XUANQI_COLOR_MODE"
		return 1
	fi
	;;
esac




# congfigure parallelism limit
case "${XUANQI_PARALLEL:-}" in
"")
	## TODO later: develop an interactors function that source the host CPU
	## count instead of hardcoded to 1
	XUANQI_PARALLEL=1
	;;
*)
	XUANQI_interactors_libraries_numbers_is_positive \
		"${XUANQI_PARALLEL:-}" \
		> /dev/null \
		2> /dev/null
	if [ $? -ne 0 ]; then
		XUANQI_interactors_libraries_os_print_error "\
\$XUANQI_PARALLEL ('${XUANQI_PARALLEL:-}') => ???
" "$XUANQI_COLOR_MODE"
		return 1
	fi

	if [ "${XUANQI_PARALLEL:-}" -le 0 ]; then
		XUANQI_interactors_libraries_os_print_error "\
\$XUANQI_PARALLEL ('${XUANQI_PARALLEL:-}') => ???
" "$XUANQI_COLOR_MODE"
		return 1
	fi
	;;
esac




# configure app metadata
XUANQI_LICENSE="$(XUANQI_interactors_responses_trademarks_get_license)"
XUANQI_VERSION="$(XUANQI_interactors_responses_trademarks_get_version)"




# execute by first parameter
case "${1:-}" in
-h|help|Help|HELP)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/start.sh"
	return $?
	;;
license)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/license/start.sh"
	return $?
	;;
run)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/run/start.sh"
	return $?
	;;
version)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/version/start.sh"
	return $?
	;;
*)
	XUANQI_interactors_libraries_os_print_error "\
'${1:-}' => ???
" "$XUANQI_COLOR_MODE"
	return 1
	;;
esac
