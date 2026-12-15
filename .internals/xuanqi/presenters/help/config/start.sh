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




# execute
case "${3:-}" in
XUANQI_COLOR_MODE)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_COLOR_MODE/start.sh"
	return $?
	;;
XUANQI_DIRECTORY_BLUEPRINT)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_DIRECTORY_BLUEPRINT/start.sh"
	return $?
	;;
XUANQI_DIRECTORY_PROJECT)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_DIRECTORY_PROJECT/start.sh"
	return $?
	;;
XUANQI_DIRECTORY_PWD)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_DIRECTORY_PWD/start.sh"
	return $?
	;;
XUANQI_DIRECTORY_ROOT)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_DIRECTORY_ROOT/start.sh"
	return $?
	;;
XUANQI_DIRECTORY_WORKSPACE)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_DIRECTORY_WORKSPACE/start.sh"
	return $?
	;;
XUANQI_LANG)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_LANG/start.sh"
	return $?
	;;
XUANQI_LICENSE)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_LICENSE/start.sh"
	return $?
	;;
XUANQI_MAX_RECURSION)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_MAX_RECURSION/start.sh"
	return $?
	;;
XUANQI_OUTPUT_DIRECTORY)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_OUTPUT_DIRECTORY/start.sh"
	return $?
	;;
XUANQI_OUTPUT_FILENAME)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_OUTPUT_FILENAME/start.sh"
	return $?
	;;
XUANQI_OUTPUT_FILEPATH)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_OUTPUT_FILEPATH/start.sh"
	return $?
	;;
XUANQI_OUTPUT_PATH)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_OUTPUT_PATH/start.sh"
	return $?
	;;
XUANQI_OUTPUT_STDERR)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_OUTPUT_STDERR/start.sh"
	return $?
	;;
XUANQI_OUTPUT_STDOUT)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_OUTPUT_STDOUT/start.sh"
	return $?
	;;
XUANQI_OUTPUT_WORKSPACE)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_OUTPUT_WORKSPACE/start.sh"
	return $?
	;;
XUANQI_PARALLEL)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_PARALLEL/start.sh"
	return $?
	;;
XUANQI_RUN_WAIT_TIME)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_RUN_WAIT_TIME/start.sh"
	return $?
	;;
XUANQI_VERSION)
	. "${XUANQI_DIRECTORY_ROOT}/presenters/help/config/XUANQI_VERSION/start.sh"
	return $?
	;;
*)
	XUANQI_interactors_libraries_os_print_info "\
$({
	## trademark header
	XUANQI_interactors_responses_trademarks_get_header \
		"$XUANQI_VERSION" \
		"$XUANQI_LICENSE"
})
$({
	## content by language
	case "$XUANQI_LANG" in
	*)
		# default to 'en'
		XUANQI_interactors_libraries_encodings_text_read_file_with_license_header \
			"${XUANQI_DIRECTORY_ROOT}/entities/i18n/help/config/en.txt"
		;;
	esac
})
" "$XUANQI_COLOR_MODE"
	;;
esac




# report status
return 0
