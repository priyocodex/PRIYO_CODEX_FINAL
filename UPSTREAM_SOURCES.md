# Bundled Termux sources

This source snapshot vendors the Termux components needed by PRIYO CODEX so the APK workflow does not depend on
fetching moving upstream branches or on Git submodule gitlink metadata being present in a ZIP export.

## Included components

- `termux-am/`: copied from the user-supplied `TermuxAm-master.zip` (`https://github.com/termux/TermuxAm`).
  The custom Gradle wrapper reads `termux-am/app/src/main`.
- `termux-terminal-emulator/terminal-emulator/`: copied from the `terminal-emulator/` directory in the user-supplied
  `termux-app-master.zip` (`https://github.com/termux/termux-app`).
  The custom Gradle wrapper compiles its Java sources and native `jni/Android.mk`.

## Revision note

The supplied GitHub branch ZIP files do not contain Git commit metadata. Their exact commit SHAs therefore cannot be
verified from these archives. These are bundled source snapshots, not proof of the exact historical submodule gitlinks.
The build workflows validate and use the included files; they do not clone upstream `master` or run `git submodule update`.

For a future reproducible upstream refresh, obtain commit-pinned archives, record each full commit SHA here, and verify
the source against the custom Gradle wrappers before replacing these directories.

## Licensing

Upstream license and attribution files are retained alongside the bundled source:
- `termux-am/LICENSE`
- `termux-terminal-emulator/LICENSE.md`
- `termux-terminal-emulator-build/LICENSE-APACHE-2.0.txt`

Do not remove these files when redistributing the project.
