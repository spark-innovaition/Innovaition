$headerHtml = [System.IO.File]::ReadAllText("partials\header.html").Trim()
$footerHtml = [System.IO.File]::ReadAllText("partials\footer.html").Trim()

Get-ChildItem -File -Filter "*.html" | ForEach-Object {
  $c = [System.IO.File]::ReadAllText($_.FullName)

  if ($c -notmatch 'css/header\.css') {
    $c = $c -replace '(<link rel="stylesheet" href="css/base\.css">)', "`$1`r`n  <link rel=`"stylesheet`" href=`"css/header.css`">"
  }

  if ($c -notmatch 'css/footer\.css') {
    $c = $c -replace '(<link rel="stylesheet" href="css/header\.css">)', "`$1`r`n  <link rel=`"stylesheet`" href=`"css/footer.css`">"
  }

  $navPattern = '(?s)<nav\b[^>]*class="[^"]*\bnavbar\b[^"]*"[^>]*>.*?</nav>\s*<div\b[^>]*class="[^"]*\bmenu-overlay\b[^"]*"[^>]*>.*?(?=\s*<(?:header|main|section|div\s+class="(?:blog-page-wrap|legal-page-wrap|error-)))'
  if ($c -match $navPattern) {
    $c = [regex]::Replace($c, $navPattern, $headerHtml)
  }

  if ($c -match '(?s)<footer\b[^>]*>.*?</footer>') {
    $c = [regex]::Replace($c, '(?s)<footer\b[^>]*>.*?</footer>', $footerHtml)
  }

  [System.IO.File]::WriteAllText($_.FullName, $c, [System.Text.UTF8Encoding]::new($false))
  Write-Host "Synced header + footer -> $($_.Name)"
}
