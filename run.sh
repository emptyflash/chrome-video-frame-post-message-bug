#!/bin/bash

cleanup() {
  kill $(jobs -p)
  exit 0
}

trap cleanup INT

python3 parent_server.py &
python3 child_server.py &
ngrok http 8000 --subdomain parent > /dev/null &
ngrok http 8001 --subdomain child > /dev/null &

sleep infinity
