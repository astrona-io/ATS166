#!/usr/bin/env bash
set -euo pipefail
context="kind-astro-ats-166-playground-010-02"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
# grep -q quits at the first match; with pipefail that can kill the writer (SIGPIPE).
has() { grep "$@" >/dev/null; }
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
kubectl api-versions | has -x 'apps/v1' || fail 'api-versions lists apps/v1'
kubectl api-resources --namespaced=false | has '^nodes ' || fail 'cluster-scoped resources'
kubectl explain deployment.spec.replicas | has 'FIELD: *replicas <integer>' || fail 'explain replicas'
kubectl -n starfleet create deployment shuttle --image=docker.io/library/nginx:1.30.8-alpine --replicas=2 --dry-run=client -o yaml > "$work/generated.yaml"
grep -q 'replicas: 2' "$work/generated.yaml" || fail 'dry-run generates a manifest'
kubectl -n starfleet get deployment shuttle >/dev/null 2>&1 && fail 'client dry run creates nothing'
cat > "$work/broken.yaml" <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: shuttle-config
  namespace: starfleet
data:
  mode: orbit
  port: 8080
---
apiVersion: apps/v1beta1
kind: Deployment
metadata:
  name: shuttle
  namespace: starfleet
spec:
  replica: 2
  selector:
    matchLabels:
      app: shuttle
  template:
    metadata:
      labels:
        app: shuttle
    spec:
      containers:
      - name: web
        image: docker.io/library/nginx:1.30.8-alpine
        envFrom:
        - configMapRef:
            name: shuttle-config
EOF
set +e
out=$(kubectl apply -f "$work/broken.yaml" 2>&1)
set -e
printf '%s' "$out" | has 'no matches for kind "Deployment" in version "apps/v1beta1"' || fail 'unknown version error'
printf '%s' "$out" | has 'cannot unmarshal number' || fail 'number in ConfigMap data error'
sed -i.bak 's/port: 8080/port: "8080"/; s#apps/v1beta1#apps/v1#' "$work/broken.yaml"
set +e
out=$(kubectl apply -f "$work/broken.yaml" --dry-run=server 2>&1)
set -e
printf '%s' "$out" | has 'unknown field "spec.replica"' || fail 'strict field validation'
sed -i.bak 's/  replica: 2/  replicas: 2/' "$work/broken.yaml"
kubectl apply -f "$work/broken.yaml" --dry-run=server | has 'server dry run' || fail 'server dry run passes'
kubectl apply -f "$work/broken.yaml"
kubectl -n starfleet rollout status deployment/shuttle --timeout=180s
[ "$(kubectl -n starfleet exec deployment/shuttle -- printenv mode)" = orbit ] || fail 'envFrom sets mode'
kubectl -n starfleet get deployment shuttle -o yaml | has 'revisionHistoryLimit: 10' || fail 'defaults filled in'
kubectl delete -f "$work/broken.yaml"
echo 'PASS: smoke'
