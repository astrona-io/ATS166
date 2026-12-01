#!/usr/bin/env bash
set -euo pipefail
context="kind-astro-ats-166-playground-010-03"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
# grep -q quits at the first match; with pipefail that can kill the writer (SIGPIPE).
has() { grep "$@" >/dev/null; }
cleanup() { kubectl delete namespace starfleet-staging --ignore-not-found --wait=false >/dev/null 2>&1 || true; }
trap cleanup EXIT
kubectl get namespaces | has '^kube-system ' || fail 'system namespaces listed'
kubectl get pods 2>&1 | has 'No resources found in default namespace' || fail 'default namespace is empty'
kubectl -n starfleet get pods --show-labels | has 'app=drifter,tier=tools' || fail 'show-labels'
[ "$(kubectl -n starfleet get pods -l tier=web -o name | wc -l | tr -d ' ')" = 2 ] || fail 'equality selector'
[ "$(kubectl -n starfleet get pods -l 'tier in (web,api)' -o name | wc -l | tr -d ' ')" = 3 ] || fail 'set selector'
kubectl -n starfleet get pods -l '!tier' 2>&1 | has 'No resources found' || fail 'not-exists selector'
kubectl create namespace starfleet-staging
kubectl label namespace starfleet-staging env=staging
kubectl get namespaces -l env=staging -o name | has -x 'namespace/starfleet-staging' || fail 'namespace label selector'
kubectl -n starfleet label pod drifter owner=ops
set +e
out=$(kubectl -n starfleet label pod drifter tier=debug 2>&1)
set -e
printf '%s' "$out" | has "already has a value (tools)" || fail 'label without overwrite refused'
kubectl -n starfleet label pod drifter tier=debug --overwrite
kubectl -n starfleet label pod drifter owner-
[ "$(kubectl -n starfleet get pod drifter -o jsonpath='{.metadata.labels.tier}')" = debug ] || fail 'overwrite'
kubectl -n starfleet describe service scout | has '^Selector: *app=scout' || fail 'service selector'
endpoints() { kubectl -n starfleet get endpointslices -l kubernetes.io/service-name=scout -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]} {end}' | wc -w | tr -d ' '; }
[ "$(endpoints)" = 2 ] || fail 'two endpoints'
pod=$(kubectl -n starfleet get pods -l app=scout -o jsonpath='{.items[0].metadata.name}')
kubectl -n starfleet label pod "$pod" app=quarantine --overwrite
kubectl -n starfleet rollout status deployment/scout --timeout=180s
for i in $(seq 1 60); do [ "$(kubectl -n starfleet get pods -l app=scout --field-selector=status.phase=Running -o name | wc -l | tr -d ' ')" = 2 ] && break; sleep 2; done
[ -z "$(kubectl -n starfleet get pod "$pod" -o jsonpath='{.metadata.ownerReferences}')" ] || fail 'quarantined pod released'
kubectl -n starfleet delete pod "$pod"
kubectl -n starfleet label pod drifter tier=tools --overwrite
echo 'PASS: smoke'
