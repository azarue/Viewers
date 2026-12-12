# Build the Secopsys OHIF viewer and deploy it to Cloud Run service "onlys".
#
# - Builds in Cloud Build (cloudbuild.secopsys.yaml) from this repo,
#   Dockerfile.secopsys.production and config
#   platform/app/public/config/secopsys-google-prod.js. The webpack build
#   needs more memory than a typical local Docker VM has.
# - Refuses a working tree with uncommitted changes, so every deployed image
#   matches a commit. The image is tagged with that commit and with "latest".
# - gcloud runs under the 'secopsys' named configuration without changing
#   the machine-wide gcloud settings.
param()
$ErrorActionPreference = 'Stop'

$GcloudCmd = "C:\Users\azaru\source\repos\Secop\code\libs\google-cloud-sdk\bin\gcloud.cmd"
$Project   = "secopsys-adiel-924"
$Repo      = "us-east4-docker.pkg.dev/$Project/cloud-run-source-deploy/ohif"
$Region    = "us-east4"

Set-Location $PSScriptRoot

$dirty = git status --porcelain
if ($dirty) { throw "Uncommitted changes in $PSScriptRoot; commit them before deploying:`n$dirty" }
$Commit = (git rev-parse --short=12 HEAD).Trim()
$Image  = "${Repo}:$Commit"

Write-Host "Building $Image in Cloud Build ..."
& $GcloudCmd --configuration=secopsys builds submit . `
    --project $Project `
    --config cloudbuild.secopsys.yaml `
    --substitutions "_TAG=$Commit"
if ($LASTEXITCODE -ne 0) { throw "Cloud Build failed" }

& $GcloudCmd --configuration=secopsys run deploy onlys `
    --project $Project `
    --image $Image `
    --region $Region `
    --platform managed `
    --allow-unauthenticated
if ($LASTEXITCODE -ne 0) { throw "Cloud Run deployment failed" }

Write-Host "Deployed $Image to onlys"
