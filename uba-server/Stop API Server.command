#!/bin/bash
# Double-click to stop apiServer.js.
NAME="API Server"
SCRIPT="apiServer.js"
PORT=3001   # must match the port in apiServer.js

PID=$(lsof -nP -tiTCP:"$PORT" -sTCP:LISTEN | head -n 1)
if [ -z "$PID" ]; then
    echo "$NAME is not running."
    exit 0
fi

# Never kill an unrelated program that happens to use this port.
if ! ps -o command= -p "$PID" | grep -qE "(^|[ /])$SCRIPT( |$)"; then
    echo "Port $PORT is used by another program (PID $PID), so nothing was stopped:"
    ps -o command= -p "$PID"
    exit 1
fi

kill "$PID"
for _ in $(seq 1 20); do
    if ! kill -0 "$PID" 2>/dev/null; then
        echo "$NAME stopped."
        exit 0
    fi
    sleep 0.25
done

echo "$NAME (PID $PID) did not stop."
exit 1
