#!/usr/bin/env bash

#|---------------------------------------------------------------------------------------------------->
#| Vivaldi Profiles CLI v0.1.5
#|
#| A command-line utility for managing multiple instance profiles in Vivaldi browser.
#| Author: Will Furphy
#| GitHub: https://github.com/wfurphy/vivaldi-profiles-cli
#| Vivaldi: https://vivaldi.com
#|---------------------------------------------------------------------------------------------------->
#| MIT License
#|
#| Copyright (c) 2017 Will Furphy
#|
#| Permission is hereby granted, free of charge, to any person obtaining a copy
#| of this software and associated documentation files (the "Software"), to deal
#| in the Software without restriction, including without limitation the rights
#| to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
#| copies of the Software, and to permit persons to whom the Software is
#| furnished to do so, subject to the following conditions:
#|
#| The above copyright notice and this permission notice shall be included in all
#| copies or substantial portions of the Software.
#|
#| THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
#| IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
#| FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
#| AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
#| LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
#| OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
#| SOFTWARE.

#|---------------------------------------------------------------------------------------------------->
#| Configuration
#|---------------------------------------------------------------------------------------------------->

#|---------------------------------------------------------------->
#| Profile Path
#| Where you would like this tool to store your profiles
#|---------------------------------------------------------------->
# Uncomment one or write in your own fully qualified custom path
# Dropbox on MacOS ( WARNING: Potential performance issues. )
#vpcliPath="${HOME}/Dropbox/Vivaldi-Profiles"
# MacOS
vpcli_path="${HOME}/Library/Application Support/Vivaldi-Profiles"
# Linux
#vpcliPath="${HOME}/.config/vivaldi-profiles"

#|---------------------------------------------------------------->
#| Default Vivaldi Profile
#| Where Vivaldi loads your default profile from (the only one it has)
#|---------------------------------------------------------------->
# Uncomment one or write in your own fully qualified custom path
# MacOS
vpcli_default="${HOME}/Library/Application Support/Vivaldi"
# Linux
#VCLI_CSOURCE="${HOME}/.config/vivaldi"

#|---------------------------------------------------------------->
#| Template Profile
#| The profile used as template for new profiles and bookmark sync
#|---------------------------------------------------------------->
vpcli_template_name="Default-template"

#| End Configuration
#|---------------------------------------------------------------------------------------------------->


#| THINGS TODO ::>
#|---------------------------------------------------------------->
# TODO> Finish -b? Backup feature
# TODO> Improve changing default profile process
# TODO> Add -v Verbose mode
# TODO> Add -s Silent mode (Success is silent anyway, as it should be for *nix commands. Silent will provide complete blackout for use with other scripts / apps)
# TODO> Add -q Quit Options
# TODO> Add -p? --prefs? Alter default settings via CLI
# TODO> Dropbox: Asses viability of restricting to profile files and not have entire prefs and cache for instance in Dropbox

