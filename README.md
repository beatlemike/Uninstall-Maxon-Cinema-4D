<img src="Uninstall%20Cinema%204D%20Icon.png" alt="Uninstall Cinema 4D" width="128">

# Uninstall Maxon Cinema 4D
![platform][platform-Jamf-shield] ![language][language-zshell-shield]

**macOS** script for use in **Jamf** that removes Cinema 4D and all associated Maxon support files from a Mac computer.

---

## Overview

| Script | Quits Running App | Removes App Bundles | Removes System Files | Removes Per-User Files | Logs to File |
|--------|--------------------|-----------------------|-----------------------|--------------------------|--------------|
| [Uninstall Maxon Cinema 4D.zsh](Uninstall%20Maxon%20Cinema%204D.zsh) | ✅ | ✅ | ✅ | ✅ | ✅ |

---

## Table of Contents

- [What It Does](#what-it-does)
- [Where It Looks](#where-it-looks)
- [How It Works](#how-it-works)
- [Usage](#usage)
- [Notes for Developers](#notes-for-developers)

---

## What It Does

- Stops any running Cinema 4D processes
- Removes Cinema 4D application bundles from `/Applications`
- Removes system-wide Maxon support and preference files
- Removes per-user Maxon preferences, caches, and logs for every local user profile

---

## Where It Looks

**System-level paths:**
- `/Applications/Maxon Cinema 4D*`
- `/Applications/MAXON*`
- `/Library/Application Support/Maxon*`
- `/Library/Preferences/Maxon*`

**User paths (every local user profile):**
- `~/Library/Application Support/Maxon*`
- `~/Library/Preferences/Maxon*`
- `~/Library/Preferences/net.maxon.cinema4d*`
- `~/Library/Caches/net.maxon.cinema4d*`
- `~/Library/Caches/Maxon*`
- `~/Library/Logs/Maxon*`

**Log file:**
```
~/Library/Logs/ORG/Uninstall Maxon Cinema 4D <date>.log
```

---

## How It Works

1. **Stop running processes**
   - Kills `Cinema 4D` and `CINEMA 4D Lite` if either is running

2. **Remove application bundles**
   - Deletes any matching Maxon Cinema 4D app bundles from `/Applications`

3. **Remove system-wide support files**
   - Deletes Maxon's system-wide Application Support and Preferences folders

4. **Remove per-user support files**
   - Loops through every local user profile under `/Users` and deletes their Maxon preferences, caches, and logs

---

## Usage

Intended to be deployed as a Jamf policy:

- Must be run as root
- Scoped to any Mac computer that needs Cinema 4D removed
- No special requirements — no logged-in user or third-party tooling needed

---

## Notes for Developers

- Uses zsh's `(N)` (nullglob) qualifier on every glob so the script doesn't abort with "no matches found" when Cinema 4D or Maxon support files aren't present
- `found_something` tracks whether anything was actually removed, and drives whether the closing banner reports success or "nothing found"
- Uses the standard logging template (`logMe` / `logSuccess` / `logWarn` / `logError` / `exitScript`)

[platform-Jamf-shield]: https://img.shields.io/badge/platform-Jamf-blue
[language-zshell-shield]: https://img.shields.io/badge/language-zshell-green