# Summary

Every Kubernetes object has the same structure. `apiVersion` and `kind` name its type, `metadata` names the object and holds its labels and annotations, `spec` is the desired state you write, and `status` is the current state a controller writes. The `apiVersion` joins an API group and a version, such as `apps/v1`; the core group has no name and uses only `v1`. `kubectl api-versions`, `kubectl api-resources` and `kubectl explain` tell you the group, the scope and the fields of any type.

A manifest is a YAML file with one or more objects, separated by `---`. `kubectl create ... --dry-run=client -o yaml` writes a first draft. `kubectl apply -f` creates or updates every object in the file, and applying the same file again changes nothing. `kubectl delete -f` removes the objects again.

The API server checks each object before it stores it in etcd. An unknown `apiVersion` or `kind` fails first, then a value of the wrong type, then an unknown field, then rules such as a selector that must match the template labels. `--dry-run=server` runs all of these checks without storing anything. A stored object carries more than your file: fields set by the API server, defaults, the last-applied configuration, and the status.

Key facts to remember:

- Four top-level fields: `apiVersion`, `kind`, `metadata`, `spec` (plus `status` from the cluster).
- `apiVersion` is `group/version`; Deployments are `apps/v1`, pods and ConfigMaps are `v1`.
- Namespaces and nodes are cluster-scoped; most other objects live in a namespace.
- ConfigMap values are strings, so quote numbers and words such as `yes`.
- `--dry-run=client` builds on your machine; `--dry-run=server` runs every check of the API server.

<!-- astrona:playground:destroy -->
