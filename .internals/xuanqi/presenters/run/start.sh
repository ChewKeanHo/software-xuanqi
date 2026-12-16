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




# check $XUANQI_DIRECTORY_JOBS validity
if [ "${XUANQI_DIRECTORY_BLUEPRINT:-}" = "" ]; then
	XUANQI_interactors_libraries_os_print_error "\
\$XUANQI_DIRECTORY_BLUEPRINT => ???
" "$XUANQI_COLOR_MODE"
	return 1
fi




# check [JOB] validity
if [ "${2:-}" = "" ]; then
	XUANQI_interactors_libraries_os_print_error "\
[JOB] => ???
" "$XUANQI_COLOR_MODE"
	return 1
fi
XUANQI_RUNTIME_JOB="${2:-}"




# test job path
if [ ! -d "${XUANQI_DIRECTORY_BLUEPRINT}/routers/${XUANQI_RUNTIME_JOB}" ]; then
	XUANQI_interactors_libraries_os_print_error "\
${XUANQI_DIRECTORY_BLUEPRINT}/routers/${XUANQI_RUNTIME_JOB} => ???
" "$XUANQI_COLOR_MODE"
	return 1
fi




# test known required paths
for _path in \
"${XUANQI_DIRECTORY_BLUEPRINT}/scripts/start_up/index.ps1" \
"${XUANQI_DIRECTORY_BLUEPRINT}/scripts/start_up/index.sh" \
"${XUANQI_DIRECTORY_BLUEPRINT}/scripts/clean_up/index.ps1" \
"${XUANQI_DIRECTORY_BLUEPRINT}/scripts/clean_up/index.sh" \
; do
	if [ ! -f "$_path" ]; then
		XUANQI_interactors_libraries_os_print_error "\
${_path} => ???
" "$XUANQI_COLOR_MODE"
	unset _path
	return 1
	fi
done




# setup graceful shutdown
_xuanqi_graceful_shutdown() {
	#___signal_name="$1"
	#___signal_code="$2"


	## execute
	### ignore further signals since shutdown is already on-going
	trap '' HUP INT TERM

	### announce before any potentially slow step
	1>&2 printf -- "\r"
	XUANQI_interactors_libraries_os_print_error "\
↓↓↓ ('${1:-}')...
" "$XUANQI_COLOR_MODE"

	### signal and wait for any existing pids to end
	if [ ! "$_xuanqi_pids" = "" ]; then
		kill $_xuanqi_pids > /dev/null 2> /dev/null
		wait $_xuanqi_pids > /dev/null 2> /dev/null
	fi

	### clean up variables
	unset _count_total \
		_cases_running \
		_cases_pending \
		_cases_error \
		_cases_done \
		_channel \
		_countdown \
		_xuanqi_pids \
		_is_completed \
		_cases_list
	unset -f __scan_router


	## report status
	return "${2:-1}"
}
trap '_xuanqi_graceful_shutdown HUP 129; return $?' HUP
trap '_xuanqi_graceful_shutdown INT 130; return $?' INT
trap '_xuanqi_graceful_shutdown TERM 143; return $?' TERM




# setup workspace directory
case "$XUANQI_DIRECTORY_WORKSPACE" in
""|"/")
	XUANQI_interactors_libraries_os_print_error "\
\$XUANQI_DIRECTORY_WORKSPACE ('${XUANQI_DIRECTORY_WORKSPACE}') => !!!
" "$XUANQI_COLOR_MODE"
	return 1
	;;
*)
	rm -rf "$XUANQI_DIRECTORY_WORKSPACE" > /dev/null 2> /dev/null
	sync "${XUANQI_DIRECTORY_WORKSPACE%/*}" > /dev/null 2> /dev/null
	mkdir -p "$XUANQI_DIRECTORY_WORKSPACE" > /dev/null 2> /dev/null
	if [ ! -d "$XUANQI_DIRECTORY_WORKSPACE" ]; then
		XUANQI_interactors_libraries_os_print_error "\
${XUANQI_DIRECTORY_WORKSPACE} => !!!
" "$XUANQI_COLOR_MODE"
		return 1
	fi
	;;
