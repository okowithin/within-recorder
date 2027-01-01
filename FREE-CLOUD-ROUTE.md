# Free cloud route for Daniel's old MacBook

Daniel's MacBook Pro 13 inch is on macOS 12.7.6. That stops at old Xcode versions that do not properly support his iPhone 16 Pro Max. Do not delete files just to install Xcode on that MacBook for this app.

## New free plan

1. Put this Within Recorder code in a GitHub repository.
2. GitHub Actions uses a free cloud Mac to build an unsigned `.ipa` file.
3. Daniel installs SideStore once using his old MacBook, a USB cable, LocalDevVPN, and iloader.
4. SideStore signs Within Recorder with Daniel's free Apple account and installs it on the iPhone.
5. Refresh in SideStore before 7 days pass. SideStore itself counts as one of the 3 free sideloaded apps.

## Privacy and cost notes

- A public GitHub repository gets free standard macOS runners, but the code is public. This recorder code has no private journal entries and no passwords. Still, Daniel chooses public or private.
- A private GitHub repository has a monthly free compute allowance. A few small builds should fit, but check billing settings and set a spending limit of zero if possible before running builds.
- Codemagic is another free cloud Mac option if GitHub is awkward.
- Never put Apple passwords, journal entries, API keys, or private recordings in the repository.

## First steps

1. Daniel creates or signs in to a free GitHub account.
2. Create a repository named `within-recorder`.
3. Upload this folder.
4. Open Actions, run **Build Within Recorder IPA**.
5. Download `WithinRecorder-unsigned-ipa` artifact and unzip it to get `WithinRecorder-unsigned.ipa`.
6. Install SideStore once, then install the IPA from SideStore.

Do the GitHub account and repository steps with Dora one screen at a time. Do not share passwords in chat.
