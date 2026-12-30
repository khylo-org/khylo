# How signing in works in Khylo

This page describes how signing in works on every Khylo app.

## The four ways

1. **Password.** Every app: pick or enter the server, then username and password.
2. **Quick Connect (the new device shows a six-digit code).** For devices where typing is a pain, like TVs. The new device shows a code and a QR code. Someone already signed in approves it:
   - on the iPhone or Android phone: Account → **Add a Device**, then type the six characters or scan the TV's QR code;
   - in the web app: the Quick Connect page.

   The QR code is `{server}/#/quickconnect?code={code}`, so a phone's camera opens the web app's Quick Connect page with the code filled in. Only show a code the server gave you. If the server can't make one, say so plainly. **Never make one up.**

   Codes never use the letters O, I or L, which look like 0 and 1; the server reads a typed one as the digit (password-reset codes too). A code lasts 10 minutes: the screen showing it gets a new one at about 9 minutes, or as soon as the server no longer knows it (404), and keeps it through a network error. Where one is typed, say it didn't work only on a 404; anything else is the server or the connection.

   **An approved code signs in once** (the owner, 2026-12-29). The first sign-in with it uses it up, also when the server then turns that sign-in down. From then on the server answers 404 for that code: to a check, to a second sign-in and to a second approval. So the screen showing a code sends its sign-in once, and if that doesn't finish, it shows a new code instead of trying the same one again.