function displayHelp {
    echo $''
    echo $'\e[1;36m::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::> \e[0m'
    echo $'\e[1;36m:: Vivaldi Profiles CLI :: \e[0m\e[1mUseage and Options (RTFM) \e[1;36m:::>\e[0m                                           \e[1;36mv0.1.5 \e[0m'
    echo $'\e[1;36m::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::> \e[0m'
    echo $''
    echo $''
    echo $'\e[1;36mDescription :::>'
    echo $''
    echo $'             \e[0mA command-line utility for managing multiple instance profiles in Vivaldi browser.'
    echo $'             \e[0mOpens a new instance of Vivaldi using the target profile. If the target does not'
    echo $'             \e[0mexist a new profile will be created and opened in Vivaldi.'
    echo $''
    echo $'             \e[1mhttps://github.com/wfurphy/vivaldi-profiles-cli  \e[0m|  \e[0m\e[1mhttps://vivaldi.com\e[0m'
    echo $''
    echo $''
    echo $'\e[1;36mSynopsis :::>'
    echo $''
    echo $'             \e[0m\e[1mvpcli \e[0m\e[4mprofile\e[0m'
    echo $'             \e[0m\e[1mvpcli \e[0m[ \e[1m-l\e[0m ] \e[0m[ \e[0m[ \e[1m-n\e[0m ] [ \e[1m-d \e[0m] [ \e[1m-c\e[0m \e[4msource\e[0m ] \e[4mprofile\e[0m \e[0m]'
    echo $''
    echo $'   \e[0m\e[4mprofile\e[0m   The name of your profile. (required, case sensitive)'
    echo $'             \e[0mA new profile will be created if the requested one does not exist.'
    echo $''
    echo $''
    echo $'\e[1;36mOptions :::>'
    echo $''
    echo $'   \e[0m\e[1m-l        List: \e[0mShows a list of all of your existing profiles.'
    echo $''
    echo $'   \e[0m\e[1m-s        Sync: \e[0mSyncs bookmark folders from Default-template to all profiles.'
    echo $'             \e[0mFolders to sync are configured in .vpcli/sync_folders (one per line).'
    echo $''
    echo $'   \e[0m\e[1m-n        No New Mode: \e[0mChanges the default behaviour. The target profile will NOT'
    echo $'             \e[0mbe created if it does not exist and an error will be thrown.'
    echo $''
    echo $'   \e[0m\e[1m-d        Set Default: \e[0mMake the specified profile your default profile.'
    echo $''
    echo $'   \e[0m\e[1m-c \e[0m\e[4msource\e[0m'
    echo $'             \e[1mCopy Profile: \e[0mMakes a complete copy of the source profile under the target profile.'
    echo $'             \e[0mConfirmation is required to overwrite existing profiles. Providing \e[4mdefault\e[0m as'
    echo $'             \e[0mthe source will copy from the default Vivaldi location.'
    echo $''
    echo $'\e[1;36m::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::> \e[0m'
    echo $''
    exit
}

function errorExit {
    echo $'\e[91mERROR::> ' "$1" $'\e[0m' 1>&2
    exit 1
}

function sendWarning {
    echo $'\e[93mWARNING::> ' "$1" $'\e[0m' 1>&2
}

function isDefault {
    [ "${1}" == "${vpcli_config_default}" ] && echo "1"
}

function listProfiles {
    local default_text=""
    local profile_text=""
    echo $''
    echo $'\e[1;36m::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::> \e[0m'
    echo $'\e[1;36m:: Vivaldi Profiles CLI :: \e[0m\e[1mProfiles List \e[1;36m:::>\e[0m'
    echo $'\e[1;36m::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::> \e[0m'
    echo $''
    echo $''
    for f in "${vpcli_path}/"*
    do
        local profile_name="${f##/*/}"
        [[ -d "$f" ]] && profile_text=$'\e[1m'"${profile_name}"$'\e[0m'
        if [[ $(isDefault "${profile_name}") == "1" ]]; then
            default_text="default"
            profile_text=$'\e[1;36m'"${profile_name}"$'\e[0m'
        fi
        echo ":: ${profile_text}   ${default_text}"
    done
    echo $''
    echo $'\e[1;36m::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::> \e[0m'
    echo $''
    exit 0
}

function copyProfile() {
    [[ -d "${1}" ]] || errorExit "Cannot copy profile. ${1} does not exist or is not a directory."

    if [[ -d "${2}" ]]; then
        read -p $'\e[93mWARNING::> '"Profile ${2} will be overwritten by ${1}. Are you sure? [y/n]"$'\e[0m ' -n 1 -r
        if [[ ! "${REPLY}" =~ ^[Yy]$ ]]; then
            echo $'\n'
            exit 0
        fi
    fi
    echo $'\n'

    if [[ ${vpcli_no_new} -eq 0 ]]; then
        rsync -a "${1}/" "${2}/" || errorExit "Copying ${1} to ${2} FAILED";
    else
        errorExit "[ -n ] No New mode activated and ${vpcli_profile} doesn't exist!"
    fi
}

