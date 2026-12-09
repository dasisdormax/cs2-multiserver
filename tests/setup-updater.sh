#! /bin/bash
## vim: noet:sw=0:sts=0:ts=4

# Check repeat setup without downloading SteamCMD or changing user configuration.
set -eu
repo=$(cd "$(dirname "$0")/.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
builtin . "$repo/program/Core/Setup/functions.sh"

out () { cat >/dev/null; }
info () { cat >/dev/null; }
Core.Setup::loadConfig () {
	MSM_ADDONS=PluginHelper
	events+=(config)
}
App::installUpdater () {
	events+=(updater)
	return "$updater_status"
}
Core.Setup::selectAddons () {
	events+=(selection)
	MSM_ADDONS=$selected_addons
}
Core.Setup::finishSetup () {
	events+=(hooks)
}

run_case () (
	CFG="$fixture/$1.conf"
	selected_addons=$2
	updater_status=$3
	cat > "$CFG" <<-EOF
		INSTALL_DIR=/existing/base
		MSM_ADDONS=PluginHelper
	EOF
	cp "$CFG" "$CFG.original"
	events=()
	status=0
	Core.Setup::beginSetup || status=$?
	[[ $status == "$updater_status" ]]
	if (( updater_status )); then
		[[ ${events[*]} == 'config updater' ]]
		cmp "$CFG.original" "$CFG"
	else
		[[ ${events[*]} == 'config updater selection hooks' ]]
		if [[ $selected_addons == PluginHelper ]]; then
			cmp "$CFG.original" "$CFG"
		else
			builtin . "$CFG"
			[[ $MSM_ADDONS == "$selected_addons" ]]
			[[ $INSTALL_DIR == /existing/base ]]
		fi
	fi
)

run_case unchanged PluginHelper 0
run_case changed 'PluginHelper SteamAPIHelper' 0
run_case failed 'PluginHelper SteamAPIHelper' 17
echo 'Repeat setup updater checks passed.'
