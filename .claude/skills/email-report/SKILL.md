---
name: email-report
description: Bump the Flutter build number, build the release app bundle, capture fresh ADB screenshots if a phone is connected, and email a Play Store release report via Gmail. Use when the user says "email me the release details", "send the release report", or similar.
---

# Email release report

Runs `scripts/send_release_email.py`, which uses only the Python standard library
(`smtplib`, `email`). The user saying the trigger phrase is their go-ahead to bump
the version and send the email. Don't ask again.

## 1. Pre-flight checks (stop and tell the user if any fail)

1. **Python 3.9+**: call `python.exe` by its full path so you never hit the
   Windows Store `python` alias. Pick the interpreter like this, in Bash:
   ```
   PY="$LOCALAPPDATA/Programs/Python/Python313/python.exe"
   [ -x "$PY" ] || PY=python
   "$PY" --version
   ```
   Use `"$PY"` for every command below. If it prints "Python was not found…
   Microsoft Store", Python isn't installed. Ask the user to install it from
   python.org, then stop.
2. **`.env`** exists at the project root with `GMAIL_SENDER`, `GMAIL_APP_PASSWORD`
   and `REPORT_RECIPIENT`. Never print the password or copy it anywhere else.
   If `.env` is missing, point the user to `.env.example`.
3. **Phone (optional)**: the script finds `adb` on PATH, in `ANDROID_HOME` /
   `ANDROID_SDK_ROOT`, or from `sdk.dir` in `android/local.properties`. To check
   for a phone, run `"<sdk>/platform-tools/adb" devices` and look for a line
   ending in `device`. If no phone is connected, keep going without screenshots
   and say so in your summary. If a phone shows as `unauthorized`, tell the user
   to accept the USB-debugging prompt on the phone.

## 2. Run it

From the project root:

```
"$PY" scripts/send_release_email.py --build --screenshots 2
```

Leave out `--screenshots` if no phone is connected.

What the script does, in order:
1. Bumps the `+build` number in `pubspec.yaml`, e.g. `1.0.0+1` → `1.0.0+2`.
2. Runs `flutter build appbundle --release`, so the bundle carries the new
   versionCode. This takes a few minutes, so give it a timeout of 10 minutes.
3. Launches the app on the phone and captures screenshots into
   `store/android/phone/adb_*.png`. It replaces only its own earlier
   `adb_*` captures.
4. Attaches files from `store/android/`:
   - a 512×512 PNG as the app icon
   - a 1024×500 PNG as the feature graphic
   - the screenshots
   - the `.aab`, if it's under 20 MB

   Total attachments are capped at about 18 MB of raw files, because Gmail's
   25 MB limit counts the base64-encoded size.
5. Sends the HTML + plain-text report through `smtp.gmail.com:587` (STARTTLS).
   If that fails, it falls back to port `465` (SSL).

Other flags:
- `--dry-run`: changes and sends nothing. It writes `build/release_report_preview.html`.
- `--no-bump`: resends without bumping again.
- `--interval N`: sets the seconds between screenshots.

## 3. If something fails

- **Failure after the bump** (the build fails, or the send fails): `pubspec.yaml`
  has already been bumped. Fix the problem, then rerun with `--no-bump`. **Never
  rerun without `--no-bump`**, because that skips a build number.
- **`SMTPAuthenticationError`**: the app password is wrong or has been revoked.
  The user needs a new one from https://myaccount.google.com/apppasswords. Don't
  try to work around it.

## 4. Report back to the user

Keep it short:
- the version change, previous → new
- whether the bundle was built
- how many screenshots were captured, or why none were
- what was attached and what was skipped
- any warnings from the script, such as debug signing or a stale bundle

Report outcomes exactly as the script printed them.
