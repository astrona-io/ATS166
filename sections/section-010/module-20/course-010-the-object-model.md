# The Object Model

A cluster offers dozens of resource types, and a real project adds more. Learning each type by heart does not work. What does work is knowing the structure every object shares, and where to look up the rest. This part shows that structure, and the API groups and versions that the `apiVersion` field names.

## Every object has four parts

A Kubernetes **object** is a record that the API server stores in etcd, the database of the cluster. Each object describes one thing you want in the cluster, such as a namespace, a pod or a Deployment. Read a namespace that already exists:

```sh
kubectl get namespace starfleet -o yaml
```

```text
apiVersion: v1
kind: Namespace
metadata:
  annotations:
    kubectl.kubernetes.io/last-applied-configuration: |
      {"apiVersion":"v1","kind":"Namespace","metadata":{"annotations":{},"name":"starfleet"}}
  creationTimestamp: "2026-12-01T12:19:11Z"
  labels:
    kubernetes.io/metadata.name: starfleet
  name: starfleet
  resourceVersion: "1845"
  uid: dd14e16a-90ff-492c-9a84-03bf1f864704
spec:
  finalizers:
  - kubernetes
status:
  phase: Active
```

The time, `resourceVersion` and `uid` differ on your screen. Every object has the same top-level fields:

- `apiVersion` and `kind` name the type: here, a `Namespace` from the API version `v1`.
- `metadata` identifies the object: its `name`, its namespace if it has one, labels, annotations, and fields the API server sets, such as `uid` and `creationTimestamp`.
- `spec` is the desired state: what you want.
- `status` is the current state: what the cluster reports. A controller writes it, not you.

A few types, such as ConfigMap, have no `spec` and no `status`. They hold data in other fields, such as `data`.

![Diagram: the four top-level fields of an object: apiVersion and kind name the type, metadata identifies the object, spec is written by you, status is written by a controller](images/object-anatomy.svg)

The drawing shows who writes which part. You write `apiVersion`, `kind`, part of `metadata`, and `spec`. The API server adds the rest of `metadata` and fills in defaults. A controller writes `status`.

## API groups and versions

The API server sorts resource types into **API groups**. A group is a set of related types with its own version. The `apiVersion` field is the group and the version, joined by a slash. The core group has no name, so its types use only the version, `v1`. List the groups and versions your cluster serves:

```sh
kubectl api-versions
```

```text
admissionregistration.k8s.io/v1
apiextensions.k8s.io/v1
apiregistration.k8s.io/v1
apps/v1
authentication.k8s.io/v1
authorization.k8s.io/v1
autoscaling/v1
autoscaling/v2
batch/v1
certificates.k8s.io/v1
coordination.k8s.io/v1
discovery.k8s.io/v1
events.k8s.io/v1
flowcontrol.apiserver.k8s.io/v1
networking.k8s.io/v1
node.k8s.io/v1
policy/v1
rbac.authorization.k8s.io/v1
resource.k8s.io/v1
scheduling.k8s.io/v1
storage.k8s.io/v1
v1
```

A version goes through stages. An `alpha` version, such as `v1alpha1`, is off by default and may change. A `beta` version, such as `v1beta1`, is close to final. A stable version, such as `v1`, stays. When a type becomes stable, the old beta version is removed after some releases, and manifests that still use it stop working.

## Find the group of a type

`kubectl api-resources` lists the types with their group and version in the `APIVERSION` column. The option `--api-group` keeps one group:

```sh
kubectl api-resources --api-group=apps
```

```text
NAME                  SHORTNAMES   APIVERSION   NAMESPACED   KIND
controllerrevisions                apps/v1      true         ControllerRevision
daemonsets            ds           apps/v1      true         DaemonSet
deployments           deploy       apps/v1      true         Deployment
replicasets           rs           apps/v1      true         ReplicaSet
statefulsets          sts          apps/v1      true         StatefulSet
```

A Deployment is in the group `apps` at version `v1`, so its manifest starts with `apiVersion: apps/v1`. A pod, a Service and a ConfigMap are in the core group, so theirs start with `apiVersion: v1`.

## Namespaced and cluster-scoped types

Most objects live in a namespace. Some describe the whole cluster and have no namespace; they are **cluster-scoped**. The option `--namespaced=false` lists them. The output is shortened to the first lines:

```sh
kubectl api-resources --namespaced=false | head -n 6
```

```text
NAME                                SHORTNAMES   APIVERSION                        NAMESPACED   KIND
componentstatuses                   cs           v1                                false        ComponentStatus
namespaces                          ns           v1                                false        Namespace
nodes                               no           v1                                false        Node
persistentvolumes                   pv           v1                                false        PersistentVolume
mutatingwebhookconfigurations                    admissionregistration.k8s.io/v1   false        MutatingWebhookConfiguration
```

A namespace cannot live in a namespace, and a node serves every namespace. For these types, `-n` has no effect and a manifest has no `metadata.namespace`.

## Look up the fields of a type

`kubectl explain` prints the group, kind and version of a type, and the documentation of each field. It also shows the field type, which tells you how to write the value:

```sh
kubectl explain configmap.data
```

```text
KIND:       ConfigMap
VERSION:    v1

FIELD: data <map[string]string>


DESCRIPTION:
    Data contains the configuration data. Each key must consist of alphanumeric
    characters, '-', '_' or '.'. Values with non-UTF-8 byte sequences must use
    the BinaryData field. The keys stored in Data must not overlap with the keys
    in the BinaryData field, this is enforced during validation process.
```

`map[string]string` means a map whose keys and values are both strings. That matters in the next part: in YAML, `8080` is a number, not a string.

You now know the four parts of every object, how `apiVersion` names a group and a version, and how to find the group, scope and fields of any type. The next part puts that into a manifest.

## Common pitfalls

> [!WARNING]
> - `apiVersion` is the group and the version, such as `apps/v1`. Writing only `v1` for a Deployment tells the API server to look in the core group, where there is no Deployment.
> - Do not write `status` in a manifest. A controller owns it and overwrites it.
> - A `metadata.namespace` on a cluster-scoped object, such as a Namespace, is ignored. A namespaced object without one goes to the namespace of your context.
