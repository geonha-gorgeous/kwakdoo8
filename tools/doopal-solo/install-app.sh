#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
app_dir="${script_dir}/build/Doopal.app"
target_root="${HOME}/Applications"
target_dir="${target_root}/Doopal.app"

"${script_dir}/build.sh"

mkdir -p "${target_root}"
if [[ -e "${target_dir}" || -L "${target_dir}" ]]; then
  if [[ -L "${target_dir}" || ! -d "${target_dir}" ]] ||
     [[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "${target_dir}/Contents/Info.plist" 2>/dev/null)" != com.kwakdoo8.doopal-solo ]]; then
    echo "Cannot replace an unrelated file or app at ${target_dir}" >&2
    exit 1
  fi
fi

# Finish the copy on the destination volume before moving an existing app.
stage="$(mktemp -d "${target_root}/.doopal.XXXXXXXX")"
cp -R "${app_dir}" "${stage}/Doopal.app"
if [[ -d "${target_dir}" ]]; then
  mv "${target_dir}" "${stage}/previous.app"
  echo "Previous Doopal saved at ${stage}/previous.app"
fi
if ! mv "${stage}/Doopal.app" "${target_dir}"; then
  if [[ -d "${stage}/previous.app" && ! -e "${target_dir}" ]]; then
    mv "${stage}/previous.app" "${target_dir}"
  fi
  exit 1
fi
if [[ ! -d "${stage}/previous.app" ]]; then
  rmdir "${stage}"
fi
touch "${target_dir}"

echo "Installed Doopal to ${target_dir}"
if pgrep -f "Doopal.app/Contents/MacOS/doopal-solo" >/dev/null; then
  echo "Doopal is already running. Quit and start it again to use this build."
fi
echo "Start it from Spotlight, or run: open -a ${target_dir}"
echo "Stop it by right-clicking the Pet, then Quit Doopal."
