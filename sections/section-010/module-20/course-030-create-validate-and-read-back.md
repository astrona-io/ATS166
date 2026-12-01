# Create, Validate And Read Back

A manifest that looks fine can still be wrong: an old API version, a number where the API expects a string, a field name with a typo. The API server checks every object before it stores it, and its error message names the problem. This part walks through a broken manifest, one error at a time, then reads back the object the API server stored.

## A manifest with three mistakes

Open `broken.yaml` in `nano` and add this. It has three mistakes on purpose:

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

Apply it:

```sh
kubectl apply -f broken.yaml
```

```text
resource mapping not found for name: "shuttle" namespace: "starfleet" from "broken.yaml": no matches for kind "Deployment" in version "apps/v1beta1"
ensure CRDs are installed first
Error from server (BadRequest): error when creating "broken.yaml": ConfigMap in version "v1" cannot be handled as a ConfigMap: json: cannot unmarshal number into Go struct field ConfigMap.data of type string
```

Each object gets its own error, and neither object was created. The two errors come from two different places.

## Error 1: the type is not found

The first error comes from `kubectl` itself. Before it sends an object, `kubectl` asks the API server which resource serves the kind `Deployment` in the version `apps/v1beta1`. The API server no longer serves that version, so there is no match. The hint about CRDs (custom resource definitions, which add new types) appears because an unknown kind is often a custom one. Here the fix is the version: change the line to `apiVersion: apps/v1`.

## Error 2: the value has the wrong type

The second error comes from the API server. It turns the JSON it receives into a ConfigMap, and the field `data` holds only strings. YAML read `8080` as a number, so the API server answers `BadRequest`. The fix is quotes: `port: "8080"`. After both fixes, apply again:

```sh
kubectl apply -f broken.yaml
```

```text
configmap/shuttle-config created
Error from server (BadRequest): error when creating "broken.yaml": Deployment in version "v1" cannot be handled as a Deployment: strict decoding error: unknown field "spec.replica"
```

The ConfigMap is now valid and was created. The Deployment shows the next mistake.

## Error 3: the field does not exist

The API server decodes manifests strictly: a field it does not know is an error. `replica` is not a field of a Deployment spec; the field is `replicas`. Without this check, the Deployment would get the default of one replica, and you would not notice the typo.

Fix the line to `replicas: 2`. Before you apply, ask the API server to check the whole file without storing anything:

```sh
kubectl apply -f broken.yaml --dry-run=server
```

```text
configmap/shuttle-config unchanged (server dry run)
deployment.apps/shuttle created (server dry run)
```

`--dry-run=server` sends the request through every check of the API server, the same as a real request, but nothing reaches etcd. Use it before you apply a file you are not sure about. Now apply for real:

```sh
kubectl apply -f broken.yaml
```

```text
configmap/shuttle-config unchanged
deployment.apps/shuttle created
```

![Diagram: the checks a manifest passes: kubectl maps apiVersion and kind to a resource, the API server decodes the JSON strictly and checks field types, validation checks rules such as selector and labels, and only then the object is stored in etcd](images/apply-checks.svg)

The drawing shows the order of the checks. A mistake stops the object at the first check it fails, which is why the errors appeared one after the other.

## Read back what the API server stored

The object in the cluster has more than you wrote. Read the Deployment back. The output is shortened to `metadata` and `spec`:

```sh
kubectl -n starfleet get deployment shuttle -o yaml
```

```text
metadata:
  annotations:
    deployment.kubernetes.io/revision: "1"
    kubectl.kubernetes.io/last-applied-configuration: |
      {"apiVersion":"apps/v1","kind":"Deployment","metadata":{"annotations":{},"name":"shuttle","namespace":"starfleet"},"spec":{"replicas":2,"selector":{"matchLabels":{"app":"shuttle"}},"template":{"metadata":{"labels":{"app":"shuttle"}},"spec":{"containers":[{"envFrom":[{"configMapRef":{"name":"shuttle-config"}}],"image":"docker.io/library/nginx:1.30.8-alpine","name":"web"}]}}}}
  creationTimestamp: "2026-12-01T12:30:48Z"
  generation: 1
  name: shuttle
  namespace: starfleet
  resourceVersion: "3156"
  uid: 6a534c2f-b71c-47ea-923f-eeb9e4df15f6
spec:
  progressDeadlineSeconds: 600
  replicas: 2
  revisionHistoryLimit: 10
  selector:
    matchLabels:
      app: shuttle
  strategy:
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 25%
    type: RollingUpdate
  template:
    metadata:
      labels:
        app: shuttle
    spec:
      containers:
      - envFrom:
        - configMapRef:
            name: shuttle-config
        image: docker.io/library/nginx:1.30.8-alpine
        imagePullPolicy: IfNotPresent
        name: web
        resources: {}
        terminationMessagePath: /dev/termination-log
        terminationMessagePolicy: File
      dnsPolicy: ClusterFirst
      restartPolicy: Always
      schedulerName: default-scheduler
      securityContext: {}
      terminationGracePeriodSeconds: 30
```

Three kinds of additions appear. The API server set `uid`, `creationTimestamp`, `resourceVersion` and `generation`, and filled every field you left out with its default, such as `revisionHistoryLimit: 10`, the `RollingUpdate` strategy and `restartPolicy: Always`. `kubectl apply` stored your file in the annotation `kubectl.kubernetes.io/last-applied-configuration`; the next apply compares against it. The Deployment controller added the `revision` annotation, and below `spec` it writes `status` with `readyReplicas: 2` and its conditions.

When you compare a file with the live object, look for your own fields. The defaults are not a change; they were always there.

Remove both objects:

```sh
kubectl delete -f broken.yaml
```

You can now read the three kinds of error a manifest meets, test a file with a server dry run, and tell your own fields from the defaults and the status in a live object. The lab after this page gives you a broken manifest to fix.

## Common pitfalls

> [!WARNING]
> - Fix one error, then apply again. A later error often appears only after the earlier one is gone.
> - `selector.matchLabels` must match `template.metadata.labels`. Otherwise the API server answers: ``spec.template.metadata.labels: Invalid value: {"app":"other"}: `selector` does not match template `labels` ``.
> - The selector of a Deployment cannot change after creation: ``spec.selector: Invalid value: ... field is immutable``. To change it, delete the Deployment and create it again.
> - Do not copy a live object with all its defaults back into your file. Keep the file short; the defaults come back on their own.
