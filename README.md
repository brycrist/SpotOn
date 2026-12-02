# SpotOn

SpotOn is a small Swift program that stops the Play/Pause key from launching Apple Music on macOS. It listens for the Apple Music launch notification and immediately quits the application, then opens the Spotify desktop app.

## Limits

- Apple Music flashes for a moment. SpotOn can only quit Apple Music after it starts.
- Spotify opens but does not gain control from media keys until you click play in Spotify once.
- You cannot use Apple Music while SpotOn runs. Stop SpotOn first. See "Stop and restart".

## Files

Keep these two files together in `~/SpotOn`:

| File                 | Purpose                                    |
| -------------------- | ------------------------------------------ |
| `SpotOn.swift`       | The source code.                           |
| `local.spoton.plist` | The launchd job that runs SpotOn at login. |

## Requirements

- macOS on Apple silicon.
- Xcode Command Line Tools, for `swiftc`. To install them, run `xcode-select --install`.
- The Spotify desktop app. Its bundle ID must be `com.spotify.client`. To check, run `mdfind "kMDItemCFBundleIdentifier == 'com.spotify.client'"`. If it prints nothing, change `spotifyBundleID` in `SpotOn.swift`.

## Install

Copy the `SpotOn` folder to `~/SpotOn` on the Mac. Then run these steps.

### 1. Build

```bash
mkdir -p ~/.local/bin
```

```bash
cd ~/SpotOn && swiftc -O -o ~/.local/bin/SpotOn SpotOn.swift
```

The build prints nothing when it works.

### 2. Fix the path in the plist

The plist holds an absolute path to the binary, and launchd does not expand `~`. The path in the folder was written for one user name. This command copies the plist into place with the correct path for the current user:

```bash
sed "s|__HOME__|$HOME|" ~/SpotOn/local.spoton.plist > ~/Library/LaunchAgents/local.spoton.plist
```

Check the result:

```bash
plutil -lint ~/Library/LaunchAgents/local.spoton.plist
```

Expected: `OK`.

### 3. Start

```bash
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.spoton.plist
```

It prints nothing when it works. SpotOn now runs, and it starts at each login.

If `~/Library/LaunchAgents` does not exist, create it first with `mkdir -p ~/Library/LaunchAgents`.

## Stop and restart

Stop SpotOn. Do this before you open Music on purpose:

```bash
launchctl bootout gui/$(id -u)/local.spoton
```

Start it again:

```bash
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.spoton.plist
```

Killing the process is not enough, because `KeepAlive` restarts it. Use `bootout`.

## Uninstall

```bash
launchctl bootout gui/$(id -u)/local.spoton
```

```bash
rm ~/Library/LaunchAgents/local.spoton.plist ~/.local/bin/SpotOn
```

Delete `~/spoton` if you do not need the source.

## Change the code

1. Run the `bootout` command.
2. Edit `~/spoton/SpotOn.swift`.
3. Run the build command in "Install", step 1.
4. Run the `bootstrap` command.

## Troubleshooting

| Symptom                                                       | Action                                                                                                                                  |
| ------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| Music still opens and stays open                              | Run `pgrep -il spoton`. If it prints nothing, run the `bootstrap` command.                                                              |
| `bootstrap` fails with an Input/output error                  | The job may already be loaded. Run `bootout`, then `bootstrap`. If it still fails, check the path in the installed plist.               |
| `swiftc` fails with "unable to load standard library"         | Run `ls /Library/Developer/CommandLineTools/SDKs`. Add `-sdk /Library/Developer/CommandLineTools/SDKs/<name>.sdk` to the build command. |
| Spotify does not open                                         | Check the bundle ID. See "Requirements".                                                                                                |
| Spotify opens but Play/Pause does nothing                     | Click play in Spotify once.                                                                                                             |
| It stopped working after a macOS or Command Line Tools update | Rebuild, then run `bootout` and `bootstrap`.                                                                                            |
