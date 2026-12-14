# Build the Secopsys OHIF viewer and deploy it to Cloud Run service "onlys".
#
# - Builds in Cloud Build (cloudbuild.secopsys.yaml) from this repo,
#   Dockerfile.secopsys.production and config
#   platform/app/public/config/secopsys-google-prod.js. The webpack build
#   needs more memory than a typical local Docker VM has.
# - Refuses a working tree with uncommitted or untracked files, and builds
#   `git archive` of HEAD, so only committed files reach the image. The image
#   is tagged with the full commit SHA (no "latest") and deployed by digest,
#   with the commit as a service label.
# - gcloud runs under the 'secopsys' named configuration without changing
#   the machine-wide gcloud settings.
param()
$ErrorActionPreference = 'Stop'

$GcloudCmd = "C:\Users\azaru\source\repos\Secop\code\libs\google-cloud-sdk\bin\gcloud.cmd"
$Project   = "secopsys-adiel-924"
$Repo      = "us-east4-docker.pkg.dev/$Project/cloud-run-source-deploy/ohif"
$Region    = "us-east4"
# Runtime identity of onlys: a static nginx site needs no Google API access,
# so this account has no roles (PACS #9; it used the Editor default account).
$RuntimeSA = "pacs-viewer@$Project.iam.gserviceaccount.com"
# The Cloud Build runs as pacs-build@ (reads the source, writes logs, pushes
# the image), not the project's default compute account.
$BuildSA = "projects/$Project/serviceAccounts/pacs-build@$Project.iam.gserviceaccount.com"

Set-Location $PSScriptRoot

$dirty = git status --porcelain
if ($LASTEXITCODE -ne 0) { throw "git status failed in $PSScriptRoot" }
if ($dirty) { throw "Uncommitted or untracked files in $PSScriptRoot; commit or remove them before deploying:`n$($dirty -join "`n")" }
$Commit = (git rev-parse HEAD).Trim()
if ($Commit -notmatch '^[0-9a-f]{40}$') { throw "Could not read the HEAD commit" }
$Image  = "${Repo}:$Commit"

$onRemote = git branch -r --contains $Commit
if (-not $onRemote) {
    Write-Warning "Commit $Commit is not on any remote branch yet. Push it after verifying this deploy."
}

# Repository bytes, not this machine's checkout line endings (core.autocrlf).
$Archive = Join-Path $env:TEMP "ohif-src-$Commit.tar.gz"
git -c core.autocrlf=false archive --format=tar.gz -o $Archive $Commit
if ($LASTEXITCODE -ne 0) { throw "git archive failed" }

Write-Host "Building $Image in Cloud Build ..."
try {
    & $GcloudCmd --configuration=secopsys builds submit $Archive `
        --project $Project `
        --service-account $BuildSA `
        --config (Join-Path $PSScriptRoot 'cloudbuild.secopsys.yaml') `
        --substitutions "_TAG=$Commit"
    if ($LASTEXITCODE -ne 0) { throw "Cloud Build failed" }
}
finally {
    Remove-Item -Path $Archive -Force -ErrorAction SilentlyContinue
}

# Deploy by digest: the service runs exactly the image just built.
$Digest = (& $GcloudCmd --configuration=secopsys artifacts docker images describe $Image --format "value(image_summary.digest)").Trim()
if ($LASTEXITCODE -ne 0 -or $Digest -notmatch '^sha256:[0-9a-f]{64}$') { throw "Could not read the digest of $Image" }
$ImageRef = "${Repo}@$Digest"

& $GcloudCmd --configuration=secopsys run deploy onlys `
    --project $Project `
    --image $ImageRef `
    --service-account $RuntimeSA `
    --update-labels "commit-sha=$Commit" `
    --region $Region `
    --platform managed `
    --allow-unauthenticated `
    --ingress internal-and-cloud-load-balancing
if ($LASTEXITCODE -ne 0) { throw "Cloud Run deployment failed" }

Write-Host "Deployed commit $Commit as $ImageRef to onlys"
