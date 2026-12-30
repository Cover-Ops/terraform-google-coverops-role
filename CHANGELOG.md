# Changelog

Semantic versions. Every release lists its sandbox test result.

## 0.2.1 (2026-12-31)
- Fixed: `cloud-shell/connect.sh` named the wrong CoverOps identity, so CoverOps could not sign in to a project connected with it. Run the script again: it repairs a project connected with 0.2.0.
- Sandbox test: passed 2026-12-31 as 0.2.0. The Terraform code did not change, so it was not repeated. The script was run on a sandbox project that held a wrong identity, and CoverOps then signed in and read the project.

## 0.2.0 (2026-12-31)
- New option `allow_fixes`, off by default: a second service account that may run only the fixes you approve in CoverOps. Turning it off removes that account and its role.
- New `cloud-shell/` folder: the "Connect with Google" button in CoverOps opens it in Google Cloud Shell. You choose the Google account and the project, and it prints one line to paste back.
- Sandbox test: passed 2026-12-31 (apply, plan again with no changes, fixes on, fixes off, destroy; without the billing dataset option).

## 0.1.0 (2026-12-30)
- First release: the read-only access the CoverOps Platform uses on one Google Cloud project, keyless, with savings advice and the admin audit log as options.
- Sandbox test: passed 2026-12-30 (apply, plan again with no changes, destroy; without the billing dataset option).
