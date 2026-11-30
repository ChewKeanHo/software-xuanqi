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
foreach ($____item in @(
	"${env:PROJECT_DIRECTORY_ROOT}\AI_DECREES.md",
	"${env:PROJECT_DIRECTORY_ROOT}\CHANGELOG.md",
	"${env:PROJECT_DIRECTORY_ROOT}\CITATION.cff",
	"${env:PROJECT_DIRECTORY_ROOT}\CONTRIBUTORS.txt",
	"${env:PROJECT_DIRECTORY_ROOT}\CREATORS.txt",
	"${env:PROJECT_DIRECTORY_ROOT}\LICENSE.txt",
	"${env:PROJECT_DIRECTORY_ROOT}\README.md",
	"${env:PROJECT_DIRECTORY_ROOT}\REFERENCES.md",
	"${env:PROJECT_DIRECTORY_ROOT}\SECURITY.md"
)) {
	if (-not (Test-Path -PathType Leaf -LiteralPath $____item)) {
		$null = Write-Host @"
E: Missing Documentation Source: '${____item}'
E: Unable to Proceed.
E: Bailing Out...

"@
		$global:LASTEXITCODE = 1
		return
	}


	## filter all trademark banner off downstream
	$null = Write-Host @"
I: Packing '${____item}'...
"@
	foreach ($____line in Get-Content -Path $____item) {
		if ($____line.Contains(".internals/trademarks/banner_1200x100.svg")) {
			continue
		}

		$____filename = Split-Path -Leaf $____item
		$____filename_only = $____filename.Split('.')[0]
		$____file_extension = $____filename.Split('.')[1]
		$____item = $____item -replace "^$([regex]::Escape(${env:PROJECT_DIRECTORY_ROOT}))\\?", ""

		foreach ($____dest in @(
			"${env:PROJECT_DIRECTORY_TMP}\${____item}",
			"${env:PROJECT_DIRECTORY_DOC}\${____item}",
			"${env:PROJECT_DIRECTORY_PKG}\${____filename_only}_${env:VERSION}.${____file_extension}"
		)) {
			try {
				$null = Add-Content `
					-NoNewLine `
					-Path $____dest `
					-Value "${____line}`n"
			} catch {
				$null = Write-Host @"
E: Failed to Package: '${env:PROJECT_DIRECTORY_ROOT}\${____item}'
E: Unable to Proceed.
E: Bailing Out...

"@
				$global:LASTEXITCODE = 1
				return
			}
		}
	}
}




# report status
$global:LASTEXITCODE = 0
return
