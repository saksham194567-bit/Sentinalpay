$f = "C:\Users\saksh\Desktop\sentinelpay-deploy\index.html"
$apkUrl = "https://github.com/saksham194567-bit/Sentinalpay/releases/download/v0.1.0/app-debug.apk"
$dlName = "SentinelPay-debug-v0.1.0.apk"
$content = Get-Content $f -Raw

# 1) Header "Get the App" button -> direct APK download
$old1 = 'href="#sec-download-coupon" class="inline-flex items-center gap-gutter-xs px-gutter-md py-gutter-xs bg-primary text-on-primary font-label text-label-lg uppercase hover:opacity-90 shrink-0"'
$new1 = "href=`"$apkUrl`" download=`"$dlName`" class=`"inline-flex items-center gap-gutter-xs px-gutter-md py-gutter-xs bg-primary text-on-primary font-label text-label-lg uppercase shrink-0`""
$content = $content -replace [regex]::Escape($old1), $new1

# 2) Section 1 hero "Get the App" button -> direct APK download
$old2 = 'href="#sec-download-coupon" class="inline-flex items-center gap-gutter-sm px-gutter-lg py-gutter-md bg-primary text-on-primary border border-primary font-label text-label-lg uppercase hover:opacity-90"'
$new2 = "href=`"$apkUrl`" download=`"$dlName`" class=`"inline-flex items-center gap-gutter-sm px-gutter-lg py-gutter-md bg-primary text-on-primary font-label text-label-lg uppercase`""
$content = $content -replace [regex]::Escape($old2), $new2

# 3) Download coupon "Download for Android" button -> direct APK download link
$old3 = '<button type="button" onclick="showReleaseNote()" class="inline-flex items-center justify-center gap-gutter-sm px-gutter-xl py-gutter-md bg-primary text-on-primary border border-primary font-label text-label-lg uppercase hover:opacity-90 shrink-0">'
$new3 = "<a href=`"$apkUrl`" download=`"$dlName`" class=`"inline-flex items-center justify-center gap-gutter-sm px-gutter-xl py-gutter-md bg-primary text-on-primary border border-primary font-label text-label-lg uppercase shrink-0`">"
$content = $content -replace [regex]::Escape($old3), $new3

# Remove the closing </button> for that specific button and replace with </a>
# The button had: <i data-lucide="download" class="w-4 h-4" aria-hidden="true"></i>Download for Android</button>
$old3b = '<i data-lucide="download" class="w-4 h-4" aria-hidden="true"></i>Download for Android</button>'
$new3b = '<i data-lucide="download" class="w-4 h-4" aria-hidden="true"></i>Download for Android</a>'
$content = $content -replace [regex]::Escape($old3b), $new3b

# 4) Update text about Google Play/checksums pending
$old4 = 'Official Google Play and signed APK checksums are published only after pre-release verification completes.'
$new4 = 'The debug APK is available for direct download below. Official Google Play and signed release builds will follow after pre-release verification completes.'
$content = $content -replace [regex]::Escape($old4), $new4

# 5) Update pre-release checksum note
$old5 = 'SIGNED CHECKSUM (SHA-256): PENDING FINAL RELEASE BUILD · ZERO NETWORK PERMISSION'
$new5 = 'SIGNED CHECKSUM (SHA-256): PENDING FINAL RELEASE BUILD · DEBUG APK AVAILABLE BELOW · ZERO NETWORK PERMISSION'
$content = $content -replace [regex]::Escape($old5), $new5

# 6) Update hidden release status note
$old6 = 'COMING SOON · EARLY ACCESS'
$new6 = 'AVAILABLE NOW · PRE-RELEASE DEBUG'
$content = $content -replace [regex]::Escape($old6), $new6

$old7 = 'Pre-release verification is underway. Official download links and verifiable SHA-256 checksums will appear here upon release.'
$new7 = 'The pre-release debug APK is available for direct download above. Official release builds and verifiable SHA-256 checksums will follow.'
$content = $content -replace [regex]::Escape($old7), $new7

Set-Content -Path $f -Value $content -Encoding UTF8

# Verify
$count = (Select-String -Path $f -Pattern "github.com/saksham194567-bit/Sentinalpay/releases/download").Count
Write-Host "APK URL references found: $count"
Write-Host "Patched: $f"
