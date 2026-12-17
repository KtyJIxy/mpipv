# mPiPv

mPiPv is a Picture-in-Picture-centric video player for older Android phones, built on [libmpv](https://github.com/mpv-player/mpv). It is a fork of [mpv-android](https://github.com/mpv-android/mpv-android) (MIT licensed) that carries over the features of PlusPlayPiP, which is itself a fork of [PlusPlay](https://github.com/kmfoysal06/plus-play). Because it plays with libmpv, it can decode video in software when a phone has no hardware decoder for it (for example 10-bit HEVC).

<p align="center">
  <img src="https://raw.githubusercontent.com/KtyJIxy/mpipv/readme-media/full-screen.png" width="640" alt="Full screen playback with subtitles">
</p>

## Features

* **Picture-in-Picture** in two sizes: normal (follows the shape of the video) and wide, switched with a button in the window
* **Adaptive subtitles**: every subtitle is shown as large as fits in a few lines (two by default), with separate limits for full screen and Picture-in-Picture, so they stay readable in a tiny window. Fixed sizes can be used instead
* Subtitle size, delay and external subtitle files from one menu
* **Recent list** on the start screen with thumbnails and progress; videos opened from other apps appear there too
* Resumes where you stopped, and remembers the audio track, subtitles, delays and picture fit for each video
* Chips on the player for audio, subtitles, speed, picture fit and decoder; tap to choose, long-press to cycle
* Fit, crop, stretch and fixed aspect ratios; big play button with -10 / +10 s
* Audio-only button that keeps playing in the background
* Everything libmpv offers: ASS subtitles, many formats, network streams, gestures, secondary subtitles

|  |  |  |
|---|---|---|
| <img src="https://raw.githubusercontent.com/KtyJIxy/mpipv/readme-media/controls.png" width="330" alt="Player controls"> | <img src="https://raw.githubusercontent.com/KtyJIxy/mpipv/readme-media/subtitle-menu.png" width="330" alt="Subtitle menu"> | <img src="https://raw.githubusercontent.com/KtyJIxy/mpipv/readme-media/start-screen.png" width="150" alt="Start screen with the recent list"> |
| Player controls | Subtitle menu | Start screen |

<p align="center">
  <img src="https://raw.githubusercontent.com/KtyJIxy/mpipv/readme-media/pip-normal.png" width="340" alt="Picture-in-Picture, normal size">
  <img src="https://raw.githubusercontent.com/KtyJIxy/mpipv/readme-media/pip-wide.png" width="340" alt="Picture-in-Picture, wide size">
</p>
<p align="center">Picture-in-Picture: normal and wide, with subtitles fitted to the window</p>

<sub>Sample video: <a href="https://peach.blender.org/">Big Buck Bunny</a>, © Blender Foundation, CC BY 3.0. Pictures made on an Android emulator.</sub>

## Download

mPiPv is not available on F-Droid or Google Play. Download the APK from the [Releases page](https://github.com/KtyJIxy/mpipv/releases), copy it to your phone and open it. Android will ask you to allow installing apps from this source.

Pick the file for your phone: most phones made in the last several years need the **arm64-v8a** one; older 32-bit phones need **armeabi-v7a**. If you are unsure, the universal file works on both but is larger. The app needs Android 6.0 or newer; Picture-in-Picture needs Android 8.0 or newer.

The APKs are not published through a store, so updates are not delivered automatically: install the newer file over the old one. If Android refuses because the signature differs (this can happen between test builds and releases), uninstall the old version first.

## Building from source

Take a look at the [README](buildscripts/README.md) inside the `buildscripts` directory. The native libraries are built by the scripts there, and the GitHub workflow in this repository builds debug APKs for both phone architectures on every push.

## Credits and license

* [mpv](https://mpv.io) and [libmpv](https://github.com/mpv-player/mpv) by the mpv developers
* [mpv-android](https://github.com/mpv-android/mpv-android) by the mpv-android authors, on which this app is based
* [PlusPlay](https://github.com/kmfoysal06/plus-play) and PlusPlayPiP, whose Picture-in-Picture and adaptive subtitle ideas were carried over

Released under the MIT license, the same as mpv-android. See [LICENSE](LICENSE).
