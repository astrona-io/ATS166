# Namespaces

Two teams both want a Deployment called `scout`. A test copy of an application needs the same object names as the production copy. In one flat list of objects, these names would collide. A **namespace** solves this: it is a cluster object that groups other objects, and a name must be unique only inside its namespace. This part shows how to list, use, create and remove namespaces.

## The namespaces of a new cluster

List the namespaces:

```sh
kubectl get namespaces
```

```text
NAME                 STATUS   AGE
default              Active   28m
kube-node-lease      Active   28m
kube-public          Active   28m
kube-system          Active   28m
local-path-storage   Active   27m
starfleet            Active   5s
```

The ages differ on your screen. Every cluster starts with four namespaces. `default` receives objects that name no namespace. `kube-system` holds the components of the cluster itself, such as CoreDNS and kube-proxy. `kube-public` holds a few objects that everyone may read. `kube-node-lease` holds one Lease object per node, which the kubelet renews to show that its node is alive. kind adds `local-path-storage` for its storage provisioner, and the playground added `starfleet`.

## Every command works in one namespace

Without `-n`, `kubectl` uses the namespace of your context, which is `default`:

```sh
kubectl get pods
```

```text
No resources found in default namespace.
```

The pods exist, but in another namespace. Name it with `-n`:

```sh
kubectl -n starfleet get pods
```

```text
NAME                     READY   STATUS    RESTARTS   AGE
drifter                  1/1     Running   0          5s
probe-584575bd98-r8dgp   1/1     Running   0          5s
scout-584b8c685b-hq82n   1/1     Running   0          5s
scout-584b8c685b-vpkhc   1/1     Running   0          5s
```

Pod names end with random characters, so yours differ. `-A` (short for `--all-namespaces`) lists objects of every namespace and adds a `NAMESPACE` column.

## Create a namespace

Create a namespace for a staging copy, and give it a label that says what it is for. A label is a key and a value on an object; the next part covers labels in detail:

```sh
kubectl create namespace starfleet-staging
kubectl label namespace starfleet-staging env=staging
```

```text
namespace/starfleet-staging created
namespace/starfleet-staging labeled
```

In a project, write the namespace as a manifest with `kind: Namespace` and apply it like any other object. Now create a Deployment with the same name as the one in `starfleet`:

```sh
kubectl -n starfleet-staging create deployment scout --image=docker.io/library/nginx:1.30.8-alpine
kubectl get deployments -A -l app=scout
```

```text
deployment.apps/scout created
NAMESPACE           NAME    READY   UP-TO-DATE   AVAILABLE   AGE
starfleet-staging   scout   1/1     1            1           1s
```

If `READY` shows `0/1`, the pod is still starting. `kubectl create deployment` gave the new Deployment the label `app=scout`; the Deployment in `starfleet` has no labels of its own, so it is not listed. The two Deployments share a name without a conflict, because each name is unique only inside its namespace.

![Diagram: a cluster with the namespaces starfleet and starfleet-staging, each holding its own Deployment called scout; nodes and namespaces themselves are outside every namespace](images/namespaces.svg)

The drawing shows what a namespace contains. Pods, Deployments, Services and ConfigMaps live inside one namespace. Nodes and namespaces themselves are cluster-scoped and belong to none. A namespace is a boundary for names, and for permissions and resource quotas, but not for the network: by default, a pod in one namespace can reach a pod in another.

## Change the default namespace of your context

Typing `-n starfleet` on every command is slow. The context in your kubeconfig can name a default namespace:

```sh
kubectl config set-context --current --namespace=starfleet
kubectl config get-contexts
```

```text
Context "kind-astro-ats-166-playground-010-03" modified.
CURRENT   NAME                                   CLUSTER                                AUTHINFO                               NAMESPACE
*         kind-astro-ats-166-playground-010-03   kind-astro-ats-166-playground-010-03   kind-astro-ats-166-playground-010-03   starfleet
```

`kubectl get pods` now lists the pods of `starfleet`. The change is in your kubeconfig only; the cluster does not know about it. Set it back, so the rest of the module works with `-n` as written:

```sh
kubectl config set-context --current --namespace=default
```

## Delete a namespace

Deleting a namespace deletes every object in it. Remove the staging copy:

```sh
kubectl delete namespace starfleet-staging
```

```text
namespace "starfleet-staging" deleted
```

While the namespace controller removes the objects inside, the namespace shows the status `Terminating`. Then it is gone.

You can now list namespaces, work in one with `-n` or a context default, and create and remove one. The next part looks at labels, which work across namespaces.

## Common pitfalls

> [!WARNING]
> - "No resources found in default namespace" usually means a missing `-n`, not a missing object.
> - `kubectl delete namespace` deletes everything inside it, with no question asked. Check the name before you press Enter.
> - A namespace does not block network traffic between pods. It separates names, not networks.
