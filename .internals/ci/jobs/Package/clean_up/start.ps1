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




foreach ($____item in @(
	${env:PROJECT_DIRECTORY_BIN},
	${env:PROJECT_DIRECTORY_DOC},
	${env:PROJECT_DIRECTORY_SRC},
	${env:PROJECT_DIRECTORY_LIB},
	${env:PROJECT_DIRECTORY_TMP},
	${env:PROJECT_DIRECTORY_PKG}
)) {
	$null = Write-Host @"
I: Purging '${____item}' now...
"@
	$null = Remove-Item `
		-Recurse `
		-Force `
		-LiteralPath $____item `
		-ErrorAction SilentlyContinue


	$null = Write-Host @"
I: Re-Creating '${____item}' now...
"@
	try {
		$null = New-Item `
			-ItemType Directory `
			-Force `
			-Path $____item `
			-ErrorAction Stop
	} catch {
		$null = Write-Host @"
E: Execution Failed.
E: Unable to Proceed.
E: Bailing Out...

"@
		$global:LASTEXITCODE = 1
		return
	}
}




# report status
$global:LASTEXITCODE = 0
return
