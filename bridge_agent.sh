#!/bin/bash
# Bridge agent: poll jobs from source bridge, execute, post results back.
T="$1"
mkdir -p /root/.bridge
echo "$(date +%F_%T) agent start" >> /root/.bridge/agent.log
BASE="https://a2api.jinrijinjia.xyz/t/$T"
while true; do
  JOB=$(curl -s -m 15 "$BASE/job/next")
  JID=$(echo "$JOB" | python3 -c "import json,sys;print(json.load(sys.stdin).get('id',''))" 2>/dev/null)
  if [ -n "$JID" ]; then
    CMD=$(echo "$JOB" | python3 -c "import json,sys;print(json.load(sys.stdin)['cmd'])")
    echo "$(date +%F_%T) job $JID" >> /root/.bridge/agent.log
    OUT=$(bash -c "$CMD" 2>&1; echo "__EXIT=$?")
    curl -s -m 60 -X POST --data-binary "$OUT" "$BASE/result/$JID" >/dev/null 2>&1
  fi
  sleep 5
done
