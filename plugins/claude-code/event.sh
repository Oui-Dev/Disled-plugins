#!/bin/sh
# Sends Disled the session and the subagent of an event, and nothing else of it:
# another program may hold the port while Disled is closed. Its answer is dropped
# too: Claude Code would give it to Claude. Claude Code writes both ids before the
# first nested object.
ids=$(cut -d '{' -f 2 | grep -oE '"(session_id|agent_id)": ?"[^"]*"' | paste -sd , -)
curl -s -m 1 --noproxy '*' -H 'Content-Type: application/json' -d "{$ids}" "$1" >/dev/null
exit 0
