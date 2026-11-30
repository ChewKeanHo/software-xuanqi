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




if [ "$____can_gpg" = "true" ]; then
	## signing artifacts
	for ____item in "${PROJECT_DIRECTORY_PKG}/"*; do
		if [ ! -e "$____item" ]; then
			continue
		fi

		### gpg-sign artifact item
		1>&2 printf -- "%s" "\
I: GPG-Signing '${____item}'...
"
		gpg --armor --local-user "$GPG_ID" --detach-sign "$____item"
		if [ $? -ne 0 ]; then
			1>&2 printf -- "%s" "\
E: Execution Failed.
E: Failed To GPG Sign: '${____item}'
E: Unable to Proceed.
E: Bailing Out...

"
			return 1
		fi
	done


	## export public key
	### !!! IMPORTANT !!!
	###	* DO NOT '--armor' it. Verify cannot work on armored keyring.
	1>&2 printf -- "%s" "\
I: Exporting GPG Public Key to '${PROJECT_DIRECTORY_PKG}/public-key.gpg'...
"
	gpg --output "${PROJECT_DIRECTORY_PKG}/public-key.gpg" \
		--export "$GPG_ID"
	if [ $? -ne 0 ]; then
		1>&2 printf -- "%s" "\
E: Execution Failed.
E: Unable to Proceed.
E: Bailing Out...

"
		return 1
	fi
fi




# report status
return 0
