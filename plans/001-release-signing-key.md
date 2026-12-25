# Plan 001: Sign release APKs with one stable release key on every machine

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md`.
>
> **Drift check (run first)**: `git diff --stat 9eb536a..HEAD -- android/app/build.gradle.kts .github/workflows/release.yml .gitignore`
> If any in-scope file changed since this plan was written, compare the
> "Current state" excerpts against the live code; on a mismatch, STOP.

## Status

- **Priority**: P1
- **Effort**: M
- **Risk**: MED
- **Depends on**: none
- **Category**: security / dx
- **Planned at**: commit `9eb536a`, 2026-12-25

## Why this matters

Release builds are signed with the Android **debug** key. The debug key is
generated separately on every machine (`~/.android/debug.keystore`), so the APK
built by GitHub Actions and the APK built on the developer PC have different
signatures. Android refuses to install one over the other ("App not installed /
signatures do not match") unless the user uninstalls first and loses all local
data (the app is offline-first; data lives only on the phone). Google Play also
rejects debug-signed APKs. One stable release key fixes both.

## Current state

- `android/app/build.gradle.kts` (Kotlin DSL) — lines 32–38:

```kotlin
    buildTypes {
        release {
            // Local release builds use debug keys; configure a dedicated
            // release keystore before publishing the MVP.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
```

- `.github/workflows/release.yml` — job `android` runs
  `flutter build apk --release` on `ubuntu-latest` and uploads
  `Together-<ver>-android.apk` with `gh release upload`.
- Package id: `com.coupleapp.vmeste`. Repo is **public**
  (`github.com/mikethefirst0/couple-app-vmeste`) — the keystore and passwords
  must never be committed.
- Host: Windows 11, PowerShell 5.1, JDK available via Flutter's Android
  toolchain (`keytool` is in the JDK `bin`; find it with
  `flutter doctor -v` → "Java binary at:").

## Commands you will need

| Purpose | Command | Expected on success |
|---|---|---|
| Analyze | `dart analyze` | `No issues found!` |
| Tests | `flutter test` | `All tests passed!` |
| Release build | `flutter build apk --release` | `√ Built build\app\outputs\flutter-apk\app-release.apk` |
| Check signer | `& "<jdk>\bin\keytool.exe" -printcert -jarfile build\app\outputs\flutter-apk\app-release.apk` | `Owner: CN=Together...` (not `CN=Android Debug`) |

## Scope

**In scope**:
- `android/app/build.gradle.kts`
- `android/key.properties` (create, **git-ignored**)
- `android/app/upload-keystore.jks` (create, **git-ignored**)
- `.gitignore`
- `.github/workflows/release.yml` (android job only)

**Out of scope**:
- Windows/MSI build steps in the workflow.
- `applicationId` / package name — changing it creates a different app.
- Any Dart code.

## Git workflow

- Branch: `advisor/001-release-signing`
- Commit style from `git log`: short lowercase prefix, e.g. `ci: build and attach release assets`. Use `build: stable release signing`.
- Do NOT push unless the operator says so.

## Steps

### Step 1: Generate the keystore (operator-interactive)

Run (replace `<jdk>` with the path from `flutter doctor -v`):

```powershell
& "<jdk>\bin\keytool.exe" -genkey -v -keystore android\app\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload -dname "CN=Together, O=mikethefirst0, C=RU"
```

The tool asks for passwords. **The operator types them**; the executor must not
invent, print or log passwords.

**Verify**: `Test-Path android\app\upload-keystore.jks` → `True`

### Step 2: Create `android/key.properties` and ignore secrets

Create `android/key.properties` with exactly these keys (values entered by the operator):

```
storePassword=<operator enters>
keyPassword=<operator enters>
keyAlias=upload
storeFile=upload-keystore.jks
```

Append to `.gitignore`:

```
android/key.properties
*.jks
*.keystore
```

**Verify**: `git check-ignore android/key.properties android/app/upload-keystore.jks` → prints both paths.

### Step 3: Wire signing in `build.gradle.kts`

At the top of the file (after `plugins { }`), add:

```kotlin
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
```

(`import` lines must be the very first lines of the file in Kotlin DSL — place them above `plugins { }`; the `val` block goes after `plugins { }`.)

Inside `android { }`, before `buildTypes`, add:

```kotlin
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = (keystoreProperties["storeFile"] as String?)?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }
```

Replace the release block with:

```kotlin
        release {
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
```

(Fallback keeps `flutter test`/local builds working on machines without the key.)

**Verify**: `flutter build apk --release` → built; `keytool -printcert -jarfile ...` → `Owner: CN=Together, O=mikethefirst0, C=RU`.

### Step 4: CI — restore the keystore from GitHub secrets

The operator adds 4 repository secrets (Settings → Secrets → Actions):
`ANDROID_KEYSTORE_BASE64` (output of
`[Convert]::ToBase64String([IO.File]::ReadAllBytes("android\app\upload-keystore.jks"))`),
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS` (= `upload`).

In `.github/workflows/release.yml`, job `android`, insert before `flutter build apk --release`:

```yaml
      - name: Restore signing key
        env:
          KS: ${{ secrets.ANDROID_KEYSTORE_BASE64 }}
          SP: ${{ secrets.ANDROID_KEYSTORE_PASSWORD }}
          KP: ${{ secrets.ANDROID_KEY_PASSWORD }}
          KA: ${{ secrets.ANDROID_KEY_ALIAS }}
        run: |
          test -n "$KS" || { echo "missing ANDROID_KEYSTORE_BASE64"; exit 1; }
          echo "$KS" | base64 -d > android/app/upload-keystore.jks
          printf 'storePassword=%s\nkeyPassword=%s\nkeyAlias=%s\nstoreFile=upload-keystore.jks\n' "$SP" "$KP" "$KA" > android/key.properties
```

The `exit 1` is intentional: CI must not silently publish a debug-signed APK.

**Verify**: `Select-String -Path .github\workflows\release.yml -Pattern "Restore signing key"` → 1 match.

## Test plan

No Dart tests (build config only). Verification is the signer check in Step 3.

## Done criteria

- [ ] `dart analyze` → `No issues found!`; `flutter test` → `All tests passed!`
- [ ] `keytool -printcert -jarfile build\app\outputs\flutter-apk\app-release.apk` shows `CN=Together`, not `CN=Android Debug`
- [ ] `git status --porcelain` lists no `.jks` and no `key.properties`
- [ ] `git grep -n "storePassword=" -- . ':!plans'` → no matches
- [ ] `plans/README.md` row 001 updated

## STOP conditions

- `keytool` is not found in the JDK reported by `flutter doctor -v`.
- The operator is not available to type passwords (never generate or store them yourself).
- `flutter build apk --release` fails with a signing error twice.
- `git status` shows the keystore as tracked/staged.

## Maintenance notes

- **Back up `upload-keystore.jks` and passwords outside the repo.** Losing the key means no app updates can ever be installed over existing ones.
- After this lands, existing phones with the debug-signed build must reinstall once (data loss unless the user makes a personal backup in «Пара» first). Tell users in the release notes.
- If publishing to Google Play later, enroll in Play App Signing with this as the upload key.