esac




# execute start up
. "${XUANQI_DIRECTORY_BLUEPRINT}/scripts/start_up/index.sh"
if [ $? -ne 0 ]; then
	XUANQI_interactors_libraries_os_print_error "\
${XUANQI_DIRECTORY_BLUEPRINT}/scripts/start_up/index.sh => !!!
" "$XUANQI_COLOR_MODE"
	return 1
fi




# scan path
__scan_routers() {
	#___path="$1"
	#___recursive_depth="$2"


	# execute
	for ___runtime_item in "${1:-}/"*; do
		if [ ! -e "$___runtime_item" ]; then
			## unmatched glob (empty directory) or broken node
			continue
		fi

		## reject common patterns
		case "${___runtime_item##*/}" in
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
		if [ -d "$___runtime_item" ]; then
			if [ "${2:-}" -le 0 ]; then
				### arrived at limited level
				continue
			fi

			__scan_routers "$___runtime_item" "$(( ${2:-} - 1 ))"
			case $? in
			0)
				### good - do nothing
				;;
			*)
				unset ___runtime_item
				return 1
				;;
			esac
			continue
		elif [ ! -f "$___runtime_item" ]; then
			### not a file
			continue
		fi

		## it is a file
		case "${___runtime_item##*/}" in
		"index.sh")
			;;
		*)
			### not a relevant shell script
			continue
			;;
		esac

		## ensure the file is readable
		if [ ! -r "$___runtime_item" ]; then
			XUANQI_interactors_libraries_os_print_error "\
${___runtime_item}
	└── => !!!
" "$XUANQI_COLOR_MODE"
			unset ___runtime_item
			return 1
		fi

		## all good - output now
		printf -- "%s\n" "$___runtime_item"
	done
	unset ___runtime_item


	# report status
	return 0
}


_cases_list="$( \
	__scan_routers \
		"${XUANQI_DIRECTORY_BLUEPRINT}/routers/${XUANQI_RUNTIME_JOB}" \
		"$XUANQI_MAX_RECURSION" \
)"
_process=$?
unset -f __scan_routers
if [ "$_process" -ne 0 ]; then
	XUANQI_interactors_libraries_os_print_error "\
${XUANQI_DIRECTORY_BLUEPRINT}/routers/${XUANQI_RUNTIME_JOB} => !!!
" "$XUANQI_COLOR_MODE"

	unset _process _cases_list
	return 1
fi
unset _process
_cases_list="${_cases_list%"
"}"




# exit early if nothing to be monitored
if [ "$_cases_list" = "" ]; then
	unset _cases_list


	## output progress status
	XUANQI_interactors_libraries_os_print_info "\
--------------------------
*: 0|0|0 (${XUANQI_RUN_WAIT_TIME}s)
X: 0
O: 0
--------------------------
" "$XUANQI_COLOR_MODE"


	# execute clean up
	. "${XUANQI_DIRECTORY_BLUEPRINT}/scripts/clean_up/index.sh"
	if [ $? -ne 0 ]; then
		XUANQI_interactors_libraries_os_print_error "\
${XUANQI_DIRECTORY_BLUEPRINT}/scripts/clean_up/index.sh => !!!
" "$XUANQI_COLOR_MODE"
		return 1
	fi


	# report status
	XUANQI_interactors_libraries_os_print_success "\
=)
" "$XUANQI_COLOR_MODE"
	return 0
fi




