# SentinelPay website download patcher — run from the folder containing the 3 HTML files
# Usage: powershell -ExecutionPolicy Bypass -File patch-download.ps1 -UserName "your-github-username"

param(
    [Parameter(Mandatory=$true)]
    [string]$UserName
)

$tag = "v0.1.0"
$apkName = "app-debug.apk"
$apkUrl = "https://github.com/$UserName/sentinelpay/releases/download/$tag/$apkName"

$files = @(
    "sentinelpay_faq_trust_limitations_view.html",
    "sentinelpay_interactive_product_preview_scenario_simulator.html",
    "sentinelpay_3d_product_website.html"
)

foreach ($f in $files) {
    if (-not (Test-Path $f)) { Write-Warning "Missing: $f"; continue }

    $content = Get-Content $f -Raw

    # 1) Replace the modal body text (honest "coming soon" -> real download)
    $content = $content -replace 'SentinelPay for Android is completing final pre-release verification\. Official Google Play and signed APK links will appear here once published\.', "Download the pre-release debug APK below and sideload it on your Android phone."
    $content = $content -replace 'SentinelPay for Android is in pre-release', "SentinelPay for Android — Pre-release Build"
    $content = $content -replace 'The official signed APK and Google Play listing are being finalized\. We never publish unverified download mirrors\.', "Install the debug build to test offline risk checks, payee comparison, and the Reports section."
    $content = $content -replace 'Release status: Coming soon', "Release status: Pre-release (debug APK)"
    $content = $content -replace 'Official Google Play and signed APK links will appear here once published\.', "Direct download: $apkUrl"

    # 2) Replace the Got-it button with a real download button + dismiss button
    $downloadButton = @"
        <div class="flex flex-col gap-gutter-sm">
          <a href="$apkUrl" download="SentinelPay-debug-$tag.apk" class="w-full inline-flex items-center justify-center gap-gutter-xs px-gutter-lg py-gutter-md rounded-full bg-primary text-on-primary font-label text-label-lg font-semibold hover:opacity-90 transition-opacity">
            <span class="material-symbols-outlined text-title-md" aria-hidden="true">android</span>
            <span data-design-text-token="label-lg">Download APK (debug)</span>
          </a>
          <button type="button" onclick="closeReleaseModal()" class="w-full inline-flex items-center justify-center px-gutter-lg py-gutter-md rounded-full bg-surface-container-high text-on-surface border border-outline-variant font-label text-label-lg hover:border-primary transition-colors">
            Close
          </button>
        </div>
"@

    # Replace the single "Got it" button inside the modal with download + close
    $content = $content -replace '<button type="button" onclick="closeReleaseModal\(\)" class="w-full py-gutter-md rounded-full bg-primary text-on-primary font-label text-label-lg font-semibold hover:opacity-90">\s*Got it\s*</button>', $downloadButton

    # 3) Update footer status text
    $content = $content -replace 'Early Access · Official Android APK &amp; Google Play release pending verification', 'Early Access · Debug APK available for download'
    $content = $content -replace 'Android 10\+ · Pre-release build · Privacy-first', 'Android 10+ · Pre-release debug build · Privacy-first'

    Set-Content -Path $f -Value $content -Encoding UTF8
    Write-Host "Patched: $f"
}

Write-Host "`nDone. Next steps:`n1. Create a GitHub repo named 'sentinelpay'`n2. Push these HTML files to it`n3. Create a Release tag v0.1.0 and upload app-debug.apk`n4. Enable GitHub Pages in Settings`n5. Your site: https://$UserName.github.io/sentinelpay/`n6. APK link: $apkUrl"
