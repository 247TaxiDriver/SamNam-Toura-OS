# QOSAMIton-wallet gitleaks classification — 2026-12-27
Owner Sami Slman Toura. No secret values printed.
History scan earlier: 1129 findings. Working-tree rescan: 566 findings, 11 files.
- 486 src/multisend/public/token-info-cache.json: public token metadata cache, false positive.
- 72 docs/ built JS + sourcemaps + build stats: generated bundle artifacts, false positive.
- 6 src/config.ts tokenAddress entries: public token contract addresses, false positive.
- 1 Podfile.lock SwiftKeychainWrapper checksum: false positive.
- 1 mobile/android/app/google-services.json current_key: Firebase client key, public by design; restrict by app/package in Google console, rotate only if unrestricted.
Verdict: no real exposed secret requiring rotation found in working tree. Historical 1129 = same classes duplicated across commits.
Next alphabetical queue continues file-by-file; forks untouched.
