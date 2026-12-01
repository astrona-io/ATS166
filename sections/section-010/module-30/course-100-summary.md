# Summary

A namespace groups objects, and a name must be unique only inside its namespace. Every cluster starts with `default`, `kube-system`, `kube-public` and `kube-node-lease`. `kubectl` works in the namespace of the context unless you pass `-n`, and `-A` covers every namespace. `kubectl config set-context --current --namespace=<name>` changes the default in your kubeconfig. Deleting a namespace deletes everything in it. Namespaces separate names, permissions and quotas, but not network traffic.

A label is a short key and value on an object. `--show-labels` and `-L` show labels, `kubectl label` adds them, `--overwrite` changes them, and `key-` removes them. A selector picks objects by their labels: `key=value` and `key!=value` test one value, `key in (a,b)` and `key notin (a,b)` test a set, and `key` and `!key` test whether the key exists. A comma joins requirements that must all match.

Kubernetes links objects through selectors. A Service selects its pods, and the EndpointSlice controller writes the IP addresses of the ready matching pods into EndpointSlices. A Deployment's ReplicaSet owns the pods that match its selector and records itself in their `ownerReferences`. When a pod's label changes, it leaves both groups, and the ReplicaSet creates a replacement. Annotations hold information for tools and people, and selectors cannot query them.

Key facts to remember:

- "No resources found in default namespace" usually means a missing `-n`.
- Nodes and namespaces are cluster-scoped; most other objects live in a namespace.
- A comma in a selector means "and".
- A Service's endpoints are the ready pods that match its selector, whoever created them.
- A Deployment's selector must match its template labels, and cannot change after creation.

<!-- astrona:playground:destroy -->
