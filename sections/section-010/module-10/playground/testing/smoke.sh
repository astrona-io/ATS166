#!/usr/bin/env bash
set -euo pipefail
context="kind-astro-ats-166-playground-010-01"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
# grep -q quits at the first match; with pipefail that can kill the writer (SIGPIPE).
has() { grep "$@" >/dev/null; }
kubectl config get-contexts | has 'kind-astro-ats-166-playground-010-01' || fail 'context listed'
kubectl cluster-info | has 'control plane is running' || fail 'cluster-info'
kubectl get pods -n starfleet -v=6 2>&1 | has '/api/v1/namespaces/starfleet/pods' || fail 'verbose shows the URL'
kubectl api-resources | has '^pods .*po' || fail 'api-resources short names'
[ "$(kubectl -n starfleet get pod shuttle -o jsonpath='{.spec.containers[0].image}')" = docker.io/library/busybox:1.37.0 ] || fail 'jsonpath image'
kubectl -n starfleet get pods -o custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[0].image | has shuttle || fail 'custom-columns'
kubectl explain pod.spec.containers.image | has 'FIELD: *image' || fail 'explain'
kubectl -n starfleet describe pod shuttle | has 'Events:' || fail 'describe'
kubectl -n starfleet logs shuttle | has 'shuttle check 1' || fail 'logs'
kubectl -n starfleet logs deployment/bridge --tail=2 >/dev/null || fail 'logs of a Deployment'
kubectl -n starfleet exec shuttle -- cat /etc/hostname | has shuttle || fail 'exec'
kubectl -n starfleet exec deploy/bridge -- nginx -v 2>&1 | has 'nginx/1.30.8' || fail 'exec nginx -v'
kubectl -n starfleet create deployment probe --image=docker.io/library/nginx:1.30.8-alpline
for attempt in $(seq 1 60); do
  kubectl -n starfleet get pods -l app=probe --no-headers | grep -Eq 'ErrImagePull|ImagePullBackOff' && break
  sleep 2
done
kubectl -n starfleet get pods -l app=probe --no-headers | grep -Eq 'ErrImagePull|ImagePullBackOff' || fail 'typo image fails to pull'
kubectl -n starfleet get events --field-selector type=Warning | has 'alpline' || fail 'warning events'
kubectl -n starfleet set image deployment/probe nginx=docker.io/library/nginx:1.30.8-alpine
kubectl -n starfleet rollout status deployment/probe --timeout=180s
kubectl -n starfleet delete deployment probe
kubectl -n starfleet run crasher --image=docker.io/library/busybox:1.37.0 -- sh -c 'echo "error: course file /etc/starfleet/course is missing"; exit 1'
for attempt in $(seq 1 60); do
  [ "$(kubectl -n starfleet get pod crasher -o jsonpath='{.status.containerStatuses[0].restartCount}')" -ge 1 ] 2>/dev/null && break
  sleep 2
done
# restartCount can reach 1 a moment before the log of the first run can be
# read, so retry the read instead of failing on the first try.
previous_ok=
for attempt in $(seq 1 30); do
  kubectl -n starfleet logs crasher --previous 2>/dev/null | has 'is missing' && { previous_ok=1; break; }
  sleep 2
done
[ -n "$previous_ok" ] || fail 'logs --previous'
kubectl -n starfleet delete pod crasher
kubectl -n starfleet port-forward deployment/bridge 18080:80 >/dev/null 2>&1 &
forward=$!
trap 'kill $forward 2>/dev/null || true' EXIT
for attempt in $(seq 1 30); do curl -fsI http://127.0.0.1:18080 >/dev/null 2>&1 && break; sleep 1; done
curl -fsI http://127.0.0.1:18080 | has 'nginx/1.30.8' || fail 'port-forward'
echo 'PASS: smoke'