3. **Scan to Sign In (a device that's already signed in shows a QR code).** For signing in a new phone. A signed-in device opens **Sign In Another Device**, which shows a one-time QR code that lasts 5 minutes. On the new phone, pick the server first, then tap **Scan to Sign In** on the sign-in screen and scan it. The server API is `/Khylo/SignInCodes` (make, check, cancel, Redeem).
4. **Already signed in on another Khylo app (iPhone and iPad only).** The Khylo apps on one iPhone (Khylo, Khylo Music and Khylo Manager) share a small private record in a keychain area only Khylo apps can read. An app that isn't signed in reads it, asks the server for a one-time code as that account (the same code Scan to Sign In uses), and signs itself in. Each app gets its own sign-in on the server, so signing out of one doesn't sign out the others. Khylo Manager only does this for an administrator account. If you sign out of an app yourself, that app stays signed out until you sign in again.

## Where each one lives

| App | Signs itself in with | Lets another device in with |
| --- | --- | --- |
| iPhone and iPad | Password; Scan to Sign In (on the sign-in screen, after the server is chosen); signed in by another Khylo app on the same device | Add a Device (approves a Quick Connect code); Sign In Another Device (shows a QR code) |
| Android phone | Password; Scan to Sign In (on the sign-in screen, after the server is chosen) | Add a Device (approves a Quick Connect code); Sign In Another Device (shows a QR code) |
| Android TV | Password; Quick Connect (shows a code) | Sign in another device (shows a QR code); Approve a code (Settings: types a Quick Connect or password-reset code) |
| Roku | Password; Quick Connect (shows a code) | Sign in another device (shows a QR code); Approve a code (Settings: types a Quick Connect or password-reset code) |
| Web | Password; the `#/signin?code=` link from a scanned QR | Quick Connect page (types a code); Sign in another device (shows a QR code) |
| Windows | Password; Quick Connect (the sign-in screen also shows a code and QR code, for approving from your phone instead of typing a password) | Sign in another device (shows a QR code); Approve a code (Settings: types a Quick Connect or password-reset code) |

The iPhone and the Android phone don't show their own Quick Connect code. Scan to Sign In does that job.

### Kids profiles don't let devices in; only the head of the household and the admin account sign out

The owner's rule (2026-12-09, widened 2026-12-24):
- **Kids profiles** can't use the right-hand column above (Add a Device, Approve a code, the Quick Connect page, Sign in another device). Every grown-up in the home can, so they can add their own phone or TV.
- **Only the head of the household** (the person whose home it is: the first account in the home that isn't the separate admin account) can **sign a device out** of the account, **change server** or **update an app**. Every app hides those for everyone else. Switching profile stays for everyone. Someone the server is shared with outside the home is the head of their own.
- **The admin account can always sign out and change server, on every device** (the owner, 2026-12-24: "the admin account can sign out of any device"). That goes for every administrator, the separate admin account that only manages the server included. It isn't one of the people at home, and a TV or browser signed in as it (for example a TV whose code was approved from a browser signed in as the admin) must never be left without a way out.
- The server enforces the first part, not just the apps: `QuickConnect/Authorize`, `Khylo/SignInCodes` (making a code) and `Khylo/PasswordReset/Approve` answer **403** "Kids profiles can't add devices or approve codes. Ask a grown-up." for a kids profile.
- Apps learn both from `GET /Khylo/HomeProfiles`: `CanAddDevices` and `IsHeadOfHousehold`. `IsHeadOfHousehold` is true for the head of the household and for every administrator. An older server doesn't send them; then an app leaves out only kids profiles (an account with a rating limit). Every app also lets an administrator sign out by itself, from the account's own `IsAdministrator`, whatever the server answers.

## Forgot password

Three ways, tried in this order. The sign-in page's **Forgot password** starts with the first and offers the last.

1. **Approve it from a device you're still signed in on.** On the sign-in page, type your user name: it shows a six-character code (letters and digits, like a Quick Connect code). On any device signed in as **you** (your TV, your phone, another browser), type that code where you approve a Quick Connect code: the web app's Quick Connect page, the iPhone's or Android phone's **Add a Device**, or Android TV's, the Roku's or the Windows app's **Settings, Approve a code**. The sign-in page then asks for a new password and signs you in.
2. **An administrator approves it.** The same request shows in the dashboard under **Users** (and in Khylo Manager) with the person's name, the time and the device it came from, but **never the code**: the person tells the administrator the code, and the administrator types it in and chooses **Approve** (or **Deny**). This works for any account, the administrator's own included, so a second administrator can let the first one back in.
3. **Last resort, on the server itself.** If nobody can approve: from the home network only, the server writes a file named `passwordreset<…>.json` into Khylo's data folder (Windows `C:\ProgramData\Khylo\data`, Linux and Proxmox `/var/lib/khylo`, Mac `~/Library/Application Support/Khylo/data`). It holds a one-time PIN that lasts 30 minutes. That folder is open only to administrators (root on Linux), so the page says how to read it on each kind of server: on Windows, the Start menu's **Khylo, Show password reset PIN** (it asks Windows for an administrator, then shows the PIN); on Linux, Proxmox and Docker, one command run as root; on a Mac, the folder in Finder. Typing the PIN on the next screen (capitals or not, with or without the dashes) resets the password to that PIN, and the page goes straight on to choosing a new password. From outside the home network this way says to try again at home.

Rules for the first two:
- A code lasts 10 minutes. Once approved, the new password must be chosen within 10 minutes. Each request is used once. Requests are kept in memory, so restarting the server cancels them.
- The approver always **types** the code; it is never shown to them. Someone who only knows a user name can start a request, but can't get it approved without that person or an administrator reading out the code. The page says: give this code only to the person helping you.
- A signed-in device approves resets only for **its own** account. Only an administrator, in the dashboard (or Khylo Manager), approves someone else's.
- An unknown name, a disabled account, or an account with remote access turned off asking from outside the home gets a code that looks the same but can never be approved, so the page never tells anyone whether a name exists.
- Approving from the iPhone's or Android phone's **Add a Device** (which uses `QuickConnect/Authorize`) follows the server's Quick Connect setting. The web app, Android TV, the Roku, the Windows app and the dashboard use the reset's own endpoints and always work.
- The new password must meet the password rules. Devices already signed in stay signed in (one of them may have approved the reset). The activity log records who approved it and from where.
- Too many requests from one address, or too many wrong codes typed by one person, pause further tries for a few minutes, like signing in.
- Server API: `/Khylo/PasswordReset` (request, status, Approve, Complete; administrators: Requests and Deny). The file PIN is the original `/Users/ForgotPassword` and `/Users/ForgotPassword/Pin`.

## Rules for every app

- Every request to the server, including before sign-in, sends the normal `Authorization: MediaBrowser Client=…, Device=…, DeviceId=…, Version=…` header. Without it the server turns down Quick Connect and Scan to Sign In.
- Use plain messages for failures: the code ran out, the code is from a different server, too many tries, Quick Connect is turned off, the server can't be reached.
- Use only real addresses, menu names and codes. No placeholders.
- **Android TV, Roku and the Windows app open on "Who's watching?"** every time they start, so a shared TV or family PC never opens straight into someone else's profile. Choosing a saved profile there signs in at once. Switching to another home profile from inside the app goes straight to that profile.
- **The Windows app comes installed or portable** (the owner, 2026-12-08). The installed app remembers the server and the sign-in. The portable copy (a `portable.txt` file beside its exe) keeps nothing on the PC: it asks for the server every time it starts, signs out of the server when it closes, and deletes its settings, pictures and logs.