# execute routers list
_xuanqi_pids=""
_countdown="$XUANQI_RUN_WAIT_TIME"
_channel="$XUANQI_PARALLEL"
while [ "$_countdown" -gt 0 ]; do
	## reset sentinel and scan again
	_count_total=0
	_cases_pending=0
	_cases_running=0
	_cases_error=0
	_cases_done=0


	## scan cases list
	while IFS="" read -r ___runtime_item || [ -n "$___runtime_item" ]; do
		## process output metadata
		### !!! IMPORTANT !!!
		### This setup all sync-related directories and dependencies. A
		### router is visible to the monitor from the first scan onward
		### so no blind window between fork marker creation.
		XUANQI_OUTPUT_PATH="${___runtime_item#"${XUANQI_DIRECTORY_BLUEPRINT}/routers/"}"
		XUANQI_OUTPUT_PATH="${XUANQI_OUTPUT_PATH%"/index.sh"}"
		XUANQI_OUTPUT_FILEPATH="${XUANQI_DIRECTORY_PROJECT%/}/${XUANQI_OUTPUT_PATH}"
		XUANQI_OUTPUT_FILENAME="${XUANQI_OUTPUT_FILEPATH##*/}"
		XUANQI_OUTPUT_DIRECTORY="${XUANQI_OUTPUT_FILEPATH%/*}"
		XUANQI_OUTPUT_WORKSPACE="${XUANQI_DIRECTORY_WORKSPACE}/${XUANQI_OUTPUT_PATH}"
		XUANQI_OUTPUT_STDOUT="${XUANQI_OUTPUT_WORKSPACE}/STDOUT.log"
		XUANQI_OUTPUT_STDERR="${XUANQI_OUTPUT_WORKSPACE}/STDERR.log"


		## check current status
		_count_total="$(( $_count_total + 1 ))"
		if [ -d "${XUANQI_OUTPUT_WORKSPACE}/xuanqi-sync-running" ]; then
			## running
			if [ -d "${XUANQI_OUTPUT_WORKSPACE}/xuanqi-sync-done" ]; then
				rm -rf -- "${XUANQI_OUTPUT_WORKSPACE}/xuanqi-sync-running" \
					> /dev/null \
					2> /dev/null
				sync "$XUANQI_OUTPUT_WORKSPACE" \
					> /dev/null \
					2> /dev/null
				_channel="$(( $_channel + 1 ))"
				_cases_done="$(( $_cases_done + 1 ))"
			elif [ -d "${XUANQI_OUTPUT_WORKSPACE}/xuanqi-sync-error" ]; then
				rm -rf -- "${XUANQI_OUTPUT_WORKSPACE}/xuanqi-sync-running" \
					> /dev/null \
					2> /dev/null
				sync "$XUANQI_OUTPUT_WORKSPACE" \
					> /dev/null \
					2> /dev/null
				_channel="$(( $_channel + 1 ))"
				_cases_error="$(( $_cases_error + 1 ))"
			else
				_cases_running="$(( $_cases_running + 1 ))"
			fi
		elif [ -d "${XUANQI_OUTPUT_WORKSPACE}/xuanqi-sync-done" ]; then
			## done
			_cases_done="$(( $_cases_done + 1 ))"
		elif [ -d "${XUANQI_OUTPUT_WORKSPACE}/xuanqi-sync-error" ]; then
			## error
			_cases_error="$(( $_cases_error + 1 ))"
		elif [ "$_channel" -gt 0 ]; then
			## waiting for execution
			_cases_running="$(( $_cases_running + 1 ))"
			_channel="$(( $_channel - 1 ))"

			### setup workspace
			mkdir -p "${XUANQI_OUTPUT_WORKSPACE}"
			mkdir -p "${XUANQI_OUTPUT_WORKSPACE}/xuanqi-sync-running"
			if [ ! -d "${XUANQI_OUTPUT_WORKSPACE}/xuanqi-sync-running" ]; then
				XUANQI_interactors_libraries_os_print_error "\
${XUANQI_OUTPUT_WORKSPACE}/xuanqi-sync-running
	└── => !!!
