$ErrorActionPreference = "Stop"

$Repo = "itzdanti/spotificated"
$Name = "spotificated"
$Dir  = if ($args.Count -ge 1) { $args[0] } else { $Name }

function Say($m) { Write-Host "`n=> $m" }

function Need($c) {
  if (-not (Get-Command $c -ErrorAction SilentlyContinue)) {
    Write-Host "$c missing"; exit 1
  }
}
Need git
Need gh

gh auth status *> $null
if ($LASTEXITCODE -ne 0) { gh auth login }

Say "forking"
$me = gh api user --jq .login
gh repo view "$me/$Name" *> $null
if ($LASTEXITCODE -eq 0) {
  Write-Host "fork exists"
} else {
  gh repo fork $Repo --clone=false
}

Say "cloning"
if (Test-Path $Dir) { Remove-Item -Recurse -Force $Dir }
gh repo clone "$me/$Name" $Dir
Set-Location $Dir
git remote add upstream "https://github.com/$Repo.git" 2>$null

Say "vercel"
if (-not (Test-Path "vercel.json")) {
  '{
  "version": 2,
  "public": true
}' | Set-Content -Encoding utf8 "vercel.json"
}
if (Get-Command vercel -ErrorAction SilentlyContinue) {
  vercel --prod --yes
} else {
  Write-Host "vercel cli not found - run: npm i -g vercel && vercel --prod"
}

Say "render"
Write-Host "push to GitHub, then:"
Write-Host "  render.com -> New Static Site -> $Repo"
Write-Host "  build: (leave empty)"
Write-Host "  publish: ."
Write-Host "  or use: render services create --type static_site --repo https://github.com/$Repo --publish-directory . --name $Name"

Say "done"
