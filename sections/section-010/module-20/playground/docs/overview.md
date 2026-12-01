# Playground Guide: Write, Validate And Apply Manifests

This playground is a kind cluster with one control plane node and one worker node, and an empty namespace `starfleet`. You write every manifest yourself while you read the module.

## Connect to the playground

The terminal of the browser workspace is already connected. To work from a shell on your own computer instead, select the playground's kubeconfig and check the context:

```sh
export KUBECONFIG="$(astrona kubeconfig ats-166-playground-010-02)"
test "$(kubectl config current-context)" = "kind-astro-ats-166-playground-010-02" || exit 1
```

## Explore the API

```sh
kubectl api-versions
kubectl api-resources --namespaced=false
kubectl explain deployment.spec.replicas
```

## Generate a manifest

```sh
kubectl -n starfleet create deployment shuttle --image=docker.io/library/nginx:1.30.8-alpine --replicas=2 --dry-run=client -o yaml
```

## Fix a broken manifest

Open `shuttle.yaml` in `nano` and add this. It has three mistakes on purpose:

```yaml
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
```

Apply it, read each error, fix the line it names, and apply again:

```sh
kubectl apply -f shuttle.yaml
kubectl apply -f shuttle.yaml --dry-run=server
```

When the server dry run passes, apply the file and read the object back:

```sh
kubectl apply -f shuttle.yaml
kubectl -n starfleet get deployment shuttle -o yaml
kubectl -n starfleet exec deployment/shuttle -- printenv mode port
```

## Clean up

```sh
kubectl delete -f shuttle.yaml
```

The summary page of the module removes the playground.
