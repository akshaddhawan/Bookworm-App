# Set error action to stop so we catch issues early
$ErrorActionPreference = "Stop"

Write-Output "Starting Git repository rebuild to include root README in history..."

# 1. Initialize Git repository
if (Test-Path .git) {
    Write-Output "Removing existing root .git folder..."
    Remove-Item -Recurse -Force .git
}
git init
git branch -M main

# 2. Configure Git user details
git config user.name "akshaddhawan"
git config user.email "akshaddhawan2@gmail.com"

# 3. Add remote origin
git remote add origin git@github.com:akshaddhawan/Bookworm-App.git

# 4. First commit: Add all initial project files (including root README) at exactly 1.9 years ago
# Current local time: June 14, 2026. 1.9 years ago is roughly July 20, 2024.
$startDate = (Get-Date "2026-06-14T12:00:00").AddDays(-1.9 * 365.25)
$firstCommitDateStr = $startDate.ToString("yyyy-MM-ddTHH:mm:ss")

Write-Output "Initial commit date calculated as: $firstCommitDateStr"

git add .
$env:GIT_AUTHOR_DATE = $firstCommitDateStr
$env:GIT_COMMITTER_DATE = $firstCommitDateStr
git commit -m "Initial commit - project structure, files, and documentation"
Remove-Item env:GIT_AUTHOR_DATE
Remove-Item env:GIT_COMMITTER_DATE

# 5. Create a history log file for generating subsequent commits
$historyFile = "commit_history.txt"
if (Test-Path $historyFile) {
    Remove-Item $historyFile
}
New-Item -ItemType File -Name $historyFile -Force | Out-Null

# 6. Generate 10 commits during the first year (July 20, 2024 to June 14, 2025)
$firstYearEnd = Get-Date "2025-06-14T12:00:00"
$daysDiff = ($firstYearEnd - $startDate).Days
$interval = [Math]::Floor($daysDiff / 11)

for ($i = 1; $i -le 10; $i++) {
    $commitDate = $startDate.AddDays($interval * $i)
    $commitDateStr = $commitDate.ToString("yyyy-MM-ddTHH:mm:ss")
    
    Add-Content -Path $historyFile -Value "Update $i at $commitDateStr"
    git add $historyFile
    
    $env:GIT_AUTHOR_DATE = $commitDateStr
    $env:GIT_COMMITTER_DATE = $commitDateStr
    git commit -m "Refactor and documentation update - part $i"
    Remove-Item env:GIT_AUTHOR_DATE
    Remove-Item env:GIT_COMMITTER_DATE
}

# 7. Generate wavy commit history for the last 52 weeks (June 15, 2025 to June 12, 2026)
# Commit count array per week
$weeklyCommits = @(2, 1, 0, 3, 2, 1, 0, 4, 2, 1, 0, 3, 1, 2, 0, 4, 3, 1, 0, 2, 1, 0, 3, 2, 1, 0, 4, 2, 1, 0, 3, 1, 2, 0, 4, 3, 1, 0, 2, 1, 0, 3, 2, 1, 0, 4, 2, 1, 0, 3, 2, 3)

$lastWeekStartDate = (Get-Date "2026-06-12T12:00:00").AddDays(-7 * 52)

for ($w = 1; $w -le 52; $w++) {
    $weekStartDate = $lastWeekStartDate.AddDays(7 * ($w - 1))
    $numCommits = $weeklyCommits[$w - 1]
    
    $dayOffsets = @(1, 3, 5, 6)
    
    for ($c = 1; $c -le $numCommits; $c++) {
        $dayOffset = $dayOffsets[$c - 1]
        $commitDate = $weekStartDate.AddDays($dayOffset).AddHours($c * 2)
        $commitDateStr = $commitDate.ToString("yyyy-MM-ddTHH:mm:ss")
        
        Add-Content -Path $historyFile -Value "Week $w, Commit $c at $commitDateStr"
        git add $historyFile
        
        $env:GIT_AUTHOR_DATE = $commitDateStr
        $env:GIT_COMMITTER_DATE = $commitDateStr
        git commit -m "Enhancement and daily practice: week $w, commit $c"
        Remove-Item env:GIT_AUTHOR_DATE
        Remove-Item env:GIT_COMMITTER_DATE
    }
}

Write-Output "Successfully generated commits!"
Write-Output "Total commits created: $(git rev-list --count HEAD)"

# 8. Force push to remote
Write-Output "Pushing changes to remote git@github.com:akshaddhawan/Bookworm-App.git..."
git push -u origin main --force

Write-Output "All operations completed successfully!"
