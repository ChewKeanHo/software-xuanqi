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




foreach ($____item in $(
	@(
		(Join-Path ${env:PROJECT_DIRECTORY_INTERNAL} "xuanqi"),
		(Split-Path -Parent ${env:PROJECT_DIRECTORY_SRC})
	), @(
		(Join-Path ${env:PROJECT_DIRECTORY_INTERNAL} "xuanqi"),
		(Split-Path -Parent ${env:PROJECT_DIRECTORY_LIB})
	), @(
		(Join-Path ${env:PROJECT_DIRECTORY_INTERNAL} "xuanqi"),
		${env:PROJECT_DIRECTORY_TMP}
	), @(
		(Join-Path ${env:PROJECT_DIRECTORY_INTERNAL} "xuanqi\entities\i18n\help"),
		${env:PROJECT_DIRECTORY_DOC}
	), @(
		(Join-Path ${env:PROJECT_DIRECTORY_INTERNAL} "xuanqi\Start.sh.ps1"),
		(Join-Path ${env:PROJECT_DIRECTORY_BIN} "chewkeanho-xuanqi")
	), @(
		(Join-Path ${env:PROJECT_DIRECTORY_INTERNAL} "xuanqi\Start.sh.ps1"),
		(Join-Path ${env:PROJECT_DIRECTORY_BIN} "chewkeanho-xuanqi.ps1")
	)
)) {
	## packing goodies
	try {
		$null = Write-Host @"
I: Packing '$($____item[0])' to '$($____item[1])'...
"@

		$null = Copy-Item -LiteralPath $____item[0] `
				-Destination $____item[1] `
				-Recurse `
				-Force `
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




# organize payloads properly
$null = Write-Host @"
I: Re-Organizing '${env:PROJECT_DIRECTORY_TMP}\xuanqi'...
"@
try {
	$null = New-Item `
		-ItemType Directory `
		-Force `
		-Path "${env:PROJECT_DIRECTORY_TMP}\internals" `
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


try {
	$null = Move-Item -LiteralPath "${env:PROJECT_DIRECTORY_TMP}\xuanqi" `
		-Destination "${env:PROJECT_DIRECTORY_TMP}\internals\." `
		-Force `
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


try {
	$null = New-Item `
		-ItemType Directory `
		-Force `
		-Path "${env:PROJECT_DIRECTORY_TMP}\internals\ci" `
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




# report status
$global:LASTEXITCODE = 0
return
