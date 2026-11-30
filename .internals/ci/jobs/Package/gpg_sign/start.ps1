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




if ($____can_gpg -eq $true) {
	## signing artifacts
	foreach ($____item in (
		Get-ChildItem -LiteralPath ${env:PROJECT_DIRECTORY_PKG}
	)) {
		### gpg-sign artifact item
		$null = Write-Host @"
I: GPG-Signing '${____item}'...
"@
		$null = gpg --armor `
			--local-user ${env:GPG_ID} `
			--detach-sign $____item.FullName
		if ($LASTEXITCODE -ne 0) {
			$null = Write-Host @"
E: Execution Failed.
E: Failed To GPG Sign: '${____item}'
E: Unable to Proceed.
E: Bailing Out...

"@
			$global:LASTEXITCODE = 1
			return
		}
	}


	## export public key
	### !!! IMPORTANT !!!
	###	* DO NOT '--armor' it. Verify cannot work on armored keyring.
	$null = Write-Host @"
I: Exporting GPG Public Key to '${env:PROJECT_DIRECTORY_PKG}\public-key.gpg'...
"@
	gpg --output "${env:PROJECT_DIRECTORY_PKG}\public-key.gpg" `
		--export ${env:GPG_ID}
	if ($LASTEXITCODE -ne 0) {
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
