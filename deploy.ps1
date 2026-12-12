# Build the Secopsys OHIF viewer and deploy it to Cloud Run service "onlys".
#
# - Builds from this repo (Dockerfile.secopsys.production, config
#   platform/app/public/config/secopsys-google-prod.js).
# - Refuses a working tree with uncommitted changes, so every deployed image
#   matches a commit. The image is tagged with that commit and with "latest".
# - gcloud runs under the 'secopsys' named configuration, scoped to this
#   process, without changing the machine-wide gcloud settings.
param()
$ErrorActionPreference = 'Stop'

$GcloudBin = "C:\Users\azaru\source\repos\Secop\code\libs\google-cloud-sdk\bin"
$GcloudCmd = Join-Path $GcloudBin "gcloud.cmd"
$Repo      = "us-east4-docker.pkg.dev/secopsys-adiel-924/cloud-run-source-deploy/ohif"
$Region    = "us-east4"

Set-Location $PSScriptRoot

# An env var rather than --configuration so it also reaches
# docker-credential-gcloud, which Docker invokes on its own during push.
$env:CLOUDSDK_ACTIVE_CONFIG_NAME = 'secopsys'
if ($env:PATH -notlike "*$GcloudBin*") { $env:PATH = "$GcloudBin;$env:PATH" }

$dirty = git status --porcelain
if ($dirty) { throw "Uncommitted changes in $PSScriptRoot; commit them before deploying:`n$dirty" }
$Commit = (git rev-parse --short=12 HEAD).Trim()
$Image  = "${Repo}:$Commit"

Write-Host "Building $Image ..."
$env:DOCKER_BUILDKIT = "1"
docker build -f Dockerfile.secopsys.production -t $Image -t "${Repo}:latest" .
if ($LASTEXITCODE -ne 0) { throw "Docker build failed" }

& $GcloudCmd auth configure-docker us-east4-docker.pkg.dev --quiet
if ($LASTEXITCODE -ne 0) { throw "gcloud auth configure-docker failed" }

docker push $Image
if ($LASTEXITCODE -ne 0) { throw "Docker push failed" }
docker push "${Repo}:latest"
if ($LASTEXITCODE -ne 0) { throw "Docker push (latest) failed" }

& $GcloudCmd run deploy onlys `
    --image $Image `
    --region $Region `
    --platform managed `
    --allow-unauthenticated
if ($LASTEXITCODE -ne 0) { throw "Cloud Run deployment failed" }

Write-Host "Deployed $Image to onlys"
