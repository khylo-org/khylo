# Khylo for Windows

The Khylo app for your Windows PC: your movies, shows, Live TV, Khylo TV and music in one window, with a sidebar, a search
you can open from anywhere, and previews when you point at a title. It works the same in a window or full screen.

It needs a **Khylo Server** to connect to. If you haven't set one up yet, start with the [install guides](README.md).

Khylo for Windows is a **developer build**: it works and it updates itself, but it is still being finished.

<!-- khylo-downloads:desktop -->
<p align="center">
<a href="https://github.com/khylo-org/khylo/releases/download/V26.12.19/khylo-desktop-26.12.19-windows-x64-setup.exe"><img alt="Download DEV Windows app" src="https://img.shields.io/badge/Download%20DEV-Windows%20app-d97732?style=for-the-badge"></a>
<a href="https://github.com/khylo-org/khylo/releases/download/V26.12.19/khylo-desktop-26.12.19-windows-x64-portable.zip"><img alt="Download DEV Windows app (portable)" src="https://img.shields.io/badge/Download%20DEV-Windows%20app%20(portable)-d97732?style=flat"></a>
</p>

<p align="center">Needs a Khylo Server to connect to. Windows may say it doesn't know the publisher (the installer isn't signed): click <b>More info</b>, then <b>Run anyway</b>.<br>The portable copy keeps nothing on the PC: unzip it anywhere and open it.</p>
<!-- /khylo-downloads -->

## What you need

- A PC with **Windows 10 or Windows 11** (64-bit) and about 500 MB of free space.
- A running Khylo Server on your network, or one you can reach from outside (see [away from home](remote-access.md)).

## Install it

1. Download the installer with the button above and open it.
2. Windows may show a blue box saying it protected your PC, because the installer isn't signed yet. Click **More info**,
   then **Run anyway**.
3. Windows asks for permission to install. Khylo goes into `C:\Program Files\Khylo Desktop` for everyone who uses the PC,
   adds **Khylo** to the Start menu and the desktop, and appears in **Settings, Apps** like any other app.
4. Open **Khylo**.

## A portable copy

There is also a **portable copy**: a zip you unzip anywhere (a USB stick works) and open **Khylo Desktop**. It installs nothing and
keeps nothing on the PC. Every time you open it, it asks for your server; when you close it, it signs you out of the server and
deletes its settings, pictures and logs. To remove it, delete its folder.

It tells you when a newer build is out (**Settings, Updates**) but can't install it by itself: choose **Open download page** and
get the new zip. Use the installer instead if you want Khylo to remember your server and your sign-in and to update itself.

## First start

1. **Find your server.** Khylo looks for Khylo Servers on your network by itself and lists them under **On your network**.
   Click yours. If it isn't listed, choose **Look again**, or type its address (for example `192.168.1.20:8096` or
   `khylo.example.com`).
2. **Sign in.** Type your **username and password**, or use a code instead: the sign-in page shows a code and a QR code.
   On a phone or computer that is already signed in to Khylo, open **Add a device** or **Approve a code** and type the code, or in
   the Khylo app on your phone open **Add a Device** and scan the QR code. This PC then signs in as whoever is signed in on
   that device, with no password to type.
3. **Forgot your password?** On the sign-in page, type your username and choose **Forgot password?** It shows a six-character
   code. On any device where you are still signed in, type that code where you approve a code (in the Windows app, Android TV
   or Roku app that is **Settings, Approve a code**; on a phone, **Add a Device**; on the web app, the Quick Connect page). The
   sign-in page then asks for a new password. An administrator can also approve it from the server's dashboard. More in
   [signing in](sign-in.md).
4. **Who's watching?** Khylo opens on this page every time it starts, so a PC that several people use never opens into
   someone else's profile. Click a profile, or press its number. A profile with a PIN asks for it.

