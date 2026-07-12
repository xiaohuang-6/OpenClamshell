#!/bin/zsh

set -euo pipefail

project_root="${0:A:h:h}"
install_dir="${HOME}/.local/bin"
binary_path="${install_dir}/openclamshell"
agent_dir="${HOME}/Library/LaunchAgents"
agent_path="${agent_dir}/io.github.openclamshell.watcher.plist"
agent_label="io.github.openclamshell.watcher"

print "Building OpenClamshell in release mode..."
swift build --package-path "${project_root}" -c release

mkdir -p "${install_dir}" "${agent_dir}"
install -m 755 "${project_root}/.build/release/openclamshell" "${binary_path}"
ln -sfn "${binary_path}" "${install_dir}/mac-screen-on"
ln -sfn "${binary_path}" "${install_dir}/mac-screen-off"

sed "s|__BINARY_PATH__|${binary_path}|g" \
    "${project_root}/Resources/io.github.openclamshell.watcher.plist" > "${agent_path}"
plutil -lint "${agent_path}" >/dev/null

launchctl bootout "gui/$(id -u)/${agent_label}" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "${agent_path}"

print "Installed: ${binary_path}"
print "Watcher:   running as ${agent_label}"
print "Commands:  openclamshell, mac-screen-on, mac-screen-off"
