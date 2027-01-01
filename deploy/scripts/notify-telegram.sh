#!/usr/bin/env bash
# ==============================================================================
# Portfolio - hand a notice to the masanco-hub.com panel.
# ==============================================================================
#   notify-telegram-portfolio.sh "the message"
#
# Since 2027-01-01 (PF-031) this no longer talks to Telegram: the notice is
# stored for the panel and nothing else. The panel shows every notice and pushes
# "mirar" and "fallo" to the phone. The name and the path are kept because the
# maintenance scripts and the systemd units call them.
#
# masanco-estado belongs to the masancoserver repo. `guardar` prints the result
# (ok, mirar, fallo) only once the report is stored: an empty answer means the
# panel does not have it.
#
# Exit codes: 0 stored in the panel, 1 not stored (the callers treat that as a
# notice nobody received).
# ==============================================================================

set -uo pipefail
export LC_ALL=C.UTF-8

mensaje="${1:?uso: $0 \"mensaje\"}"

# 5 s at most (7 until SIGKILL), short on purpose: this also runs while systemd
# is cutting the maintenance.
ESTADO=/usr/local/bin/masanco-estado
resultado=""
if [ -x "$ESTADO" ]; then
    resultado="$(printf '%s' "$mensaje" | timeout -k 2 5 "$ESTADO" guardar 2>/dev/null || true)"
fi
if [ -n "$resultado" ]; then
    exit 0
fi

# There is no second channel any more: leave a trace in the journal.
logger -t notify-telegram-portfolio "notice NOT stored in the panel: $(printf '%s' "$mensaje" | head -n 1 | head -c 200)"
echo "el panel no ha guardado el aviso" >&2
exit 1
