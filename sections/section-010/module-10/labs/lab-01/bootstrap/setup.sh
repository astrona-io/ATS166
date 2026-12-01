#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-166-lab-010-01-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
kubectl apply -f "$lab_directory/bootstrap/manifests/start.yaml"
kubectl -n starfleet-166-010-01-01 rollout status deployment/bridge --timeout=180s
kubectl -n starfleet-166-010-01-01 wait --for=condition=Ready pod/shuttle --timeout=180s
kubectl -n starfleet-166-010-01-01 exec deployment/bridge -c web -- sh -c 'mkdir -p /srv/bridge && head -c 4 /dev/urandom | od -An -tx1 | tr -d " \n" > /srv/bridge/token'
for attempt in $(seq 1 30); do
  grep -q 'launch code' <<<"$(kubectl -n starfleet-166-010-01-01 logs shuttle 2>/dev/null)" && break
  sleep 2
done
