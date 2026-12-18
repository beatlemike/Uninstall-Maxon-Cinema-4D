#!/bin/zsh --no-rcs

####################################################################################################
#
# Uninstall Maxon Cinema 4D
#
####################################################################################################
#
# Description
#
#   Removes Cinema 4D and Maxon support files from a Mac, including app bundles, system-wide
#   support/preference files, and per-user caches/preferences/logs for every local user profile.
#
####################################################################################################
#
# HISTORY
#
#   Version 1.0.0, 12.17.2026, Mike Fredette (@beatlemike)
#
####################################################################################################

####################################################################################################
#
# Global Variables
#
####################################################################################################

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Variable Types
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

app_paths=("/Applications/Maxon Cinema 4D"*(N) "/Applications/MAXON"*(N))
system_support_paths=("/Library/Application Support/Maxon"*(N) "/Library/Preferences/Maxon"*(N))
found_something=false

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# User
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Get the logged in user and their home folder
logged_in_user=$(/usr/bin/stat -f %Su /dev/console)
user_home=$(/usr/bin/dscl . -read "/Users/$logged_in_user" NFSHomeDirectory | /usr/bin/awk '{print $2}')

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Logging
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Use the user's Logs folder if someone's logged in, otherwise the system Logs folder
if [[ -z "$logged_in_user" || "$logged_in_user" == "root" || "$logged_in_user" == "loginwindow" ]]; then
	log_dir="/Library/Logs/ORG"
else
	log_dir="$user_home/Library/Logs/ORG"
fi
log_name="Uninstall Maxon Cinema 4D $(/bin/date "+%Y-%m-%d %H.%M.%S").log"
logfile="$log_dir/$log_name"

####################################################################################################
#
# Functions
#
####################################################################################################

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Logging & Exit
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Logs a timestamped message to terminal
logMe() {
	local msg="$1"
	local notimestamp="$2"

	if [[ -z "$msg" || -n "$notimestamp" ]]; then
		echo "$msg"
		[[ -n "$logfile" ]] && echo "$msg" >> "$logfile"
		return
	fi

	local ts
	ts=$(date "+%b %e %T")

	echo "$ts $msg"
	[[ -n "$logfile" ]] && echo "$ts $msg" >> "$logfile"
}

# Logs a success message
logSuccess() {
	logMe "✅ $1"
}

# Logs a warning message
logWarn() {
	logMe "⚠️ $1"
}

# Logs an error message
logError() {
	logMe "❌ $1"
}

# Logs the closing banner and exits with the given code
exitScript() {
	logMe ""
	logMe "================================================================" "banner"
	if [[ "$found_something" == true ]]; then
		logMe " ✅ Uninstall Maxon Cinema 4D Complete" "banner"
	else
		logMe " ⚠️ Uninstall Maxon Cinema 4D Complete (nothing found)" "banner"
	fi
	logMe "================================================================" "banner"

	exit "$1"
}

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Kills any running Cinema 4D processes
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

killCinema4DProcesses() {
	logMe "Stopping any running Cinema 4D processes..."
	/usr/bin/killall "Cinema 4D" 2>/dev/null
	/usr/bin/killall "CINEMA 4D Lite" 2>/dev/null
}

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Removes Cinema 4D application bundles
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

removeApplications() {
	if [ ${#app_paths} -eq 0 ]; then
		logWarn "No Cinema 4D application folders found."
		return
	fi

	for app_path in $app_paths; do
		found_something=true
		logSuccess "Removing: $app_path"
		/bin/rm -rf "$app_path"
	done
}

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Removes system-wide Maxon support and preference files
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

removeSystemSupportFiles() {
	if [ ${#system_support_paths} -eq 0 ]; then
		logWarn "No system-wide Maxon support files found."
		return
	fi

	for support_path in $system_support_paths; do
		found_something=true
		logSuccess "Removing: $support_path"
		/bin/rm -rf "$support_path"
	done
}

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Removes per-user Maxon preferences, caches, and logs for all local user profiles
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

removeUserSupportFiles() {
	# Loop through all local user directories
	for home_dir in /Users/*; do
		if [ -d "$home_dir/Library" ]; then
			local user_paths=(
				"$home_dir/Library/Application Support/Maxon"*(N)
				"$home_dir/Library/Preferences/Maxon"*(N)
				"$home_dir/Library/Preferences/net.maxon.cinema4d"*(N)
				"$home_dir/Library/Caches/net.maxon.cinema4d"*(N)
				"$home_dir/Library/Caches/Maxon"*(N)
				"$home_dir/Library/Logs/Maxon"*(N)
			)

			if [ ${#user_paths} -eq 0 ]; then
				logWarn "Nothing found for $home_dir"
				continue
			fi

			for user_path in $user_paths; do
				found_something=true
				logSuccess "Removing: $user_path"
				/bin/rm -rf "$user_path"
			done
		fi
	done
}

####################################################################################################
#
# Do The Thing
#
####################################################################################################

/bin/mkdir -p "$log_dir"
[[ "$log_dir" == "$user_home"* ]] && /usr/sbin/chown -R "$logged_in_user" "$log_dir"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Begin Log
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "================================================================" "banner"
logMe " Uninstall Maxon Cinema 4D" "banner"
logMe "================================================================" "banner"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Removal
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Removal" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

killCinema4DProcesses
removeApplications
removeSystemSupportFiles
removeUserSupportFiles

####################################################################################################
#
# Exit
#
####################################################################################################

exitScript 0