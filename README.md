# suq

A keyboard-driven speaker queue for meetings, built with raylib.

People with fewer turns are placed ahead of those with more.
Sub-motions open a nested queue with its own turn counts; closing one returns to the queue above.

## Build

raylib is vendored as a git submodule and built from source on the first run.

```sh
git submodule update --init
./build.sh      # builds build/suq
./test.sh       # queue logic tests, no window needed
```

Remove `build/raylib` to rebuild raylib after updating the submodule.

On Windows, run the scripts from an MSYS2 UCRT64 shell with mingw-w64-ucrt-x86_64-gcc installed (`CC=gcc ./build.sh`).

## Install

```sh
./install.sh      # build and install as a desktop app
./install.sh -u   # uninstall
```

On macOS this creates `/Applications/Suq.app` (set `$APPDIR` to install elsewhere).
On Linux and BSD it installs `~/.local/bin/suq` and a `suq.desktop` launcher entry
(set `$PREFIX` to change `~/.local`).
raylib is linked statically, so the app depends only on libraries that ship with the OS;
the script refuses to install a binary that links anything else.

## Use

|Key                    |Action                                                                                               |
|-----------------------|-----------------------------------------------------------------------------------------------------|
|`Enter`                |Add the highlighted suggestion, or what you typed                                                    |
|`Shift+Enter`          |Add exactly what you typed                                                                           |
|`Tab` / `→`            |Complete the name                                                                                    |
|`Space` (empty prompt) |End this turn and call the next speaker                                                              |
|`↑` `↓` (empty prompt) |Select someone waiting; `Enter` gives them the floor, `Backspace` removes them, `Shift+↑↓` moves them|
|`Cmd+]` / `Cmd+[`      |Open / close a sub-motion                                                                            |
|`Cmd+Z` / `Shift+Cmd+Z`|Undo / redo                                                                                          |
|`Cmd+D`                |Stop suggesting the highlighted name                                                                 |
|`Cmd+R`                |Start fresh                                                                                          |
|`Cmd+=` / `Cmd+-`      |Zoom                                                                                                 |
|`Cmd+F`                |Full screen                                                                                          |
|`?`                    |All keys                                                                                             |

Use `Ctrl` instead of `Cmd` on Linux and Windows.

State is saved after every change to `~/Library/Application Support/suq/`
(`$XDG_STATE_HOME/suq` on Linux, `%APPDATA%\suq` on Windows), or to the path in
`$SUQ_STATE`. `$SUQ_FONT` and `$SUQ_FONT_MONO` override the fonts.
