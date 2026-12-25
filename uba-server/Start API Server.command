#!/bin/bash
# Double-click to start apiServer.js and open its dashboard in the browser.
NAME="API Server"
SCRIPT="apiServer.js"
PORT=3001   # must match the port in apiServer.js
LOG="$HOME/Library/Logs/uba-api-server.log"
URL="http://localhost:$PORT"

cd "$(dirname "$0")" || exit 1
export PATH="$PATH:/usr/local/bin:/opt/homebrew/bin"

PID=$(lsof -nP -tiTCP:"$PORT" -sTCP:LISTEN | head -n 1)
if [ -n "$PID" ]; then
    if ps -o command= -p "$PID" | grep -qE "(^|[ /])$SCRIPT( |$)"; then
        echo "$NAME is already running (PID $PID). Opening $URL"
        open "$URL"
        exit 0
    fi
    echo "Port $PORT is used by another program (PID $PID):"
    ps -o command= -p "$PID"
    exit 1
fi

if ! command -v node >/dev/null; then
    echo "Node.js was not found. Install it, then try again."
    exit 1
fi

if [ ! -d node_modules ]; then
    echo "Installing dependencies..."
    npm install || exit 1
fi

# Runs in the background, so this window can be closed.
mkdir -p "$(dirname "$LOG")"
nohup node "$SCRIPT" > "$LOG" 2>&1 < /dev/null &
PID=$!
disown

echo "Starting $NAME..."
for _ in $(seq 1 60); do
    if ! kill -0 "$PID" 2>/dev/null; then
        break
    fi
    if curl -s -o /dev/null --max-time 2 "$URL"; then
        echo "$NAME is running at $URL (PID $PID)"
        echo "Log: $LOG"
        open "$URL"
        exit 0
    fi
    sleep 0.5
done

echo "$NAME did not start properly. Last lines of $LOG:"
tail -n 20 "$LOG"
exit 1
