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




while IFS="" read -r ____line || [ -n "$____line" ]; do
	if [ "$____line" = "" ]; then
		continue
	fi

	## packing goodies
1>&2 printf -- "%s" "\
I: Packing '${____line%%"|::|"*}' to '${____line##*"|::|"}' ...
"
	cp -r "${____line%%"|::|"*}" "${____line##*"|::|"}"
	if [ $? -ne 0 ]; then
		1>&2 printf -- "%s" "\
E: Execution Failed.
E: Unable to Proceed.
E: Bailing Out...

"
		return 1
	fi
done<<EOF
${PROJECT_DIRECTORY_INTERNAL}/xuanqi|::|${PROJECT_DIRECTORY_SRC%/*}
${PROJECT_DIRECTORY_INTERNAL}/xuanqi|::|${PROJECT_DIRECTORY_LIB%/*}
${PROJECT_DIRECTORY_INTERNAL}/xuanqi|::|${PROJECT_DIRECTORY_TMP}
${PROJECT_DIRECTORY_ROOT}/.github/workflows/git-push.yml|::|${PROJECT_DIRECTORY_TMP}/github-ci.yml
${PROJECT_DIRECTORY_ROOT}/.gitlab/ci.yml|::|${PROJECT_DIRECTORY_TMP}/gitlab-ci.yml
${PROJECT_DIRECTORY_INTERNAL}/xuanqi/entities/i18n/help|::|${PROJECT_DIRECTORY_DOC}
${PROJECT_DIRECTORY_INTERNAL}/xuanqi/Start.sh.ps1|::|${PROJECT_DIRECTORY_BIN}/chewkeanho-xuanqi
${PROJECT_DIRECTORY_INTERNAL}/xuanqi/Start.sh.ps1|::|${PROJECT_DIRECTORY_BIN}/chewkeanho-xuanqi.ps1
EOF




# organize payloads properly
	1>&2 printf -- "%s" "\
I: Re-Organizing '${PROJECT_DIRECTORY_TMP}/xuanqi'...
"
mkdir -p "${PROJECT_DIRECTORY_TMP}/internals"
if [ $? -ne 0 ]; then
	1>&2 printf -- "%s" "\
E: Execution Failed.
E: Unable to Proceed.
E: Bailing Out...

"
	return 1
fi


mv "${PROJECT_DIRECTORY_TMP}/xuanqi" "${PROJECT_DIRECTORY_TMP}/internals/."
if [ $? -ne 0 ]; then
	1>&2 printf -- "%s" "\
E: Execution Failed.
E: Unable to Proceed.
E: Bailing Out...

"
	return 1
fi


mkdir -p "${PROJECT_DIRECTORY_TMP}/internals/ci"
if [ $? -ne 0 ]; then
	1>&2 printf -- "%s" "\
E: Execution Failed.
E: Unable to Proceed.
E: Bailing Out...

"
	return 1
fi




# report status
return 0
