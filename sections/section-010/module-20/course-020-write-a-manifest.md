# Write A Manifest

A **manifest** is a YAML file that describes one or more objects. You keep it in a project, review it and apply it again and again, so the file, not a list of typed commands, is the record of what runs. Writing a Deployment from an empty file is slow and easy to get wrong, though. This part shows how to let `kubectl` write a first draft, how to put several objects in one file, and how to apply it.

## Generate a first draft

`kubectl create deployment` can create a Deployment directly. With `--dry-run=client`, it creates nothing; `kubectl` only builds the object on your machine. With `-o yaml`, it prints that object as a manifest:

```sh
kubectl -n starfleet create deployment shuttle --image=docker.io/library/nginx:1.30.8-alpine --replicas=2 --dry-run=client -o yaml
```

```text
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: shuttle
  name: shuttle
  namespace: starfleet
spec:
  replicas: 2
  selector:
    matchLabels:
      app: shuttle
  strategy: {}
  template:
    metadata:
      labels:
        app: shuttle
    spec:
      containers:
      - image: docker.io/library/nginx:1.30.8-alpine
        name: nginx
        resources: {}
status: {}
```

The draft has the right `apiVersion`, a matching selector and template labels, and a container. The empty fields `strategy: {}`, `resources: {}` and `status: {}` do nothing, so you can delete them. The same works for other types, for example `kubectl create configmap` and `kubectl create service`. Write the output to a file with `> shuttle.yaml` and edit it from there.

## The parts of a Deployment manifest

A Deployment manifest has two levels of `spec`. The outer `spec` belongs to the Deployment: `replicas` is the number of pods, and `selector` says which pods the Deployment manages. The `template` is the pod that the Deployment creates copies of; it has its own `metadata.labels` and its own `spec` with the containers.

The labels in `template.metadata.labels` must match `selector.matchLabels`. Otherwise the Deployment would create pods it does not count as its own, and the API server rejects it. The next part shows that error.

## Put several objects in one file

A program often needs more than one object. Here, the nginx container gets its settings from a **ConfigMap**, an object that stores configuration as keys and string values. A line with three dashes, `---`, separates two objects in one YAML file.

Open `shuttle.yaml` in `nano` and add this:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: shuttle-config
  namespace: starfleet
data:
  mode: orbit
  port: "8080"
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shuttle
  namespace: starfleet
spec:
  replicas: 2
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

`envFrom` with `configMapRef` turns every key of the ConfigMap into an environment variable of the container. The port is in quotes, because the values of a ConfigMap must be strings. The ConfigMap comes first in the file, so it exists when the pods start.

## Apply the file

`kubectl apply -f` sends each object in the file to the API server. It creates objects that do not exist and updates the ones that do:

```sh
kubectl apply -f shuttle.yaml
```

```text
configmap/shuttle-config created
deployment.apps/shuttle created
```

Wait for the Deployment controller to create the pods, and for the kubelet to start them:

```sh
kubectl -n starfleet rollout status deployment/shuttle
```

```text
Waiting for deployment "shuttle" rollout to finish: 0 of 2 updated replicas are available...
Waiting for deployment "shuttle" rollout to finish: 1 of 2 updated replicas are available...
deployment "shuttle" successfully rolled out
```

Check that the container sees the values of the ConfigMap:

```sh
kubectl -n starfleet exec deployment/shuttle -- printenv mode port
```

```text
orbit
8080
```

## Apply again

Apply the same file a second time:

```sh
kubectl apply -f shuttle.yaml
```

```text
configmap/shuttle-config unchanged
deployment.apps/shuttle unchanged
```

Nothing differs between the file and the cluster, so nothing changes. This is why a manifest is safe to apply again: you change the file and apply it, and only the difference reaches the cluster.

![Diagram: kubectl create with dry-run client writes a draft manifest, you edit it into shuttle.yaml with a ConfigMap and a Deployment separated by three dashes, and kubectl apply sends both objects to the API server](images/manifest-flow.svg)

The drawing shows the path from a draft to running objects. `kubectl` writes the draft, you edit it into the file you keep, and `kubectl apply` sends every object in the file to the API server.

Remove both objects with the same file:

```sh
kubectl delete -f shuttle.yaml
```

```text
configmap "shuttle-config" deleted from starfleet namespace
deployment.apps "shuttle" deleted from starfleet namespace
```

You can now generate a draft, write a manifest with several objects, apply it, and remove it again. The next part shows what happens when the file has a mistake.

## Common pitfalls

> [!WARNING]
> - Put the values of a ConfigMap in quotes when YAML would read them as something else: `"8080"`, `"true"`, `"yes"`, `"1.0"`.
> - YAML uses spaces, never tabs. A field that is indented one level too far or too short belongs to a different parent.
> - `--dry-run=client` only builds the object on your machine. It does not ask the API server, so it does not catch every mistake.
