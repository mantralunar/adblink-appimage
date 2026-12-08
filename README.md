# adbLink AnyLinux AppImage

Unofficial x86-64 AppImage of [Jocala's adbLink v8.3](https://github.com/Jocala/adblink/releases/tag/v8.3).
The build compiles adbLink from the upstream tag, checks its commit, and packages
it using [PkgForge's AnyLinux AppImage template](https://github.com/pkgforge-dev/TEMPLATE-AppImage)
with quick-sharun and uruntime.

## Build on GitHub

1. Copy these files into the root of a GitHub repository. Include the hidden
   `.github` directory and preserve the executable permissions on the two shell scripts.
2. Push to GitHub. The **Build AnyLinux AppImage** workflow runs on pushes and
   pull requests. You can also run it manually from the **Actions** tab.
3. Open the completed run and download the `adblink-anylinux-x86_64` artifact.
   It contains the AppImage, matching adbLink source and SHA-256 checksums.

## Run on Linux

Unzip the artifact and run:

```sh
sha256sum -c SHA256SUMS
chmod +x adblink-8.3-anylinux-x86_64.AppImage
./adblink-8.3-anylinux-x86_64.AppImage
```

For a launch without FUSE, add `--appimage-extract-and-run`. USB connections
depend on your host's Android USB permissions.

## Build details

The workflow uses PkgForge's Arch Linux container and AnyLinux setup action.
The dependency script then installs PkgForge’s LLVM-free Mesa OpenGL package.
For a local container build, use the same image, set up the AnyLinux tools
from that action, then run `./get-dependencies.sh` and `./make-appimage.sh`.
Output goes to `dist/`.

The build runs upstream's CTest suite with Qt's offscreen platform. It then
checks the bundled ADB executable and starts the AppImage under Xvfb with a
temporary home directory to check SQLite initialization.

To update adbLink, change both `source_tag` and `source_commit` in
`make-appimage.sh`. The Arch packages and AnyLinux tool downloads follow the
build environment and its setup action.

adbLink is licensed under GPLv3. The AppImage includes its upstream license,
and CI supplies the corresponding adbLink source archive alongside the binary.
