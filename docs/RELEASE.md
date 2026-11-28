# C-Nema release build (Prompt 8)

## Actual status

- App name: C-Nema. Android application ID / namespace: com.example.c_nema (unchanged).
- Version: 1.0.0+2.
- English UI, en-US locale, English date/decimal formatting, TMDB en-US requests.
- English debug APK successfully built, installed as an update and launched on Samsung SM-A207F. No uninstall, clear-data or account/database deletion was performed.
- RELEASE APK NOT BUILT in the agent environment: Flutter could not open C:\src\flutter\bin\cache\lockfile (SDK access denied). The ordinary flutter build launcher also stalled before dependency resolution. No APK was copied or renamed to pretend it was a release.
- Therefore dist\C-Nema-release.apk does not exist yet; release size, signature verification, first signing-key generation and release runtime testing are not verified.

## Build again on Windows

Use a normal terminal with read/write access to the installed Flutter SDK. From the project root:

```powershell
.\tools\build_release.cmd
```

The helper runs exactly:

```powershell
flutter build apk --release --dart-define-from-file=config/tmdb.json --dart-define-from-file=config/supabase.json
```

It copies the APK to dist\C-Nema-release.apk only after a successful build and prints its actual byte size. Both local configuration files remain excluded from Git. No token values are echoed. Do not add verbose logging when handling private build configuration.

The Gradle release configuration creates an RSA 3072-bit signing identity on the first release build, with random passwords passed to keytool through its environment instead of command-line values. Private files:

- android\keystore\c-nema-release.jks (PKCS12 key store, despite the filename extension)
- android\key.properties

Both are excluded from Git. Back them up together in secure storage. Subsequent releases reuse them. If only one file is missing, the build fails instead of silently changing signing identity. If both are lost, restore the backup before building; do not generate a replacement identity for an app that users already have. Increase the pubspec build number for future updates.

Release never falls back to debug signing. First-release key generation has not been exercised here because release execution was blocked before Gradle ran. Debug Gradle configuration compiled successfully after fixing the java.io.File import.

## Install safely

Android updates require the same application ID, compatible signing certificate and a nondecreasing version code. The existing phone installation uses the debug certificate; the new dedicated release certificate is different. Do not uninstall the existing app or clear its data to work around this.

Test a first dedicated release on a separate device or empty Android profile. For subsequent installations signed with that same release key:

```powershell
adb install -r "dist\C-Nema-release.apk"
```

If Android returns INSTALL_FAILED_UPDATE_INCOMPATIBLE, stop: the installed certificate differs. Keep the existing application/data. A release migration decision is required before replacing a debug installation. Never use uninstall as an automatic fallback.

See [Android update requirements](https://developer.android.com/google/play/app-updates) and [Flutter Android deployment](https://docs.flutter.dev/deployment/android).

## Security and database verification

Supabase uses the existing Publishable Key and the signed-in user's JWT. No service_role/secret key is configured. Build-time TMDB credentials can be extracted from an APK; dart-define is configuration, not secure secret storage.

Database schema, migrations, trigger, grants and RLS were not modified. Previous schema/policy evidence is retained. The SQL suite was not rerun against production, and automatic SQL/RLS verification remains unverified because Supabase CLI/Docker are unavailable and PowerShell script execution was blocked. Do not report RLS as freshly tested. The comprehensive database audit remains required before final distribution; no repeated manual SQL Editor task is requested for this UI change.

Application tests cover mock authentication, review/watchlist CRUD, duplicate protection, per-account cache isolation, pagination, trigger-result synchronization, statistics, network failures, filters/sorting and navigation. They do not replace SQL policy tests or tests with real users on a signed release.

## Final checks performed

- flutter analyze: no issues.
- flutter test --dart-define=CAPTURE_UI=true: 93 passed, 2 optional live checks skipped (92 application tests plus the capture test).
- Live TMDB smoke test: passed separately.
- Final debug Android build/install/launch on Samsung SM-A207F: passed; no uninstall/data reset.
- Actual local credentials absent from source/test/tools/docs/SQL; config/signing paths ignored and private configuration not tracked by Git.
- All four Rujukan SHA-256 checksums unchanged.
- SQL/RLS tests not rerun; no schema/security-policy changes. Actual release and English account flows on the phone remain unverified beyond debug installation/launch.

## UI verification

Eight UI captures are generated with flutter test --dart-define=CAPTURE_UI=true in build/ui_preview. Comparison with both Rujukan screenshots preserves dark purple backgrounds, purple cards, gold buttons/accents, lavender/white text, rounded corners and bottom navigation. Intentional differences: English labels, shorter headers, fewer explanatory paragraphs, no development banners, working validation/confirmation dialogs and concise TMDB attribution on Account. Preview catalog posters use gradients; the configured real catalog uses TMDB posters with safe fallbacks. User review text and stored movie titles are not translated.