" "$XUANQI_COLOR_MODE"

				if [ ! "$_xuanqi_pids" = "" ]; then
					kill $_xuanqi_pids > /dev/null 2> /dev/null
					wait $_xuanqi_pids > /dev/null 2> /dev/null
				fi

				unset ___runtime_item _cases_list _xuanqi_pids
				return 1
			fi

			### !!! IMPORTANT !!!
			### POSIX Shell does not have a parallelism sync
			### mechanism. Fortunately, 'mkdir' is atomic.
			### Therefore, we workaround it using 'mkdir -p'
			### directory as sync signal.
			({
				### a router may end via all kinds of method
				### (e.g. 'return' or 'exit'). Trap works better
				### here.
				___xuanqi_sync_workspace="$XUANQI_OUTPUT_WORKSPACE"
				trap 'exit 129' HUP
				trap 'exit 130' INT
				trap 'exit 143' TERM
				trap '___xuanqi_exit_code=$?
if [ "$___xuanqi_exit_code" -eq 0 ]; then
	mkdir -p -- "${___xuanqi_sync_workspace}/xuanqi-sync-done"
else
	mkdir -p -- "${___xuanqi_sync_workspace}/xuanqi-sync-error"
fi
sync "$___xuanqi_sync_workspace" > /dev/null 2> /dev/null
exit "$___xuanqi_exit_code"' EXIT


				. "$___runtime_item" \
					> "$XUANQI_OUTPUT_STDOUT" \
					2> "$XUANQI_OUTPUT_STDERR"
				exit $?
			}) &

			_xuanqi_pids="${_xuanqi_pids} $!"
		else
			## no available channel for execution - skip
			_cases_pending="$(( $_cases_pending + 1 ))"
		fi
	done<<EOF
${_cases_list}
EOF


	## output progress status
	XUANQI_interactors_libraries_os_print_info "\
--------------------------
*: ${_cases_running}|${_cases_pending}|${_count_total} (${_countdown}s)
X: ${_cases_error}
O: ${_cases_done}
--------------------------
" "$XUANQI_COLOR_MODE"


	## reduce cooldown timer
	_countdown=$(( $_countdown - 1 ))


	## handles currently running state
	if [ "$_cases_running" = "" ] ||
	[ "$_cases_running" -gt 0 ] ||
	[ "$_cases_pending" = "" ] ||
	[ "$_cases_pending" -gt 0 ] ||
	[ "$_count_total" = "" ] ||
	[ "$_count_total" -le 0 ]; then
		sleep 1
		continue
	fi


	## verdict for completion
	if [ "$(( $_cases_error + $_cases_done - $_count_total ))" -ne 0 ] ||
	[ "$_cases_error" -gt 0 ]; then
		### completed but with error
		unset _count_total \
			_cases_running \
			_cases_pending \
			_cases_error \
			_cases_done \
			_channel \
			_countdown \
			_xuanqi_pids
		return 1
	elif [ "$_cases_error" -eq 0 ] &&
	[ "$_cases_done" -eq "$_count_total" ]; then
		### completed with no error
		_is_completed=true

		if [ ! "$_xuanqi_pids" = "" ]; then
			wait $_xuanqi_pids > /dev/null 2>&1
		fi

		unset _count_total \
			_cases_running \
			_cases_pending \
			_cases_error \
			_cases_done \
			_channel \
			_countdown \
			_xuanqi_pids
		break
	else
		### fallback - implementation error
		unset _count_total \
			_cases_running \
			_cases_pending \
			_cases_error \
			_cases_done \
			_channel \
			_countdown \
			_xuanqi_pids
		return 1
	fi
done


if [ ! "$_is_completed" = "true" ]; then
	# hit timeout
	if [ ! "$_xuanqi_pids" = "" ]; then
		kill $_xuanqi_pids > /dev/null 2> /dev/null
		wait $_xuanqi_pids > /dev/null 2> /dev/null
	fi

	XUANQI_interactors_libraries_os_print_error "\
\${XUANQI_RUN_WAIT_TIME} (${XUANQI_RUN_WAIT_TIME}) => !!!
" "$XUANQI_COLOR_MODE"

	unset _is_completed _xuanqi_pids _cases_list
	return 1
fi
unset _is_completed _xuanqi_pids _cases_list




# execute clean up
. "${XUANQI_DIRECTORY_BLUEPRINT}/scripts/clean_up/index.sh"
if [ $? -ne 0 ]; then
	XUANQI_interactors_libraries_os_print_error "\
${XUANQI_DIRECTORY_BLUEPRINT}/scripts/clean_up/index.sh => !!!
" "$XUANQI_COLOR_MODE"
	return 1
fi




# report status
XUANQI_interactors_libraries_os_print_success "\
=)
" "$XUANQI_COLOR_MODE"
return 0
