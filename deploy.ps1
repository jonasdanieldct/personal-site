# Upload the site to S3 and invalidate CloudFront.
# Usage:  .\deploy.ps1 [-Profile <aws-profile>]
# Reads bucket and distribution IDs from the CloudFormation stack outputs.
param(
    [string]$Profile = "default",
    [string]$Stack = "personal-site",
    [string]$Region = "us-east-1"
)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

function Out-Stack($key) {
    aws cloudformation describe-stacks --stack-name $Stack --region $Region --profile $Profile `
        --query "Stacks[0].Outputs[?OutputKey=='$key'].OutputValue" --output text
}
$bucket = Out-Stack "BucketName"
$distId = Out-Stack "DistributionId"
if (-not $bucket -or -not $distId) { throw "Could not read stack outputs from $Stack" }

# Only the public site files; never README, .git, infra or this script.
$files = @(
    @{ Name = "index.html"; Type = "text/html; charset=utf-8" },
    @{ Name = "styles.css"; Type = "text/css; charset=utf-8" },
    @{ Name = "script.js";  Type = "application/javascript; charset=utf-8" }
)
foreach ($f in $files) {
    aws s3 cp $f.Name "s3://$bucket/$($f.Name)" --content-type $f.Type `
        --cache-control "public, max-age=300" --profile $Profile --region $Region
    if ($LASTEXITCODE -ne 0) { throw "Upload failed: $($f.Name)" }
}
if (Test-Path "images" -PathType Container) {
    aws s3 sync images "s3://$bucket/images" --cache-control "public, max-age=86400" --profile $Profile --region $Region
}
if (Test-Path "resume.pdf") {
    aws s3 cp resume.pdf "s3://$bucket/resume.pdf" --content-type application/pdf `
        --cache-control "public, max-age=300" --profile $Profile --region $Region
}

aws cloudfront create-invalidation --distribution-id $distId --paths "/*" --profile $Profile | Out-Null
Write-Host "Deployed to s3://$bucket and invalidated $distId"
