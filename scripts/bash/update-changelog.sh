#!/bin/bash
#
# update-changelog.sh - Git commit-msg hook for automatic CHANGELOG.md updates
#
# Usage:
#   Called automatically by Git as a commit-msg hook.
#   Copy or symlink this script to .git/hooks/commit-msg.
#
# Commit message format:
#   <Category>: <Message>
#
#   Closes: #<issue-number>
#
# Supported categories:
#   Added    - New features or capabilities
#   Changed  - Changes to existing functionality
#   Fixed    - Bug fixes
#   Removed  - Removed features or files
#
# The script reads the commit message file passed by Git, extracts the category,
# message, and issue reference, and inserts the entry "- <Message> (#<issue>)"
# under the matching section ("**Added:**", "**Changed:**", "**Fixed:**",
# "**Removed:**") of the [Unreleased] section. A missing section is created in
# this order. Released versions are not changed.
#
# Changelog: The environment variable CHANGELOG_FILE, otherwise the changelog of
# the hardware, otherwise firmware/CHANGELOG.md, otherwise CHANGELOG.md (paths
# relative to the repository root).
#
# Example commit message:
#   Added: Support for 4-layer PCB templates
#
#   Closes: #42

COMMIT_MSG_FILE=$1

# Git runs the hook from the repository root, the paths are relative to it
ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
# Replaced by the init scripts with the hardware directory
HARDWARE_CHANGELOG='${BOARD_NAME_LOWER}/CHANGELOG.md'

if [ -n "${CHANGELOG_FILE}" ]; then
  CHANGELOG="${CHANGELOG_FILE}"
else
  CHANGELOG=""
  for candidate in "${HARDWARE_CHANGELOG}" "firmware/CHANGELOG.md" "CHANGELOG.md"; do
    if [ -f "${ROOT}/${candidate}" ]; then
      CHANGELOG="${ROOT}/${candidate}"
      break
    fi
  done
fi

if [ -z "${CHANGELOG}" ] || [ ! -f "${CHANGELOG}" ]; then
  echo "update-changelog: No CHANGELOG.md found, the changelog is not updated"
  exit 0
fi

# Read first line (Category: Message)
HEADER=$(head -n 1 "$COMMIT_MSG_FILE")

CATEGORY="${HEADER%%:*}"
MESSAGE="${HEADER#*:}"
# Trim whitespace without interpreting quotes or backslashes
MESSAGE=$(printf '%s' "${MESSAGE}" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')

# Validate category
case "$CATEGORY" in
  Added|Fixed|Changed|Removed)
    ;;
  *)
    exit 0
    ;;
esac

if [ -z "${MESSAGE}" ]; then
  echo "update-changelog: Empty message, the changelog is not updated"
  exit 0
fi

# Extract issue (Closes: #123)
ISSUE=$(grep -i "Closes:" "$COMMIT_MSG_FILE" | grep -oE "#[0-9]+" | head -n 1)

# Every changelog entry needs an issue reference
if [ -z "${ISSUE}" ]; then
  echo "update-changelog: No issue reference ('Closes: #<number>'), the changelog is not updated"
  exit 0
fi

ENTRY="- ${MESSAGE} (${ISSUE})"

# Insert the entry into the [Unreleased] section. The section of the category is created
# in the order Added, Changed, Fixed, Removed if it does not exist yet.
TMP_FILE=$(mktemp)
awk -v category="${CATEGORY}" -v entry="${ENTRY}" '
  function rank(name) {
    if (name == "Added") return 1
    if (name == "Changed") return 2
    if (name == "Fixed") return 3
    if (name == "Removed") return 4
    return 5
  }
  { line[NR] = $0 }
  END {
    header = "**" category ":**"
    start = 0; stop = NR + 1
    for (i = 1; i <= NR; i++) {
      if (!start && line[i] ~ /^## \[Unreleased\]/) { start = i; continue }
      if (start && line[i] ~ /^## \[/) { stop = i; break }
    }
    if (!start) {
      for (i = 1; i <= NR; i++) print line[i]
      print "update-changelog: No [Unreleased] section found, the changelog is not updated" > "/dev/stderr"
      exit 1
    }

    # Existing section: insert after its last entry
    pos = 0
    for (i = start + 1; i < stop; i++) {
      if (line[i] == header) {
        pos = i + 1
        while (pos < stop && line[pos] == "") pos++
        while (pos < stop && line[pos] ~ /^- /) pos++
        break
      }
    }

    if (pos) {
      for (i = 1; i < pos; i++) print line[i]
      print entry
      for (i = pos; i <= NR; i++) print line[i]
      exit 0
    }

    # New section: in front of the first section with a higher rank, otherwise at the end of [Unreleased]
    pos = stop
    for (i = start + 1; i < stop; i++) {
      if (line[i] ~ /^\*\*[A-Za-z]+:\*\*$/) {
        name = substr(line[i], 3, length(line[i]) - 5)
        if (rank(name) > rank(category)) { pos = i; break }
      }
    }
    # Blank lines in front of the insert position stay in front of the new section
    end = pos
    while (end - 1 > start && line[end - 1] == "") end--
    for (i = 1; i < end; i++) print line[i]
    print ""
    print header
    print ""
    print entry
    print ""
    for (i = (pos == stop ? end : pos); i <= NR; i++) {
      if (pos == stop && i < stop && line[i] == "") continue
      print line[i]
    }
  }
' "${CHANGELOG}" > "${TMP_FILE}" && mv "${TMP_FILE}" "${CHANGELOG}" || rm -f "${TMP_FILE}"
