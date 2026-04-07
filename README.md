# Vivaldi Profiles CLI (Custom Fork)

A customized version of [vivaldi-profiles-cli](https://github.com/wfurphy/vivaldi-profiles-cli) with added features for managing multiple Vivaldi browser instance profiles from the command line.

## What's New (vs. original)

- **Interactive profile selector** - Run `vpcli` without arguments to get an arrow-key navigable menu with type-to-filter
- **Template-based new profiles** - New profiles are automatically copied from `Default-template` instead of being empty
- **Bookmark folder sync** - Sync specific bookmark folders (e.g. "Microsoft") from your template to all profiles with `vpcli -s`
- **Zsh tab-completion** - Tab-complete profile names and flags

## Prerequisites

- macOS or Linux with bash
- [Vivaldi](https://vivaldi.com) browser
- Python 3 (for bookmark sync feature)

## Installation

### 1. Install the script

```bash
cp vpcli.sh /usr/local/bin/vpcli
chmod 755 /usr/local/bin/vpcli
```

### 2. Install zsh tab-completion (optional)

```bash
mkdir -p ~/.zsh/completions
cp _vpcli ~/.zsh/completions/_vpcli
```

Add to your `~/.zshrc` if not already there:

```bash
fpath=(~/.zsh/completions $fpath)
autoload -Uz compinit
compinit
```

### 3. Configure (if needed)

Edit the Configuration section at the top of `/usr/local/bin/vpcli`:

| Variable | Description | Default (macOS) |
|---|---|---|
| `vpcli_path` | Where profiles are stored | `~/Library/Application Support/Vivaldi-Profiles` |
| `vpcli_default` | Vivaldi's own default profile location | `~/Library/Application Support/Vivaldi` |
| `vpcli_template_name` | Template profile name for new profiles | `Default-template` |

For Linux, uncomment the Linux paths and comment out the macOS ones.

## Usage

### Interactive selector

```bash
vpcli
```

Opens an interactive menu:
- **Arrow keys** to navigate up/down
- **Type** to filter profiles by name
- **Backspace** to clear filter
- **Enter** to open selected profile
- **Escape** to cancel
- **?** to show help

### Open a specific profile

```bash
vpcli "Profile Name"
```

If the profile doesn't exist, it will be created from `Default-template` (if it exists) or as an empty profile.

### Tab completion

```bash
vpcli Eng<TAB>       # Completes to matching profiles
vpcli -<TAB>         # Shows available flags
```

### List all profiles

```bash
vpcli -l
```

### Sync bookmark folders

```bash
vpcli -s
```

Syncs configured bookmark folders from `Default-template` to all other profiles. On first run, creates a config file at:

```
~/Library/Application Support/Vivaldi-Profiles/.vpcli/sync_folders
```

Edit this file to configure which bookmark folders to sync (one folder name per line):

```
Microsoft
My Tools
Shared Links
```

Lines starting with `#` are ignored.

### Other flags

| Flag | Description |
|---|---|
| `-l` | List all profiles |
| `-s` | Sync bookmark folders from template |
| `-n` | No New mode - don't create profile if it doesn't exist |
| `-d` | Set a profile as default |
| `-c <source>` | Copy source profile to target profile |

### Examples

```bash
vpcli -c Default-template "New Client"    # Copy template to new profile
vpcli -n "Existing Only"                  # Error if profile doesn't exist
vpcli -d "My Main Profile"               # Set as default (quit Vivaldi first)
```

## Migrating Existing Vivaldi Profiles

If you already have multiple profiles in Vivaldi's built-in profile system, they are stored as `Default`, `Profile 1`, `Profile 2`, etc. inside `~/Library/Application Support/Vivaldi/`.

To see what your profiles are named:

```bash
python3 -c "
import json
with open('$HOME/Library/Application Support/Vivaldi/Local State') as f:
    data = json.load(f)
for k, v in data.get('profile',{}).get('info_cache',{}).items():
    print(f\"{k} -> {v.get('name','unknown')}\")
"
```

Each vpcli profile is a complete standalone `user-data-dir`, so migrating requires copying the entire Vivaldi directory and replacing `Default/` with the specific profile folder. This is a one-time operation per profile.

## File Structure

```
~/Library/Application Support/Vivaldi-Profiles/
├── .vpcli/
│   ├── default              # Name of current default profile
│   ├── sync_folders         # Bookmark folders to sync (one per line)
│   └── temp/                # Temporary files for default switching
├── Default-template/        # Template for new profiles
│   └── Default/
│       └── Bookmarks        # Source of truth for synced bookmark folders
├── Client A/
│   └── Default/
├── Client B/
│   └── Default/
└── ...
```

## Credits

Based on [vivaldi-profiles-cli](https://github.com/wfurphy/vivaldi-profiles-cli) by Will Furphy (MIT License).
