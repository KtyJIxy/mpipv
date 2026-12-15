# mPiPv

mPiPv is a Picture-in-Picture-centric player for older Android devices, built on libmpv. It is a fork of [mpv-android](https://github.com/mpv-android/mpv-android) (MIT licensed) that carries over the features of PlusPlayPiP, itself a fork of PlusPlay. Because it plays on libmpv, it decodes video in software when the phone has no hardware decoder for it (for example HEVC 10-bit).

Changes on top of mpv-android:

* Recent list on the start screen, with full file names and playback progress
* Resume from the last position by default
* Player chips that show the current audio track, subtitles, speed and picture fit, each opening a list of choices
* Big centre play button with -10 / +10 s
* Fit / crop / stretch and aspect ratio choices
* Audio-only button
* Adaptive subtitle size: the biggest size that fits in a few lines, with separate limits for full screen and Picture-in-Picture
* Two Picture-in-Picture sizes, normal and wide
* Dark emerald theme and icon

The original mpv-android description follows. All credit for the player itself goes to the mpv and mpv-android authors.

---

# mpv for Android

[![Build Status](https://github.com/mpv-android/mpv-android/actions/workflows/build.yml/badge.svg?branch=master)](https://github.com/mpv-android/mpv-android/actions/workflows/build.yml)

mpv-android is a video player for Android based on [libmpv](https://github.com/mpv-player/mpv).

## Features

* Hardware and software video decoding
* Gesture-based seeking, volume/brightness control and more
* libass support for styled subtitles
* Secondary (or dual) subtitle support
* High-quality rendering with advanced settings (scalers, debanding, interpolation, ...)
* Play network streams with the "Open URL" function
* Background playback, Picture-in-Picture, keyboard input supported

### Library?

mpv-android is **not** a library/module (AAR) you can import into your app.

If you'd like to use libmpv in your app you can use our code as inspiration.
The important parts are [`MPVLib`](app/src/main/java/is/xyz/mpv/MPVLib.kt), [`BaseMPVView`](app/src/main/java/is/xyz/mpv/BaseMPVView.kt) and the [native code](app/src/main/jni/).
Native code is built by [these scripts](buildscripts/).

## Downloads

You can download mpv-android from the [Releases section](https://github.com/mpv-android/mpv-android/releases) or

[<img src="https://play.google.com/intl/en_us/badges/images/generic/en-play-badge.png" alt="Get it on Google Play" height="80">](https://play.google.com/store/apps/details?id=is.xyz.mpv)

[<img src="https://fdroid.gitlab.io/artwork/badge/get-it-on.png" alt="Get it on F-Droid" height="80">](https://f-droid.org/packages/is.xyz.mpv)

**Note**: Android TV is supported, but only available on F-Droid or by installing the APK manually.

## Building from source

Take a look at the [README](buildscripts/README.md) inside the `buildscripts` directory.

Some other documentation can be found at this [link](http://mpv-android.github.io/mpv-android/).
