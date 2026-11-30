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
#	`XUANQI_interactors_libraries_os_format_lang` is to format a given
#	language code to a compilant format.
#
#	This function always return in '[ISO639-SET1/2]{-[ISO15924-CODE]}'
#	format. When the ISO15924-CODE is made available, the dash '-' prefix
#	is chosen instead of the underscore. The decision is mainly for
#	complying to the complete locale standardization format:
#		'[ISO639-SET1/2]{-[ISO15924-CODE]}{_[ISO3166-1-A2]}'
#
#	Since this function is always about the language code, the optional
#	'{_[ISO3166-1-A2]}' is always stripped.
# Parameters:
#	(1) Language ID		The input language ID to format.
# Outputs:
#	(1) Language ID		The formatted language ID in
#				'[ISO639-SET1/2]{-[ISO15924-CODE]}' format.
# Exit Codes:
#	'0' means ok; error or mismatched otherwise.
#	'0'
#		* means ok.
XUANQI_interactors_libraries_os_format_lang() {
	#____language_id="$1"


	# execute
	## process language by pattern - strip country
	____runtime_lang="${1:-}"
	case "$____runtime_lang" in
	"")
		## e.g. ''
		____runtime_lang="en"
		;;
	[a-zA-Z][a-zA-Z]_[a-zA-Z][a-zA-Z][a-zA-Z][a-zA-Z]_[a-zA-Z][a-zA-Z]|\
	*_*_*)
		## e.g. 'zh_Hans_MY'
		____runtime_lang="${____runtime_lang%_*}"
		____runtime_lang="${____runtime_lang%_*}-${____runtime_lang#*_}"
		;;
	[a-zA-Z][a-zA-Z]-[a-zA-Z][a-zA-Z][a-zA-Z][a-zA-Z]_[a-zA-Z][a-zA-Z]|\
	*-*_*)
		## e.g. 'zh-Hans_MY'
		____runtime_lang="${____runtime_lang%_*}"
		;;
	[a-zA-Z][a-zA-Z]_[a-zA-Z][a-zA-Z]|\
	*_[A-Z][A-Z])
		## e.g. 'zh_MY'
		____runtime_lang="${____runtime_lang%_*}"
		;;
	[a-zA-Z][a-zA-Z]_[a-zA-Z][a-zA-Z][a-zA-Z][a-zA-Z]|\
	*_*)
		## e.g. 'zh_Hans'
		____runtime_lang="${____runtime_lang%_*}-${____runtime_lang#*_}"
		;;
	[a-zA-Z][a-zA-Z]-[a-zA-Z][a-zA-Z][a-zA-Z][a-zA-Z]-[a-zA-Z][a-zA-Z]|\
	*-*-*)
		## e.g. 'zh-Hans-MY'
		____runtime_lang="${____runtime_lang%-*}"
		;;
	[a-zA-Z][a-zA-Z]-[a-zA-Z][a-zA-Z]|\
	*-[A-Z][A-Z])
		## e.g. 'zh-MY'
		____runtime_lang="${____runtime_lang%-*}"
		;;
	*-*)
		## e.g. 'zh-Hans'
		;;
	C|POSIX)
		## e.g. 'C', 'POSIX'
		____runtime_lang="en"
		;;
	[a-zA-Z][a-zA-Z])
		## e.g. 'zh'
		;;
	*)
		## random string
		____runtime_lang="en"
		;;
	esac

	printf -- "%s"  "$____runtime_lang"
	unset ____runtime_lang


	# report status
	return 0
}




# report import status
return 0
