#!/usr/bin/env bash

# Alaska Airlines flight status checker
# AS705  OAK → SEA
# AS1361 SMF → SEA
# Date: 2026-12-25
# Edit the EMAIL section at the bottom to send periodic updates.

DATE="2026-12-25"
UA="Mozilla/5.0 (compatible; flight-status/1.0)"

get_status() {
  local flight="$1"
  local url="https://www.alaskaair.com/status/${flight}/${DATE}"
  local html
  html=$(curl -sL -A "$UA" --max-time 30 "$url") || {
    echo "ERROR: Failed to fetch AS${flight}"
    return 1
  }

  # Extract key fields from embedded data / JSON-LD
  local status origin dest dep_time arr_time dep_gate arr_gate
  status=$(echo "$html" | grep -o 'statusMessage:"[^"]*"' | head -1 | cut -d'"' -f2)
  origin=$(echo "$html" | grep -o 'departureAirport":"[^"]*"' | head -1 | cut -d'"' -f4)
  dest=$(echo "$html"   | grep -o 'arrivalAirport":"[^"]*"'   | head -1 | cut -d'"' -f4)
  dep_time=$(echo "$html" | grep -o 'departureTime":"[^"]*"' | head -1 | cut -d'"' -f4)
  arr_time=$(echo "$html" | grep -o 'arrivalTime":"[^"]*"'   | head -1 | cut -d'"' -f4)
  dep_gate=$(echo "$html" | grep -o 'departureGate":"[^"]*"' | head -1 | cut -d'"' -f4)
  arr_gate=$(echo "$html" | grep -o 'arrivalGate":"[^"]*"'   | head -1 | cut -d'"' -f4)

  # Fallback defaults
  status=${status:-"Unknown"}
  origin=${origin:-"?"}
  dest=${dest:-"?"}
  dep_time=${dep_time:-"?"}
  arr_time=${arr_time:-"?"}
  dep_gate=${dep_gate:-"?"}
  arr_gate=${arr_gate:-"?"}

  # Pretty-print times (strip timezone offset for readability)
  dep_pretty=$(echo "$dep_time" | sed 's/T/ /; s/-08:00//; s/-07:00//')
  arr_pretty=$(echo "$arr_time" | sed 's/T/ /; s/-08:00//; s/-07:00//')

  cat <<EOF
AS${flight}  ${origin} → ${dest}
  Status:     ${status}
  Departure:  ${dep_pretty}  (Gate ${dep_gate})
  Arrival:    ${arr_pretty}  (Gate ${arr_gate})
EOF
}

echo "=== Alaska Airlines Status — ${DATE} ==="
echo
get_status 705
echo
get_status 1361
echo
echo "Checked: $(date '+%Y-%m-%d %H:%M %Z')"

# ─────────────────────────────────────────────────────────────
# EMAIL SECTION — edit this to send updates
# Example using mail/sendmail (adjust for your MTA or use msmtp, etc.)
#
# EMAIL_TO="you@example.com"
# SUBJECT="Alaska flight status ${DATE}"
# BODY=$(get_status 705; echo; get_status 1361)
# echo "$BODY" | mail -s "$SUBJECT" "$EMAIL_TO"
#
# Or with curl to a webhook / form endpoint if preferred.
# ─────────────────────────────────────────────────────────────
