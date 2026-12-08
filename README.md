# adbLink AnyLinux AppImage

Unofficial x86-64 AppImages for stable [Jocala adbLink releases](https://github.com/Jocala/adblink/releases).
The workflow builds each detected version from its source tag using
[PkgForge’s AnyLinux AppImage template](https://github.com/pkgforge-dev/TEMPLATE-AppImage).

## Publish on GitHub

1. Copy these files to the default branch of your packaging repo, including
   `.github` and the executable permissions on both shell scripts.
2. Run **Publish upstream adbLink release** from the **Actions** tab to do the
   first check immediately. The workflow also checks every six hours.
3. Download the AppImage, source archive and checksums from your repo’s **Releases** page.

Each check looks at the latest stable upstream release. It builds only if your
repo has yet to publish the matching tag. Pushes and pull requests do not
trigger builds. Older releases are skipped if upstream publishes multiple
versions between checks. The release tag in this repository identifies the
packaging revision. The release notes record the exact upstream source commit.

GitHub may disable scheduled workflows in public repositories after 60 days
without activity. Re-enable the workflow in **Actions** if that happens.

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
from that action, then run `./get-dependencies.sh` and `./make-appimage.sh v8.3` (or supply another stable upstream tag).
Output goes to `dist/`.

The build runs upstream's CTest suite with Qt's offscreen platform. It then
checks the bundled ADB executable and starts the AppImage under Xvfb with a
temporary home directory to check SQLite initialization.

adbLink is licensed under GPLv3. The AppImage includes its upstream license,
and CI supplies the corresponding adbLink source archive alongside the binary.
