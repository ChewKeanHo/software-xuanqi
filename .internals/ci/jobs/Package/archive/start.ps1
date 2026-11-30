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
$____pwd = Get-Location
$null = Set-Location ${env:PROJECT_DIRECTORY_TMP}
foreach ($____item in @(
	"${env:PACKAGE_NAME}_${env:VERSION}_linux_all.tar.xz",
	"${env:PACKAGE_NAME}_${env:VERSION}_linux_all.tar.gz",
	"${env:PACKAGE_NAME}_${env:VERSION}_freebsd_all.tar.xz",
	"${env:PACKAGE_NAME}_${env:VERSION}_freebsd_all.tar.gz",
	"${env:PACKAGE_NAME}_${env:VERSION}_windows_all.zip"
)) {
	$null = Write-Host @"
I: Archiving '${____item}'...
"@

	## equivalent of the shell's '*' glob (hidden nodes are excluded)
	$____pkg_entries = @(
		Get-ChildItem -LiteralPath ${env:PROJECT_DIRECTORY_TMP} -Name
	)

	switch -Wildcard -CaseSensitive ($____item) {
	"*.tar.xz" {
		tar -cvJf `
			(Join-Path ${env:PROJECT_DIRECTORY_PKG} $____item) `
			@____pkg_entries `
			| Out-Host
		if ($LASTEXITCODE -ne 0) {
			$null = Write-Host @"
E: Failed To Archive: '${env:PROJECT_DIRECTORY_PKG}\${____item}'
E: Unable to Proceed.
E: Bailing Out...

"@
			$global:LASTEXITCODE = 1
			return
		}
	} "*.tar.gz" {
		tar -cvzf `
			(Join-Path ${env:PROJECT_DIRECTORY_PKG} $____item) `
			@____pkg_entries `
			| Out-Host
		if ($LASTEXITCODE -ne 0) {
			$null = Write-Host @"
E: Failed To Archive: '${env:PROJECT_DIRECTORY_PKG}\${____item}'
E: Unable to Proceed.
E: Bailing Out...

"@
			$global:LASTEXITCODE = 1
			return
		}
	} "*.zip" {
		try {
			$null = Compress-Archive `
				-Force `
				-CompressionLevel Optimal `
				-Path .\* `
				-DestinationPath (Join-Path ${env:PROJECT_DIRECTORY_PKG} $____item)
		} catch {
			$null = Write-Host @"
E: Failed To Archive: '${env:PROJECT_DIRECTORY_PKG}\${____item}'
E: Unable to Proceed.
E: Bailing Out...

"@
			$global:LASTEXITCODE = 1
			return
		}
	}}
}
$null = Set-Location $____pwd




# report status
$global:LASTEXITCODE = 0
return