function syncBookmarks() {
    local sync_config="${vpcli_path}/.vpcli/sync_folders"
    local template_bookmarks="${vpcli_path}/${vpcli_template_name}/Default/Bookmarks"

    #| Create sync_folders config with Microsoft as default if it doesn't exist
    if [[ ! -f "${sync_config}" ]]; then
        mkdir -p "${vpcli_path}/.vpcli"
        echo "Microsoft" > "${sync_config}"
        echo "Created ${sync_config} with default folder: Microsoft"
        echo "Edit this file to add/remove folders to sync (one per line)."
    fi

    [[ ! -f "${template_bookmarks}" ]] && errorExit "Template bookmarks not found at ${template_bookmarks}"

    #| Read folder names to sync
    local sync_folders=()
    while IFS= read -r line; do
        [[ -n "${line}" && ! "${line}" =~ ^# ]] && sync_folders+=("${line}")
    done < "${sync_config}"

    [[ ${#sync_folders[@]} -eq 0 ]] && errorExit "No folders configured in ${sync_config}"

    echo $''
    echo $'\e[1;36m::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::> \e[0m'
    echo $'\e[1;36m:: Vivaldi Profiles CLI :: \e[0m\e[1mSync Bookmarks \e[1;36m:::>\e[0m'
    echo $'\e[1;36m::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::> \e[0m'
    echo $''
    echo "Template: ${vpcli_template_name}"
    echo "Syncing folders: ${sync_folders[*]}"
    echo $''

    #| Use python3 to merge bookmark folders
    python3 - "${template_bookmarks}" "${vpcli_path}" "${vpcli_template_name}" "${sync_folders[@]}" << 'PYEOF'
import json, sys, os, shutil

template_bookmarks_path = sys.argv[1]
profiles_dir = sys.argv[2]
template_name = sys.argv[3]
sync_folder_names = sys.argv[4:]

def find_folders(node, target_names, results=None):
    if results is None:
        results = {}
    name = node.get("name", "")
    if node.get("type") == "folder" and name in target_names:
        results[name] = node
    for child in node.get("children", []):
        find_folders(child, target_names, results)
    return results

def replace_folder(node, folder_name, new_folder_data):
    children = node.get("children", [])
    for i, child in enumerate(children):
        if child.get("type") == "folder" and child.get("name") == folder_name:
            child["children"] = new_folder_data["children"]
            return True
        if replace_folder(child, folder_name, new_folder_data):
            return True
    return False

def add_folder(node, folder_name, new_folder_data):
    children = node.get("children", [])
    for child in children:
        if child.get("type") == "folder":
            child.setdefault("children", []).append(new_folder_data)
            return True
    node.setdefault("children", []).append(new_folder_data)
    return True

with open(template_bookmarks_path, "r") as f:
    template_data = json.load(f)

template_folders = {}
for root_key, root_node in template_data.get("roots", {}).items():
    if isinstance(root_node, dict):
        find_folders(root_node, sync_folder_names, template_folders)

missing = set(sync_folder_names) - set(template_folders.keys())
if missing:
    print(f"WARNING: Folders not found in template: {', '.join(missing)}")

if not template_folders:
    print("ERROR: No matching folders found in template bookmarks.")
    sys.exit(1)

updated = 0
skipped = 0
for entry in sorted(os.listdir(profiles_dir)):
    profile_dir = os.path.join(profiles_dir, entry)
    if not os.path.isdir(profile_dir) or entry.startswith(".") or entry == template_name:
        continue

    bookmarks_path = os.path.join(profile_dir, "Default", "Bookmarks")
    if not os.path.isfile(bookmarks_path):
        continue

    try:
        with open(bookmarks_path, "r") as f:
            profile_data = json.load(f)
    except (json.JSONDecodeError, IOError):
        print(f"  SKIP (unreadable): {entry}")
        skipped += 1
        continue

    changed = False
    for folder_name, folder_data in template_folders.items():
        replaced = False
        for root_key, root_node in profile_data.get("roots", {}).items():
            if isinstance(root_node, dict):
                if replace_folder(root_node, folder_name, folder_data):
                    replaced = True
                    break

        if not replaced:
            bar = profile_data.get("roots", {}).get("bookmark_bar")
            if bar:
                add_folder(bar, folder_name, folder_data)

        changed = True

    if changed:
        shutil.copy2(bookmarks_path, bookmarks_path + ".bak")
        with open(bookmarks_path, "w") as f:
            json.dump(profile_data, f, indent=3)
        print(f"  OK: {entry}")
        updated += 1

print(f"\nSynced {updated} profiles, skipped {skipped}.")
PYEOF

    echo $''
    echo $'\e[1;36m::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::> \e[0m'
    echo $''
    exit 0
}

function selectProfile() {
    #| Interactive profile selector with arrow keys and type-to-filter
    local -a all_profiles=()
    local -a filtered=()

    for f in "${vpcli_path}/"*; do
        [[ -d "$f" ]] || continue
        local name="${f##/*/}"
        [[ "${name}" == .* ]] && continue
        all_profiles+=("${name}")
    done

    [[ ${#all_profiles[@]} -eq 0 ]] && errorExit "No profiles found in ${vpcli_path}"

    local filter=""
    local selected=0
    local key=""

    function render_menu() {
        #| Build filtered list
        filtered=()
        for p in "${all_profiles[@]}"; do
            if [[ -z "${filter}" ]] || [[ "${p,,}" == *"${filter,,}"* ]]; then
                filtered+=("${p}")
            fi
        done

        #| Clamp selection
        if [[ ${selected} -ge ${#filtered[@]} ]]; then
            selected=$(( ${#filtered[@]} - 1 ))
        fi
        [[ ${selected} -lt 0 ]] && selected=0

        #| Get terminal height for scrolling
        local term_lines
        term_lines=$(tput lines 2>/dev/null || echo 24)
        local max_visible=$(( term_lines - 6 ))
        [[ ${max_visible} -lt 5 ]] && max_visible=5

        #| Calculate scroll window
        local scroll_start=0
        if [[ ${#filtered[@]} -gt ${max_visible} ]]; then
            scroll_start=$(( selected - max_visible / 2 ))
            [[ ${scroll_start} -lt 0 ]] && scroll_start=0
            local max_start=$(( ${#filtered[@]} - max_visible ))
            [[ ${scroll_start} -gt ${max_start} ]] && scroll_start=${max_start}
        fi

        #| Clear and draw
        tput clear
        echo $'\e[1;36m:: Vivaldi Profiles CLI :: \e[0m\e[1mSelect Profile \e[1;36m:::>\e[0m'
        echo ""
        if [[ -n "${filter}" ]]; then
            echo $'\e[1;36mFilter: \e[0m\e[1m'"${filter}"$'\e[0m'
        else
            echo $'\e[90mType to filter, arrows to navigate, Enter to select, ? for help\e[0m'
        fi
        echo ""

        local i
        local end=$(( scroll_start + max_visible ))
        [[ ${end} -gt ${#filtered[@]} ]] && end=${#filtered[@]}

        if [[ ${scroll_start} -gt 0 ]]; then
            echo $'\e[90m  ... ('"${scroll_start}"$' more above)\e[0m'
        fi

        for (( i=scroll_start; i<end; i++ )); do
            if [[ ${i} -eq ${selected} ]]; then
                echo $'\e[1;36m> '"${filtered[$i]}"$'\e[0m'
            else
                echo "  ${filtered[$i]}"
            fi
        done

        if [[ ${end} -lt ${#filtered[@]} ]]; then
            echo $'\e[90m  ... ('"$(( ${#filtered[@]} - end ))"$' more below)\e[0m'
        fi

        echo ""
        echo $'\e[90m'"${#filtered[@]}/${#all_profiles[@]} profiles"$'\e[0m'
    }

    #| Hide cursor and setup cleanup
    tput civis 2>/dev/null
    trap 'tput cnorm 2>/dev/null; stty sane 2>/dev/null' EXIT INT TERM

    render_menu

    while true; do
        #| Read a single character
        IFS= read -rsn1 key

        case "${key}" in
            $'\x1b')
                #| Escape sequence - read next two chars
                read -rsn2 -t 0.1 key
                case "${key}" in
                    '[A') #| Up arrow
                        (( selected > 0 )) && (( selected-- ))
                        ;;
                    '[B') #| Down arrow
                        (( selected < ${#filtered[@]} - 1 )) && (( selected++ ))
                        ;;
                    *)
                        #| Plain Escape - exit
                        tput cnorm 2>/dev/null
                        echo ""
                        exit 0
                        ;;
                esac
                ;;
            '')
                #| Enter key
                if [[ ${#filtered[@]} -gt 0 ]]; then
                    local chosen="${filtered[$selected]}"
                    tput cnorm 2>/dev/null
                    tput clear
                    echo "Opening: ${chosen}"
                    vpcli_name="${chosen}"
                    vpcli_profile="${vpcli_path}/${vpcli_name}"
                    open -n -a /Applications/Vivaldi.app --args --user-data-dir="${vpcli_profile}" || errorExit "Couldn't open Vivaldi with profile ${vpcli_name}!"
                    exit 0
                fi
                ;;
            $'\x7f'|$'\x08')
                #| Backspace
                if [[ -n "${filter}" ]]; then
                    filter="${filter%?}"
                    selected=0
                fi
                ;;
            '?')
                #| Show help
                tput cnorm 2>/dev/null
                tput clear
                displayHelp
                ;;
            *)
                #| Printable character - add to filter
                if [[ "${key}" =~ [[:print:]] ]]; then
                    filter="${filter}${key}"
                    selected=0
                fi
                ;;
        esac

        render_menu
    done
}

function makeDefault() {
    [[ ! -d "${vpcli_default}" ]] && errorExit "Default profile ${vpcli_default} does not exist or is not a directory. Update your Vivaldi Profiles CLI configuration."
    [[ ! -d "${vpcli_profile}" ]] && errorExit "You can only make an established profile the default. Please create ${vpcli_default} without the -d flag and then run this again."
    [[ $(isDefault "${vpcli_name}") || "${vpcli_name}" = "default" ]] && sendWarning "${vpcli_name} is already your default profile!" && return 0
    [[ $(pgrep "Vivaldi") ]] && errorExit "Please quit all instances of Vivaldi before setting the default profile!"

    local fq_default="${vpcli_path}/${vpcli_config_default}"
    #| Backup here if need be.
    #| Migrate default back to temp
    rm -rf "${vpcli_path}/.vpcli/temp/${vpcli_name}/" > /dev/null 2>&1
    rm -rf "${vpcli_path}/.vpcli/temp/${vpcli_config_default}/" > /dev/null 2>&1
    rsync -a "${vpcli_default}/" "${vpcli_path}/.vpcli/temp/${vpcli_config_default}/" || errorExit "Couldn't restore ${fq_default} to temp ${vpcli_path}/.vpcli/temp"
    #| Make a backup of the profile becoming default
    rsync -a "${vpcli_profile}/" "${vpcli_path}/.vpcli/temp/${vpcli_name}/" || errorExit "Couldn't restore ${vpcli_profile} to temp ${vpcli_path}/.vpcli/temp"
    rm -f "${fq_default}" || errorExit "Could not remove the symlink from previous default: ${fq_default}"
    ln -s "${vpcli_default}" "${vpcli_profile}" || errorExit "Could not create symlink for ${vpcli_name} as default profile in ${vpcli_path}!"
    #| Restore previous default as normal profile
    rsync -a "${vpcli_path}/.vpcli/temp/${vpcli_config_default}/" "${fq_default}/" || errorExit "Couldn't restore ${vpcli_path}/.vpcli/temp/${vpcli_config_default}/ to ${fq_default}/"
    #| Update default
    rsync -a "${vpcli_profile}/" "${vpcli_default}/" || errorExit "Couldn't copy ${vpcli_profile}/ to ${vpcli_default} backup of old default available here: ${vpcli_path}/.vpcli/temp/${vpcli_config_default}/"
    #| Clean up and change settings
    echo "${vpcli_name}" > "${vpcli_path}/.vpcli/default" || errorExit "Could not edit the config file ${vpcli_path}/.vpcli/default"
    rm -rf "${vpcli_profile}" || errorExit "Could not remove the previous profile ${vpcli_profile}"
    ln -s "${vpcli_default}" "${vpcli_profile}" || errorExit "Could not create symlink for ${vpcli_name} as default profile in ${vpcli_path}!"
    rm -rf "${vpcli_path}/.vpcli/temp/${vpcli_name}/" > /dev/null 2>&1
    rm -rf "${vpcli_path}/.vpcli/temp/${vpcli_config_default}/" > /dev/null 2>&1
}

if [ $# -eq 0 ]; then
    selectProfile
fi

vpcli_no_new=0
vpcli_make_default=0
vpcli_source=''
vpcli_name=''
[[ -f "${vpcli_path}/.vpcli/default" ]] && vpcli_config_default="$(cat "${vpcli_path}/.vpcli/default")"

for i in "$@"
do
    case $i in
        -l)
            listProfiles
            shift
        ;;
        -s)
            syncBookmarks
            shift
        ;;
        -n)
            vpcli_no_new=1
            shift # past argument
        ;;
        -d)
            vpcli_make_default=1
            shift # past argument
        ;;
        -c)
            vpcli_source="${2//[[:blank:]]/}"
            shift # past argument
            shift # past value
        ;;
        -*)
            sendWarning "${1} is an invalid option. The following help can be seen anytime by using 'vpcli' without any arguments."
            displayHelp
            shift
        ;;
        *)
            vpcli_name="${1//[[:blank:]]/}"
        ;;
    esac
done

[[ -z ${vpcli_name} ]] && errorExit "You must provide a profile name"

vpcli_profile="${vpcli_path}/${vpcli_name}"

#| Check the profile's parent directory exists and create it if it doesn't.
if [[ ! -d "${vpcli_path}" ]]; then
    mkdir "${vpcli_path}" || errorExit "Could not create profile's parent directory ${vpcli_path}!"
fi

#| Check the default setting exists and create it if it doesn't. (First Run)
if [[ ! -f "${vpcli_path}/.vpcli/default" ]]; then
    #| Check the profile's parent directory exists and create it if it doesn't.
    if [[ ! -d "${vpcli_path}" ]]; then
        mkdir "${vpcli_path}" || errorExit "Could not create profile's parent directory ${vpcli_path}!"
    fi

    [[ ! -d "${vpcli_default}" ]] && errorExit "Default profile ${vpcli_default} does not exist or is not a directory. Update your Vivaldi Profiles CLI configuration."

    mkdir -p "${vpcli_path}/.vpcli/temp" || errorExit "Could not create config folder '${vpcli_path}/.vpcli'! This is important for changing defaults without loosing any data!"
    echo "original" > "${vpcli_path}/.vpcli/default" || errorExit "Could not create default setting file '${vpcli_path}/.vpcli/default'! This is important for changing defaults without loosing any data!"
    rsync -a "${vpcli_default}" "${vpcli_path}/.vpcli/temp/original/" || errorExit "Couldn't backup original profile to temp ${vpcli_path}/.vpcli/temp"
    ln -s "${vpcli_default}" "${vpcli_path}/default" || errorExit "Could not create symlink to default profile ${vpcli_default} in ${vpcli_path}!"
    ln -s "${vpcli_default}" "${vpcli_path}/original" || errorExit "Could not create symlink to original profile ${vpcli_default} in ${vpcli_path}!"
fi

#| -c | Copy: If this flag exists then copy from the specified profile.
[[ -n "${vpcli_source}" ]] && copyProfile "${vpcli_path}/${vpcli_source}" "${vpcli_profile}"

#| Check if profile folder exists and if one should be created
if [[ ! -d "${vpcli_profile}" ]]; then
    #| -n | No New: Do not create a new profile if this flag was set.
    if [[ ${vpcli_no_new} -eq 0 ]]; then
        #| Use Default-template if it exists, otherwise create empty profile
        vpcli_template="${vpcli_path}/Default-template"
        if [[ -d "${vpcli_template}" ]]; then
            rsync -a "${vpcli_template}/" "${vpcli_profile}/" || errorExit "Could not copy template to ${vpcli_profile}!"
        else
            mkdir "${vpcli_profile}" || errorExit "Could not create directory ${vpcli_profile}!"
        fi
    else
        errorExit "[ -n ] No New mode activated and ${vpcli_profile} doesn't exist!"
    fi
fi

#| -d | Default: Make this profile the default.
[[ ${vpcli_make_default} > 0 ]] && makeDefault

#| Load Vivaldi Instance
open -n -a /Applications/Vivaldi.app --args --user-data-dir="${vpcli_profile}" || errorExit "Something has gone terribly wrong! We couldn't open Vivaldi with your profile!"

exit 0;
