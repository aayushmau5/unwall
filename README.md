# Wallsplash

Periodically change your desktop's wallpaper from unsplash.

# Commands

## Load and start the daemon

```bash
launchctl load ~/Library/LaunchAgents/com.wallsplash.plist
```

## To stop and unload

```bash
launchctl unload ~/Library/LaunchAgents/com.wallsplash.plist
```

## Check if it's running

```bash
launchctl list | grep wallsplash
```

## Check logs

```bash
tail -f /tmp/wallsplash.log
```
