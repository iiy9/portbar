#!/bin/zsh
# Starts a small server in a folder called demo-project and checks that Portbar finds it.
set -e
cd "${0:h}/.."
mkdir -p build/tests/demo-project
swiftc -swift-version 5 -target arm64-apple-macosx26.0 Sources/Ports.swift Tests/main.swift -o build/tests/tests
PORT=$(python3 -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])')
(cd build/tests/demo-project && exec python3 -m http.server $PORT --bind 127.0.0.1 >/dev/null 2>&1) &
trap "kill $!" EXIT
for i in {1..50}; do nc -z 127.0.0.1 $PORT 2>/dev/null && break; sleep 0.1; done
build/tests/tests $PORT
