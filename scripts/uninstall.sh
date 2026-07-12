#!/bin/zsh

set -euo pipefail

install_dir="${HOME}/.local/bin"
agent_path="${HOME}/Library/LaunchAgents/io.github.openclamshell.watcher.plist"
agent_label="io.github.openclamshell.watcher"

if [[ -x "${install_dir}/openclamshell" ]]; then
    "${install_dir}/openclamshell" on >/dev/null 2>&1 || \
        print -u2 "Warning: the built-in display could not be restored automatically."
fi

launchctl bootout "gui/$(id -u)/${agent_label}" 2>/dev/null || true
rm -f "${agent_path}"
rm -f "${install_dir}/openclamshell"
rm -f "${install_dir}/mac-screen-on"
rm -f "${install_dir}/mac-screen-off"

print "OpenClamshell was removed."
