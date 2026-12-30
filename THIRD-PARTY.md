# Third-party software

The app contains the separate command line program `scanimage` in `Contents/Resources/sane`. The app starts it as its own process.

| Component | Version | Licence | Source |
|---|---|---|---|
| SANE backends (`scanimage`, backend `xerox_mfp`) | 1.4.0, unmodified | GPL-2.0-or-later, libraries with the SANE exception | <https://gitlab.com/sane-project/backends> |
| libusb (statically linked into `scanimage`) | 1.0.30, unmodified | LGPL-2.1-or-later | <https://github.com/libusb/libusb> |
| libjpeg (statically linked into `scanimage`) | 10, unmodified | IJG licence | <https://ijg.org> |

This software is based in part on the work of the Independent JPEG Group.

The licence texts are in the same folder of the app. The complete source archives are attached to every release, and `scripts/build-sane.sh` rebuilds the program from them.
