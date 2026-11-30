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




# archive now
____pwd="$PWD"
cd "$PROJECT_DIRECTORY_TMP"
for ____item in \
"${PACKAGE_NAME}_${VERSION}_linux_all.tar.xz" \
"${PACKAGE_NAME}_${VERSION}_linux_all.tar.gz" \
"${PACKAGE_NAME}_${VERSION}_freebsd_all.tar.xz" \
"${PACKAGE_NAME}_${VERSION}_freebsd_all.tar.gz" \
"${PACKAGE_NAME}_${VERSION}_windows_all.zip" \
; do
	1>&2 printf -- "%s" "\
I: Archiving '${____item}'...
"
	case "$____item" in
	*".tar.xz")
		tar -cvJf "${PROJECT_DIRECTORY_PKG}/${____item}" *
		;;
	*".tar.gz")
		tar -cvzf "${PROJECT_DIRECTORY_PKG}/${____item}" *
		;;
	*".zip")
		zip -9 -r "${PROJECT_DIRECTORY_PKG}/${____item}" .
		;;
	*)
		;;
	esac

	if [ $? -ne 0 ]; then
		cd "$____pwd"
		1>&2 printf -- "%s" "\
E: Failed To Archive: './pkg/${____item}'
E: Unable to Proceed.
E: Bailing Out...

"

		return 1
	fi
done
cd "$____pwd"




# report status
return 0
