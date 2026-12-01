# Summary

`kubectl` is a client of the API server. It reads a kubeconfig to find the cluster: a context joins one cluster entry, with the server address, and one user entry, with the credentials. The current context decides where every command goes, so check it before you change anything. Each command becomes an HTTPS request to the API server, which `-v=6` makes visible, and `kubectl api-resources` lists the resource types the server offers, with their short names and whether they live in a namespace.

To read objects, `kubectl get` prints a table, `-o wide` adds columns, and `-o custom-columns` or `-o jsonpath` pick exactly the fields you need. `kubectl describe` writes a report about one object, with its events. `kubectl explain` prints the API documentation of any field.

To debug a pod, start with its status, then read its events, then its logs. A container that never starts, such as one in `ImagePullBackOff`, leaves its cause in the events. A container that starts and exits, such as one in `CrashLoopBackOff`, leaves its cause in the log of the last run. `kubectl exec` runs a command inside a running container, and `kubectl port-forward` connects a local port to a port of a pod. Fix the object that owns a broken pod, usually the Deployment, not the pod itself.

Key facts to remember:

- kubeconfig: clusters, users, contexts; the current context picks one cluster and one user.
- `kubectl config get-contexts` and `kubectl config view --minify` show where commands go.
- `get` for tables and values, `describe` for a report with events, `explain` for field documentation.
- Status, then events, then logs (`--previous` after a restart), then `exec` and `port-forward`.
- `ImagePullBackOff`: check the image name. `CrashLoopBackOff`: read the logs.

<!-- astrona:playground:destroy -->