If your server uses its own certificate (self-signed, or from your own authority), Khylo shows the certificate and its
fingerprint when you choose the server. Check that it is yours and choose **Trust this server**; Khylo remembers it. A
certificate from a public authority (Let's Encrypt and the like) needs nothing. A server on plain `http` at home works too.

## Finding your way around

- **The sidebar** on the left has **Home**, **Khylo TV**, **Live TV**, each of your libraries, and **Settings**. Your profile at
  the bottom opens a menu: **Switch profile**, **Settings**, and (for the head of the household) **Sign out** and
  **Change server**. Fold the sidebar down to icons with the arrow at its top or **Ctrl+B**.
- **Search and go anywhere:** press **Ctrl+K** (or Ctrl+F). Type a film, show, artist, album or song, or the name of a page
  such as Settings or Live TV. Results come in groups (Films, TV shows, Artists, Albums, Songs and so on) and the group with
  the closest match to what you typed comes first.
- **Back and forward:** **Alt+Left** and **Alt+Right**, or your mouse's back and forward buttons. **Alt+Home** goes Home.
- **Full screen:** **F11**. Press it again and the window returns the way it was.
- Right-click a title for **Play** (or **Resume**), **Play from start**, **Open**, **Mark as watched** and **Add to favorites**.
- Rest the pointer on a title and it grows a little to show a larger picture and Play.

## Home

Home opens on a large picture of something to watch, then rows: **Continue watching**, **Next up**, **On Khylo TV right now**,
**New in** each of your libraries, **Recently added** and **Your favorites**. **On Khylo TV right now** lets you join a channel
where it is.

## Your libraries

Open a library from the sidebar. Along the top:

- **Library, Categories** (browse by genre) and, when your movies are grouped into collections, **Collections**.
- A filter: **All, Not watched, In progress, Favorites**.
- **Sort:** name, date added, release date, rating, last watched or random.
- A **Poster size** slider.
- **Ctrl+click** several titles to select them, then mark them watched or not watched, or add them to your favorites
  (**Select all** and **Clear** are there too).

Pictures are shown whole, never cropped, even when a title's picture is a wide scene instead of a poster.

**New libraries and new media show up on their own.** Add, remove or rename a library on the server, or add new movies and
episodes, and Khylo changes within a minute or two, when you come back to its window, or when you go Home. You don't sign out
or restart, and your place stays where it was.

## A title's page

A big picture across the top, then the rating, summary and buttons: **Play** (or **Resume**), **Start over**, **Trailer** and
a heart for your favorites. Below: **Details**, the cast, and for a show the **Episodes** with a strip of seasons. A show opens
on the season of the episode **Play** starts.

## Watching

Move the pointer or press a key and the controls appear; they hide after a few seconds.

- Click to pause, double-click for full screen.
- **Audio** and **Subtitles** menus choose the language and the subtitles. Show **Next episode** and **Skip intro** when they
  are there.
- In **Settings, Playback**: **Skip intros automatically**, **Play the next episode automatically**, and **Streaming quality**
  (lower it if videos keep stopping to load when you're away from home).

| Key | What it does |
| --- | --- |
| Space or K | Pause and play |
| Left and Right (or J and L) | Back and forward 10 seconds (hold Shift for 30) |
| Up and Down | Volume |
| M | Mute |
| S | Skip the intro |
| N | Next episode |
| Esc | Leave full screen, then go back |

## Live TV and Khylo TV

**Live TV** shows your TV service's channels as a guide: what's on now and later, with a time line you move with **Earlier**,
**Now** and **Later** (or hold Shift and scroll). The channel you point at shows at the top with **Watch now**. Click a channel
to watch it. Click a show to watch it, record it, or record every episode. Right-click a channel to make it a favorite, and
choose **Favorites** to see only those. A channel number is shown only when it is a real one (like 7 or 4.1);
a long code from your TV service is never shown in front of a name. **Multi View** (or the button in the player) watches up to
**four channels at once**: press 1 to 4 to choose which one has sound.

**Khylo TV** is always-on channels made from your own library. It behaves like real TV: you can pause and rewind, but not skip
ahead of what's on air. The channel you point at is shown large, with what's on, how far through it is and what's next; every
channel's **ON NOW** is listed beside it and **Tonight on Khylo TV** runs below. Click anything to join the channel where it is,
like switching on a TV.

## Music

Open **Music** in the sidebar. **Listen Now** greets you with what you played lately, an artist to explore, and rows of your
playlists and new music. The tabs across the top are **Artists, Albums, Songs, Genres** (including decades) and **Playlists**.

- **Album, artist and playlist pages** have a big cover, a header washed in the cover's colors, and a round Play button with
  Shuffle and a heart.
- A **player floats at the bottom** while music plays, with the cover, a seek line, volume, lyrics and the queue. Click it for
  **Now Playing**: Up next, large Lyrics (they follow the song when the file has times) and Related.
- **Right-click** a song, album or artist to play it next, add it to the queue or a playlist (or start a new one right there),
  start a radio from it, or go to its album or artist.
- The play, pause, next and previous keys on your keyboard work while Khylo is the window in front. Starting a movie, Khylo TV
  or Live TV stops the music first.
- In Now Playing: Space pauses, Left and Right move 10 seconds, Up and Down change the volume, **M** mutes, **S** shuffles,
  **R** repeats and Esc closes it.

## Settings

Open **Settings** from the sidebar or with **Ctrl+,**.

- **Account:** switch profile, your server (the head of the household can change it) and **Sign out** (head of the household
  only; your other devices stay signed in).
- **Playback:** skip intros, play the next episode, streaming quality.
- **Appearance:** **Reduce motion** stops the slow zoom on the big pictures and stops Home changing its featured title by itself.
- **Updates:** see below.
- **Approve a code** and **Sign in another device:** let another device in with a code, or show a QR code for a phone to scan.
  Kids profiles don't offer these.
- **About:** the version and the license. Khylo is free software under the GNU General Public License, version 2.

## Updating

The installed Khylo for Windows updates itself. Open **Settings, Updates**: it looks at Khylo's release page now and then and tells you when a
newer build is out, with what's new. Nothing installs until you press **Update now**; Khylo first checks that Khylo signed the
download, then Windows asks for permission, the update installs and Khylo opens again. Turn off **Check for updates
automatically** to stop the checks, and turn off **Include test builds** to hear only about finished releases.

You can also install a newer installer over the old one by hand. Your server and sign-in are kept.

## Keyboard shortcuts

| Key | What it does |
| --- | --- |
| Ctrl+K (or Ctrl+F) | Search and go anywhere |
| Alt+Left, Alt+Right | Back, forward |
| Alt+Home | Home |
| Ctrl+B | Fold or open the sidebar |
| Ctrl+, | Settings |
| F11 | Full screen |
| Media keys | Play, pause, next, previous and stop for music |

While watching, see the table under [Watching](#watching).

## If something doesn't work

- **Windows says it protected your PC when you open the installer:** the installer isn't signed yet. Click **More info**, then
  **Run anyway**.
- **Khylo can't find your server:** this PC and the server must be on the same network. Check that the server is running,
  or type its address. Away from home, see [away from home](remote-access.md).
- **"Trust this server?" appears:** your server's certificate isn't from an authority Windows knows, which is normal for one
  you made yourself. Check the fingerprint and choose **Trust this server**.
- **Videos keep stopping to load:** lower **Streaming quality** in Settings, Playback.
- **The wrong sign-in or a forgotten password:** see [signing in](sign-in.md).
- **Live TV says it's slow to answer:** Khylo tries again by itself a few times. If it keeps failing, check that your TV
  service works on the server.
- **Uninstall:** **Settings, Apps, Khylo, Uninstall** in Windows (the portable copy has nothing to uninstall: delete its folder).
- More help: [troubleshooting](troubleshooting.md).

The code for this app is in the [khylo-desktop](https://github.com/khylo-org/khylo-desktop) repository.
