#!/bin/sh
cd "$(dirname "$0")"
cat jarvis_86.3.stark_amd64.deb.part0 jarvis_86.3.stark_amd64.deb.part1 > jarvis_86.3.stark_amd64.deb
echo "1c9af2053dd8929625cdc41ed487b1a506c34d32316cc144194168d40d64a670  jarvis_86.3.stark_amd64.deb" | sha256sum -c
