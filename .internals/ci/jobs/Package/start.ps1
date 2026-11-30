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
if (-not (Test-Path -PathType Container -LiteralPath ".internals\xuanqi")) {
	$null = Write-Host @"
E: Are You in the Repository's Root Directory?
"@
	$global:LASTEXITCODE = 1
	return
}


${env:PROJECT_DIRECTORY_ROOT} = Get-Location
${env:PROJECT_DIRECTORY_INTERNAL} = "${env:PROJECT_DIRECTORY_ROOT}\.internals"
${env:PROJECT_DIRECTORY_BIN} = "${env:PROJECT_DIRECTORY_ROOT}\bin"
${env:PROJECT_DIRECTORY_DOC} = "${env:PROJECT_DIRECTORY_ROOT}\share\doc\chewkeanho\software\xuanqi"
${env:PROJECT_DIRECTORY_SRC} = "${env:PROJECT_DIRECTORY_ROOT}\src\chewkeanho\software\xuanqi"
${env:PROJECT_DIRECTORY_LIB} = "${env:PROJECT_DIRECTORY_ROOT}\lib\chewkeanho\software\xuanqi"
${env:PROJECT_DIRECTORY_TMP} = "${env:PROJECT_DIRECTORY_ROOT}\.local\tmp\xuanqi"
${env:PROJECT_DIRECTORY_PKG} = "${env:PROJECT_DIRECTORY_ROOT}\pkg"




# all good - begin mission
${env:PACKAGE_NAME} = "chewkeanho_xuanqi"
${env:GPG_ID} = "49B7878749107ED9C456267ACFD3316C29873FB5"
${env:VERSION} = .\.internals\xuanqi\Start.sh.ps1 version
${env:VERSION} = ${env:VERSION} -replace '\r?\n\z', ''




$null = . "${env:AUTOMATON_DIRECTORY_JOBS}\Package\check_dependencies\start.ps1"
if ($LASTEXITCODE -ne 0) {
	return
}




$null = . "${env:AUTOMATON_DIRECTORY_JOBS}\Package\check_gpg\start.ps1"
if ($LASTEXITCODE -ne 0) {
	return
}




$null = . "${env:AUTOMATON_DIRECTORY_JOBS}\Package\clean_up\start.ps1"
if ($LASTEXITCODE -ne 0) {
	return
}




$null = . "${env:AUTOMATON_DIRECTORY_JOBS}\Package\assemble_package\start.ps1"
if ($LASTEXITCODE -ne 0) {
	return
}




$null = . "${env:AUTOMATON_DIRECTORY_JOBS}\Package\assemble_documentation\start.ps1"
if ($LASTEXITCODE -ne 0) {
	return
}




$null = . "${env:AUTOMATON_DIRECTORY_JOBS}\Package\archive\start.ps1"
if ($LASTEXITCODE -ne 0) {
	return
}




$null = . "${env:AUTOMATON_DIRECTORY_JOBS}\Package\gpg_sign\start.ps1"
if ($LASTEXITCODE -ne 0) {
	return
}




# report status
$null = Write-Host @"
S: Package Successful!
"@
$global:LASTEXITCODE = 0
return
