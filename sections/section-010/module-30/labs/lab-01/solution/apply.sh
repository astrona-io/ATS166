#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-166-lab-010-03-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
kubectl -n starfleet-166-010-03-01 patch deployment scout --type=merge -p '{"spec":{"template":{"metadata":{"labels":{"tier":"web"}}}}}'
kubectl -n starfleet-166-010-03-01 label pod decoy tier-
kubectl -n starfleet-166-010-03-01 rollout status deployment/scout --timeout=180s
kubectl create namespace starfleet-staging-166-010-03-01 --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace starfleet-staging-166-010-03-01 env=staging --overwrite
