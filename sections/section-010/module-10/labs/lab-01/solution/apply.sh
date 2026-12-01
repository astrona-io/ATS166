#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-166-lab-010-01-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
kubectl -n starfleet-166-010-01-01 set image deployment/probe web=docker.io/library/nginx:1.30.8-alpine
code=$(kubectl -n starfleet-166-010-01-01 logs shuttle | sed -n 's/.*launch code \([0-9a-f]*\).*/\1/p' | head -n 1)
token=$(kubectl -n starfleet-166-010-01-01 exec deployment/bridge -c web -- cat /srv/bridge/token)
kubectl -n starfleet-166-010-01-01 create configmap report --from-literal=code="$code" --from-literal=token="$token"
kubectl -n starfleet-166-010-01-01 rollout status deployment/probe --timeout=180s
