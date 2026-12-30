# Changelog

Semantic versions. Every release lists its sandbox test result.

## 0.2.0 (2026-12-31)
- New option `allow_fixes`, off by default: a second service account that may run only the fixes you approve in CoverOps. Turning it off removes that account and its role.
- New `cloud-shell/` folder: the "Connect with Google" button in CoverOps opens it in Google Cloud Shell. You choose the Google account and the project, and it prints one line to paste back.
- Sandbox test: passed 2026-12-31 (apply, plan again with no changes, fixes on, fixes off, destroy; without the billing dataset option).

## 0.1.0 (2026-12-30)
- First release: the read-only access the CoverOps Platform uses on one Google Cloud project, keyless, with savings advice and the admin audit log as options.
- Sandbox test: passed 2026-12-30 (apply, plan again with no changes, destroy; without the billing dataset option).
