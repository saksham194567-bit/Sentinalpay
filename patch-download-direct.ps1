# SentinelPay — Make Download buttons directly download the APK
# Run from: C:\Users\saksh\Desktop\sentinelpay-deploy

param(
    [string]$ApkUrl = "https://github.com/saksham194567-bit/Sentinalpay/releases/download/v0.1.0/app-debug.apk",
    [string]$DownloadName = "SentinelPay-debug-v0.1.0.apk"
)

$files = @(
    "index.html",
    "sentinelpay_faq_trust_limitations_view.html",
    "sentinelpay_interactive_product_preview_scenario_simulator.html",
    "privacy-policy.html",
    "terms-of-use.html"
)

foreach ($f in $files) {
    if (-not (Test-Path $f)) { Write-Warning "Missing: $f"; continue }
    $content = Get-Content $f -Raw

    # 1) Replace multi-line <button ... onclick="openReleaseModal()"> ... </button>
    #    with a direct download <a> tag, preserving classes and inner content
    $buttonPattern = '(?s)<button type="button" onclick="openReleaseModal\(\)"([\s\S]*?)>([\s\S]*?)</button>'
    $buttonReplacement = "<a href=`"$ApkUrl`" download=`"$DownloadName`"$1>$2</a>"
    $content = [regex]::Replace($content, $buttonPattern, $buttonReplacement)

    # 2) Replace any remaining onclick="openReleaseModal()" on non-button elements (safety)
    $content = $content -replace 'onclick="openReleaseModal\(\)"', "onclick=`"location.href='$ApkUrl'`""

    # 3) Update modal body text (honest "coming soon" → real download info)
    $content = $content -replace 'SentinelPay for Android is completing final pre-release verification\. Official Google Play and signed APK links will appear here once published\.', "Download the pre-release debug APK below and sideload it on your Android phone."
    $content = $content -replace 'The official signed APK and Google Play listing are being finalized\. We never publish unverified download mirrors\.', "Install the debug build to test offline risk checks, payee comparison, and the Reports section."
    $content = $content -replace 'Release status: Coming soon', "Release status: Pre-release (debug APK)"
    $content = $content -replace 'Official Google Play and signed APK links will appear once published\.', "Direct download: $ApkUrl"

    # 4) Replace the modal "Got it" primary button with a Download APK button + Close button
    $modalButtonPattern = '(?s)<button type="button" onclick="closeReleaseModal\(\)" class="w-full py-gutter-md rounded-full bg-primary text-on-primary font-label text-label-lg font-semibold hover:opacity-90">\s*Got it\s*</button>'
    $modalDownloadButton = @"
        <div class="flex flex-col gap-gutter-sm">
          <a href="$ApkUrl" download="$DownloadName" class="w-full inline-flex items-center justify-center gap-gutter-xs px-gutter-lg py-gutter-md rounded-full bg-primary text-on-primary font-label text-label-lg font-semibold hover:opacity-90 transition-opacity">
            <span class="material-symbols-outlined text-title-md" aria-hidden="true">android</span>
            <span data-design-text-token="label-lg">Download APK (debug)</span>
          </a>
          <button type="button" onclick="closeReleaseModal()" class="w-full inline-flex items-center justify-center px-gutter-lg py-gutter-md rounded-full bg-surface-container-high text-on-surface border border-outline-variant font-label text-label-lg hover:border-primary transition-colors">
            Close
          </button>
        </div>
"@
    $content = [regex]::Replace($content, $modalButtonPattern, $modalDownloadButton)

    # 5) Update footer status text
    $content = $content -replace 'Early Access · Official Android APK &amp; Google Play release pending verification', 'Early Access · Debug APK available for download'
    $content = $content -replace 'Android 10\+ · Pre-release build · Privacy-first', 'Android 10+ · Pre-release debug build · Privacy-first'

    Set-Content -Path $f -Value $content -Encoding UTF8
    Write-Host "Patched: $f"
}

Write-Host "`nDone. All download buttons now point directly to:`n$ApkUrl"
Write-Host "Commit and push these changes, then refresh https://saksham194567-bit.github.io/Sentinalpay/"
