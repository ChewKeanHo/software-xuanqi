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
# `XUANQI_interactors_libraries_os_format_terminal_color_mode` is to format a
# given terminal console's color mode in bit size to a proper value.
#
# If the value is invalid, this function returns '1' (1-bit) as value.
# Parameters:
#	(1) Color Depth (number)	The input color bits for formatting.
# Outputs:
#	(1) Color Depth (number)	The formatted color bits.
# Exit Codes:
#	'0' means ok; error otherwise.
#	'0'
#		* ok.
XUANQI_interactors_libraries_os_format_terminal_color_mode() {
	#____color_depth="$1"


	# execute
	XUANQI_interactors_libraries_numbers_is_positive \
		"${1:-}" \
		> /dev/null \
		2> /dev/null
	case $? in
	0)
		printf -- "%s" "${1:-}"
		;;
	*)
		printf -- "%s" "1"
		;;
	esac


	# report status
	return 0
}




# report import status
return 0
