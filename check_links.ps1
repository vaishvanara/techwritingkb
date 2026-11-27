$ErrorActionPreference = "Stop"
$docsRoot = (Resolve-Path "docs").Path
$brokenCount = 0
$files = Get-ChildItem -Path $docsRoot -Filter *.md -Recurse -File

function Get-HeadingId([string]$heading, [hashtable]$counts) {
    $id = $heading.ToLowerInvariant() -replace '<[^>]+>', ''
    $id = $id -replace '[^\p{L}\p{Nd}_\- ]', ''
    $id = ($id.Trim() -replace '\s+', '-')
    if (-not $id) { return '' }
    if ($counts.ContainsKey($id)) {
        $counts[$id] += 1
        return "$id-$($counts[$id])"
    }
    $counts[$id] = 0
    return $id
}

$headingIds = @{}
foreach ($file in $files) {
    $text = Get-Content $file.FullName -Raw
    $text = [regex]::Replace($text, '(?ms)^```.*?^```\s*$', '')
    $text = [regex]::Replace($text, '(?ms)^~~~.*?^~~~\s*$', '')
    $ids = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $counts = @{}
    foreach ($match in [regex]::Matches($text, '(?m)^\s{0,12}#{1,6}\s+(.+?)\s*#*\s*$')) {
        [void]$ids.Add((Get-HeadingId $match.Groups[1].Value $counts))
    }
    foreach ($match in [regex]::Matches($text, '(?m)^(.+)\r?\n[=-]{3,}\s*$')) {
        [void]$ids.Add((Get-HeadingId $match.Groups[1].Value.Trim() $counts))
    }
    foreach ($match in [regex]::Matches($text, '\{#([^}]+)\}')) { [void]$ids.Add($match.Groups[1].Value) }
    $headingIds[$file.FullName] = $ids
}

Write-Host "--- Markdown link and anchor check ---" -ForegroundColor Cyan
foreach ($file in $files) {
    $text = Get-Content $file.FullName -Raw
    $text = [regex]::Replace($text, '(?ms)^```.*?^```\s*$', '')
    $text = [regex]::Replace($text, '(?ms)^~~~.*?^~~~\s*$', '')
    $text = [regex]::Replace($text, '`+[^`]*`+', '')
    $text = [regex]::Replace($text, '(?m)^\s*\[[^\]]+\]:\s*\S+.*$', '')
    $patterns = @(
        '\[[^\]]*\]\(\s*<?([^\s)>]+)(?:\s+[^)]*)?>?(?:\s+[^)]*)?\)',
        '!\[[^\]]*\]\(\s*<?([^\s)>]+)(?:\s+[^)]*)?>?(?:\s+[^)]*)?\)',
        '<(?:a|img)\b[^>]*(?:href|src)\s*=\s*["'']([^"'']+)["'']'
    )
    $matches = foreach ($pattern in $patterns) { [regex]::Matches($text, $pattern) }
    foreach ($match in $matches) {
        $target = [System.Net.WebUtility]::HtmlDecode($match.Groups[1].Value)
        if ($target -match '^(?i)(https?:|mailto:|tel:|data:|javascript:)') { continue }
        if ($target -match '[<>\[\]]|\s' -or $target -match '^(url|path/to/|image\.png$|Label$|diagram-asset$)') { continue }
        $parts = $target -split '#', 2
        $pathPart = [uri]::UnescapeDataString($parts[0])
        $fragment = if ($parts.Count -gt 1) { [uri]::UnescapeDataString($parts[1]) } else { '' }
        if ($pathPart.StartsWith('/')) {
            Write-Host "ABSOLUTE PATH [$($file.Name)]: $target" -ForegroundColor Yellow
            continue
        }
        if ($pathPart) {
            $pathPart = $pathPart.TrimEnd('/')
            $resolved = [IO.Path]::GetFullPath((Join-Path $file.DirectoryName ($pathPart -replace '/', [IO.Path]::DirectorySeparatorChar)))
            if (-not (Test-Path -LiteralPath $resolved -PathType Leaf) -and [string]::IsNullOrEmpty([IO.Path]::GetExtension($resolved))) {
                if (Test-Path -LiteralPath "$resolved.md" -PathType Leaf) { $resolved = "$resolved.md" }
                elseif (Test-Path -LiteralPath (Join-Path $resolved 'index.md') -PathType Leaf) { $resolved = Join-Path $resolved 'index.md' }
            }
            if (-not (Test-Path -LiteralPath $resolved -PathType Leaf)) {
                Write-Host "BROKEN PATH [$($file.Name)]: $target" -ForegroundColor Red
                $brokenCount++
                continue
            }
        } else { $resolved = $file.FullName }
        if ($fragment -and [IO.Path]::GetExtension($resolved) -eq '.md' -and $headingIds.ContainsKey($resolved)) {
            $normalized = $fragment.ToLowerInvariant() -replace '[^\p{L}\p{Nd}_\- ]', ''
            $normalized = $normalized.Trim() -replace '\s+', '-'
            if (-not $headingIds[$resolved].Contains($normalized)) {
                Write-Host "BROKEN ANCHOR [$($file.Name)]: $target" -ForegroundColor Red
                $brokenCount++
            }
        }
    }
}

if ($brokenCount -eq 0) {
    Write-Host "Check complete: no broken Markdown paths or anchors found." -ForegroundColor Green
} else {
    Write-Host "Check complete: found $brokenCount broken path/anchor issue(s)." -ForegroundColor Red
    exit 1
}
