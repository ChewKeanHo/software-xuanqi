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




# make sure we are at the right location
if [ ! -d ".internals/xuanqi" ]; then
	1>&2 printf -- "%s" "\
E: Are You in the Repository's Root Directory?
"
	return 1
fi
PROJECT_DIRECTORY_ROOT="$PWD"
PROJECT_DIRECTORY_INTERNAL="${PROJECT_DIRECTORY_ROOT}/.internals"
PROJECT_DIRECTORY_BIN="${PROJECT_DIRECTORY_ROOT}/bin"
PROJECT_DIRECTORY_DOC="${PROJECT_DIRECTORY_ROOT}/share/doc/chewkeanho/software/xuanqi"
PROJECT_DIRECTORY_SRC="${PROJECT_DIRECTORY_ROOT}/src/chewkeanho/software/xuanqi"
PROJECT_DIRECTORY_LIB="${PROJECT_DIRECTORY_ROOT}/lib/chewkeanho/software/xuanqi"
PROJECT_DIRECTORY_TMP="${PROJECT_DIRECTORY_ROOT}/.local/tmp/xuanqi"
PROJECT_DIRECTORY_PKG="${PROJECT_DIRECTORY_ROOT}/pkg"




# all good - begin mission
PACKAGE_NAME="chewkeanho_xuanqi"
GPG_ID="49B7878749107ED9C456267ACFD3316C29873FB5"
VERSION="$(${PROJECT_DIRECTORY_ROOT}/.internals/xuanqi/Start.sh.ps1 version)"
VERSION="${VERSION%"
"}"




. "${AUTOMATON_DIRECTORY_JOBS}/Package/check_dependencies/start.sh"
if [ $? -ne 0 ]; then
	return 1
fi




. "${AUTOMATON_DIRECTORY_JOBS}/Package/check_gpg/start.sh"
if [ $? -ne 0 ]; then
	return 1
fi




. "${AUTOMATON_DIRECTORY_JOBS}/Package/clean_up/start.sh"
if [ $? -ne 0 ]; then
	return 1
fi




. "${AUTOMATON_DIRECTORY_JOBS}/Package/assemble_package/start.sh"
if [ $? -ne 0 ]; then
	return 1
fi




. "${AUTOMATON_DIRECTORY_JOBS}/Package/assemble_documentation/start.sh"
if [ $? -ne 0 ]; then
	return 1
fi




. "${AUTOMATON_DIRECTORY_JOBS}/Package/archive/start.sh"
if [ $? -ne 0 ]; then
	return 1
fi




. "${AUTOMATON_DIRECTORY_JOBS}/Package/gpg_sign/start.sh"
if [ $? -ne 0 ]; then
	return 1
fi




# report status
1>&2 printf -- "%s" "\
S: Package Successful!
"
return 0
