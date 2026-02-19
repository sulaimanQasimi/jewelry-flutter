# Release and signing workflow

Fixed configuration (do not change):

- Keystore file: `android/upload-keystore.jks`
- Key alias: `upload`
- Properties file: `android/key.properties`
- AAB output: `build/app/outputs/bundle/release/app-release.aab`
- APK output: `build/app/outputs/flutter-apk/app-release.apk`
- GitHub secrets: `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`

---

## Local release signing

### 1. Create keystore (one-time)

From project root:

```bash
keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Do not commit `android/upload-keystore.jks`.

### 2. Create android/key.properties

```properties
storePassword=<your-keystore-password>
keyPassword=<your-key-password>
keyAlias=upload
storeFile=upload-keystore.jks
```

Do not commit `android/key.properties`. `storeFile` is relative to `android/`.

### 3. Build

```bash
flutter build appbundle --release
flutter build apk --release
```

---

## GitHub Actions (CI)

Workflow: `.github/workflows/release.yml`.

### Triggers

- **Tag:** `v1.0.0` or `v1.0.0+2` → push tag, workflow runs and creates GitHub Release with AAB + APK.
- **Manual:** Actions → Release and Sign → Run workflow (optional version/build inputs).

```bash
git tag v1.0.0
git push origin v1.0.0
```

### Secrets (Settings → Secrets and variables → Actions)

| Secret             | Value |
|--------------------|--------|
| `KEYSTORE_BASE64`  | Base64 of `android/upload-keystore.jks` |
| `KEYSTORE_PASSWORD`| Keystore password |
| `KEY_ALIAS`        | `upload` |
| `KEY_PASSWORD`     | Key password |

### Encode keystore

**Windows (PowerShell):**

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("android\upload-keystore.jks")) | Set-Content -Path keystore-base64.txt -NoNewline
```

**macOS / Linux:**

```bash
base64 -i android/upload-keystore.jks | tr -d '\n' > keystore-base64.txt
```

Paste `keystore-base64.txt` into `KEYSTORE_BASE64`; then delete the file.

### Version from tag

- `v1.0.0` → build name `1.0.0`, build number `1`
- `v1.0.0+5` → build name `1.0.0`, build number `5`

### Artifacts

- Every run: artifacts `app-release-aab` and `app-release-apk`.
- Tag push: GitHub Release with AAB and APK attached.

---

## Checklist

- [ ] Bump `version` in `pubspec.yaml` (e.g. `1.0.0+1` → `1.0.1+2`).
- [ ] `android/key.properties` and `android/*.jks` not committed.
- [ ] CI: all four secrets set; `KEYSTORE_BASE64` = base64 of `upload-keystore.jks`.
- [ ] Tag and push or run workflow manually; download AAB/APK or use GitHub Release.
