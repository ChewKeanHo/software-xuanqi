#!/bin/sh
# Copyright 2026 The Automaton Project Team (https://doi.org/10.5281/zenodo.23129070)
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




# package the documentation now
for ____item in \
"${PROJECT_DIRECTORY_ROOT}/AI_DECREES.md" \
"${PROJECT_DIRECTORY_ROOT}/CHANGELOG.md" \
"${PROJECT_DIRECTORY_ROOT}/CITATION.cff" \
"${PROJECT_DIRECTORY_ROOT}/CONTRIBUTORS.txt" \
"${PROJECT_DIRECTORY_ROOT}/CREATORS.txt" \
"${PROJECT_DIRECTORY_ROOT}/LICENSE.txt" \
"${PROJECT_DIRECTORY_ROOT}/README.md" \
"${PROJECT_DIRECTORY_ROOT}/REFERENCES.md" \
"${PROJECT_DIRECTORY_ROOT}/SECURITY.md" \
; do
	if [ ! -f "$____item" ]; then
		1>&2 printf -- "%s" "\
E: Missing Documentation Source: '${____item}'
E: Unable to Proceed.
E: Bailing Out...

"
		return 1
	fi

	## filter all trademark banner off downstream
1>&2 printf -- "%s" "\
I: Packing '${____item}'...
"
	while IFS="" read -r ____line || [ -n "$____line" ]; do
		if [ ! "${____line%%".internals/trademarks/banner_1200x100.svg"*}" = "$____line" ]; then
			continue
		fi

		____filename="${____item##*/}"
		____filename_only="${____filename%%.*}"
		____file_extension="${____filename#*.}"
		____item="${____item##*"$PROJECT_DIRECTORY_ROOT"}"
		____item="${____item%"/"}"

		for ____dest in \
		"${PROJECT_DIRECTORY_TMP%/}/${____item}" \
		"${PROJECT_DIRECTORY_DOC%/}/${____item}" \
		"${PROJECT_DIRECTORY_PKG%/}/${____filename_only}_${VERSION}.${____file_extension}"; do
			printf -- "%s\n" "$____line" >> "$____dest"
			if [ $? -ne 0 ]; then
			1>&2 printf -- "%s" "\
E: Failed to Package: '${PROJECT_DIRECTORY_ROOT}/${____item}'
E: Unable to Proceed.
E: Bailing Out...

"
				return 1
			fi
		done
	done < "$____item"
done




# report status
return 0
