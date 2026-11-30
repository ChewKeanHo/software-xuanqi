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
#	`XUANQI_interactors_libraries_numbers_is_positive` is to validate a
#	given input is a legit number in positive region including ZERO (0).
#	Only the following numeric patterns are accepted:
#		* [NUMBER]...
#		* +[NUMBER]...
#		* +[ZERO]
#		* [ZERO]
#		* -[ZERO]
#
#	[NUMBER] can be represented in the following formats:
#		* Octal (base-8): 0[0...0][0-7]...
#		* Hexadecimal (base-16): 0[xX][0...0][0123456789aAbBcCdDeEfF]...
#		* Decimal (base-10): [0-9]...
#			* NOTE: Leading-zero (010) forms are octal, not decimal.
#		* NOTE: Only minus-signed ZERO literals (e.g. -0, -00, -0x0) are
#			accepted and interpreted as 0. Any other negative value
#			is rejected.
#
#	This function only validates whole number.
# Parameters:
#	(1) Input		REQUIRED.
#				A given input data for validation.
# Outputs:
#	(1) Exit Code		For inline operation uses.
# Exit Codes:
#	'0' means ok; error or mismatched otherwise.
#	'0'
#		*	means ok.
#	'2'
#		*	means the given input is empty.
#	'1'
#		*	means the given input is not a positive number.
XUANQI_interactors_libraries_numbers_is_positive() {
	#____input="$1"


	# execute
	____runtime_input="${1:-}"
	case "$____runtime_input" in
	"")
		# empty input
		unset ____runtime_input
		printf -- "%s" 2
		return 2
		;;
	-*)
		____runtime_input="${____runtime_input#?}"

		case "$____runtime_input" in
		"")
			;;
		0)
			;;
		0[xX]*)
			____runtime_input="${____runtime_input#??}"
			;;
		0*)
			____runtime_input="${____runtime_input#?}"
			;;
		*)
			;;
		esac

		case "$____runtime_input" in
		""|*[!0]*)
			### error - bare '-' sign
			### only positive number
			unset ____runtime_input
			printf -- "%s" 1
			return 1
			;;
		*)
			### only minus-signed ZERO is a ZERO byte (-0 == 0)
			;;
		esac
		;;
	+*)
		____runtime_input="${____runtime_input#?}"
		;;
	*)
		;;
	esac

	case "$____runtime_input" in
	"")
		## error - just '[+-]' syntax
		unset ____runtime_input
		printf -- "%s" 1
		return 1
		;;
	0)
		## 0
		;;
	0[xX]*)
		## seek hexadecimal
		____runtime_input="${____runtime_input#??}"
		case "$____runtime_input" in
		"")
			### error - just '0[xX]' syntax
			unset ____runtime_input
			printf -- "%s" 1
			return 1
			;;
		*[!0]*)
			case "$____runtime_input" in
			*[!0123456789aAbBcCdDeEfF]*)
				### error - contains invalid characters
				unset ____runtime_input
				printf -- "%s" 1
				return 1
				;;
			*)
				;;
			esac
			;;
		*)
			### 0x00...00
			;;
		esac
		;;
	0*)
		## seek octal
		____runtime_input="${____runtime_input#?}"
		case "$____runtime_input" in
		"")
			### 0
			;;
		*[!0]*)
			case "$____runtime_input" in
			*[!01234567]*)
				### error - contains invalid characters
				unset ____runtime_input
				printf -- "%s" 1
				return 1
				;;
			*)
				;;
			esac
			;;
		*)
			### 00..00
			;;
		esac
		;;
	*)
		## seek decimal
		case "$____runtime_input" in
		*[!0123456789]*)
			### error - contains invalid characters
			unset ____runtime_input
			printf -- "%s" 1
			return 1
			;;
		*)
			;;
		esac
		;;
	esac
	unset ____runtime_input


	# report status
	printf -- "%s" 0
	return 0
}




# report import status
return 0
