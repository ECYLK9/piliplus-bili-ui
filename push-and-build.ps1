param(
    [Parameter(Mandatory = $false)]
    [string]$RepoUrl = ""
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if ([string]::IsNullOrWhiteSpace($RepoUrl)) {
    $RepoUrl = Read-Host "请输入你在 GitHub 新建的空仓库地址 (例如 https://github.com/你的用户名/PiliPlus-BiliUI.git)"
}

if ([string]::IsNullOrWhiteSpace($RepoUrl)) {
    Write-Error "未提供仓库地址，已取消。"
    exit 1
}

Write-Host "1/3 正在检查提交状态..." -ForegroundColor Cyan
git add -A
$status = git status --porcelain
if (-not [string]::IsNullOrWhiteSpace($status)) {
    git commit -m "feat(ui): reskin PiliPlus to official Bilibili mobile & PC UI style"
}

Write-Host "2/3 正在绑定远程仓库: $RepoUrl" -ForegroundColor Cyan
$remotes = git remote
if ($remotes -contains "mybuild") {
    git remote set-url mybuild $RepoUrl
} else {
    git remote add mybuild $RepoUrl
}

$branch = (git rev-parse --abbrev-ref HEAD).Trim()
Write-Host "3/3 正在推送代码到 GitHub ($branch -> main) 以触发自动打包..." -ForegroundColor Cyan
git push -u mybuild "${branch}:main" --force

$actionsUrl = ($RepoUrl -replace '\.git$', '') + "/actions"
Write-Host "`n推送成功！GitHub Actions 已自动开始编译 Android APK 与 Windows PC 客户端。" -ForegroundColor Green
Write-Host "约 8~10 分钟后，打开以下页面即可直接下载安装包：" -ForegroundColor Yellow
Write-Host "  $actionsUrl" -ForegroundColor White
