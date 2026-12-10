#!/usr/bin/env bash
set -euo pipefail

PROFILE="/nix/var/nix/profiles/system"

echo "Current system generations:"
sudo nix-env --list-generations -p "$PROFILE"
echo ""

# Prompt for range
read -rp "Enter generation range to delete (e.g., 1 - 10): " input

# Strip spaces and validate format (Start-End)
cleaned="${input//[[:space:]]/}"
if [[ ! "$cleaned" =~ ^([0-9]+)-([0-9]+)$ ]]; then
  echo "Error: Invalid format. Please enter two numbers separated by a hyphen (e.g., 1 - 10)."
  exit 1
fi

start="${BASH_REMATCH[1]}"
end="${BASH_REMATCH[2]}"

if (( start > end )); then
  echo "Error: Start generation ($start) cannot be greater than end generation ($end)."
  exit 1
fi

# Generate the list of numbers in the range
mapfile -t gens < <(seq "$start" "$end")

echo ""
echo "Preparing to delete system generations: ${gens[*]}"
read -rp "Continue and run garbage collection? (y/N): " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
  echo "Aborted."
  exit 0
fi

# Delete the specified generations (note: Nix automatically refuses to delete the active generation)
sudo nix-env --delete-generations "${gens[@]}" -p "$PROFILE"

# Run garbage collection (without -d, so remaining generations are preserved)
echo ""
echo "Running garbage collection..."
sudo nix-collect-garbage

# Optional: Uncomment the line below to immediately remove deleted entries from your bootloader menu
# sudo /run/current-system/bin/switch-to-configuration boot

echo "Done!"

