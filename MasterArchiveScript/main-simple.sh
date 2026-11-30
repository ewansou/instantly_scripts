#!/bin/bash
# Simple archive: asks for the event date and Event ID, then moves that event's folder
# (SOURCE_FOLDER) into DESTINATION_FOLDER, as set in simple_config.txt.

CONFIG_FILE="$(dirname "$0")/simple_config.txt"
EVENT_PLACEHOLDER="YYYYMMDD_eventId"

fail() {
    echo
    echo "❌ $1"
    echo "   Nothing was moved."
    read -p "   Press ENTER to close..."
    exit 1
}

trim() {
    local text="$1"
    text="${text#"${text%%[![:space:]]*}"}"
    echo "${text%"${text##*[![:space:]]}"}"
}

load_config() {
    [[ -f "$CONFIG_FILE" ]] || fail "Configuration file not found: $CONFIG_FILE"
    while IFS='=' read -r key value; do
        key=$(trim "$key")
        [[ -z "$key" || "$key" == \#* ]] && continue
        value=$(trim "${value%$'\r'}")
        case "$key" in
            SOURCE_FOLDER) source_folder="$value" ;;
            DESTINATION_FOLDER) destination_folder="$value" ;;
        esac
    done < "$CONFIG_FILE"
    [[ -n "$source_folder" ]] || fail "SOURCE_FOLDER is not set in $CONFIG_FILE"
    [[ -n "$destination_folder" ]] || fail "DESTINATION_FOLDER is not set in $CONFIG_FILE"
}

# Asks for a whole number between min and max; ENTER accepts the default. Prints it zero-padded to width.
ask_number() {
    local prompt="$1" min="$2" max="$3" width="$4" default="$5" answer
    while true; do
        read -e -p "$prompt [ENTER = $default]: " answer
        answer=$(trim "${answer:-$default}")
        if [[ "$answer" =~ ^[0-9]+$ ]] && (( 10#$answer >= min && 10#$answer <= max )); then
            printf "%0${width}d" "$((10#$answer))"
            return
        fi
        echo "   ❌ Please type a number from $min to $max." >&2
    done
}

ask_event_id() {
    local answer
    while true; do
        read -e -p "🔸 Event ID (case sensitive, as in the calendar): " answer
        answer=$(trim "$answer")
        [[ -n "$answer" ]] && { echo "$answer"; return; }
        echo "   ❌ Event ID cannot be empty." >&2
    done
}

ask_event_folder_name() {
    local year month day event_id confirm
    while true; do
        echo
        year=$(ask_number "🔸 Event year" 2000 2099 4 "$(date +%Y)")
        month=$(ask_number "🔸 Event month (1-12)" 1 12 2 "$(date +%m)")
        day=$(ask_number "🔸 Event day (1-31)" 1 31 2 "$(date +%d)")
        event_id=$(ask_event_id)
        event_folder_name="${year}${month}${day}_${event_id}"
        echo
        echo "📝 Event folder: $event_folder_name"
        read -p "   Type 'y' if correct, anything else to re-enter: " confirm
        [[ "$confirm" == [yY] ]] && return
    done
}

resolve_paths() {
    source_folder="${source_folder//$EVENT_PLACEHOLDER/$event_folder_name}"
    destination_folder="${destination_folder//$EVENT_PLACEHOLDER/$event_folder_name}"
}

move_folder() {
    local folder_name target
    folder_name=$(basename "$source_folder")
    target="$destination_folder/$folder_name"

    [[ -d "$source_folder" ]] || fail "Event folder not found: $source_folder (check the date and Event ID)"
    [[ -e "$target" ]] && fail "Destination already has '$folder_name': $target"
    mkdir -p "$destination_folder" || fail "Could not create destination: $destination_folder"

    echo
    echo "📁 Moving: $source_folder"
    echo "   Into:   $destination_folder"
    mv "$source_folder" "$destination_folder/" || fail "Move failed. Check that no program has the folder open."
    echo "✅ Moved $(find "$target" -type f | wc -l | tr -d ' ') file(s)."
}

echo
echo "📋 SIMPLE ARCHIVE TOOL"
echo "═══════════════════════════════"
echo "⚠️  Close Breeze, Selection and any window showing the event folder, then press ENTER..."
read -p ""

load_config
ask_event_folder_name
resolve_paths
move_folder

echo
echo "⚠️  Ensure Dropbox sync completes before turning off the computer."
read -p "   Press ENTER to close..."
