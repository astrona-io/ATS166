# How kubectl Talks To The API Server

When you type `kubectl get pods`, two questions need an answer before anything happens: which cluster, and who are you? A beginner often works with more than one cluster, for example a kind cluster on the laptop and a test cluster at work. A command sent to the wrong cluster is one of the most common and most costly mistakes. This part shows where `kubectl` finds the answers, and what it sends once it knows them.

## The kubeconfig file

`kubectl` is a command-line client. It has no state of its own. It reads a kubeconfig, a YAML file that lists clusters, users and contexts. By default this is `~/.kube/config`; the `KUBECONFIG` environment variable can point to another file. Your playground terminal already has its own kubeconfig.

A kubeconfig has three lists:

- A **cluster** entry holds the address of an API server and the certificate that proves the server is real.
- A **user** entry holds the credentials `kubectl` sends, for example a client certificate or a token.
- A **context** joins one cluster and one user, and can name a default namespace.

The `current-context` line picks the context that `kubectl` uses. List the contexts:

```sh
kubectl config get-contexts
```

```text
CURRENT   NAME                                   CLUSTER                                AUTHINFO                               NAMESPACE
*         kind-astro-ats-166-playground-010-01   kind-astro-ats-166-playground-010-01   kind-astro-ats-166-playground-010-01
```

The star marks the current context. `AUTHINFO` is the user entry. The `NAMESPACE` column is empty, so commands use the namespace `default` unless you add `-n`.

## Read the current context

`kubectl config view` prints the kubeconfig. With `--minify`, it prints only the parts the current context uses:

```sh
kubectl config view --minify
```

```text
apiVersion: v1
clusters:
- cluster:
    certificate-authority-data: DATA+OMITTED
    server: https://127.0.0.1:54211
  name: kind-astro-ats-166-playground-010-01
contexts:
- context:
    cluster: kind-astro-ats-166-playground-010-01
    user: kind-astro-ats-166-playground-010-01
  name: kind-astro-ats-166-playground-010-01
current-context: kind-astro-ats-166-playground-010-01
kind: Config
preferences: {}
users:
- name: kind-astro-ats-166-playground-010-01
  user:
    client-certificate-data: DATA+OMITTED
    client-key-data: DATA+OMITTED
```

The `server` line is the address of the API server. kind publishes it on a random local port, so your port is different. `kubectl` hides the certificate data and prints `DATA+OMITTED`, because the user's key is a secret: anyone with this file can act as you on the cluster.

![Diagram: kubectl reads the kubeconfig, picks the current context, and sends an HTTPS request with the user's credentials to the API server of that cluster](images/kubeconfig-context.svg)

The drawing shows the path. The current context names one cluster and one user. `kubectl` takes the server address from the cluster entry, the credentials from the user entry, and sends the request there.

## Check that the cluster answers

`kubectl cluster-info` asks the API server for its address and a few cluster services:

```sh
kubectl cluster-info
```

```text
Kubernetes control plane is running at https://127.0.0.1:54211
CoreDNS is running at https://127.0.0.1:54211/api/v1/namespaces/kube-system/services/kube-dns:dns/proxy

To further debug and diagnose cluster problems, use 'kubectl cluster-info dump'.
```

If the API server does not answer, this command fails with a connection error. It is a quick first check when nothing works.

## See the HTTP requests

Every `kubectl` command becomes one or more HTTPS requests to the API server. The API server checks who you are and whether you may do it, reads or writes the object in etcd (the database of the cluster), and answers with JSON. The `-v` option raises the log level of `kubectl`; at level 6, it prints each request:

```sh
kubectl get pods -n starfleet -v=6
```

```text
I1201 13:11:27.597364   79045 round_trippers.go:632] "Response" verb="GET" url="https://127.0.0.1:54211/api/v1/namespaces/starfleet/pods?limit=500" status="200 OK" milliseconds=8
NAME                      READY   STATUS    RESTARTS   AGE
bridge-7cb6bf8946-qrxcm   1/1     Running   0          18s
bridge-7cb6bf8946-rnqp4   1/1     Running   0          18s
shuttle                   1/1     Running   0          18s
```

The output is shortened to the request line and the table. The URL shows the shape of every API path: `/api/v1` is the core API group and its version, then the namespace, then the resource type `pods`. `kubectl get nodes` sends `GET /api/v1/nodes`, without a namespace, because nodes do not belong to a namespace. Your pod names end with other random characters, and the ages differ too.

## Find the resource types

`kubectl api-resources` asks the API server which resource types it serves:

```sh
kubectl api-resources | head -n 12
```

```text
NAME                     SHORTNAMES   APIVERSION   NAMESPACED   KIND
bindings                              v1           true         Binding
componentstatuses        cs           v1           false        ComponentStatus
configmaps               cm           v1           true         ConfigMap
endpoints                ep           v1           true         Endpoints
events                   ev           v1           true         Event
limitranges              limits       v1           true         LimitRange
namespaces               ns           v1           false        Namespace
nodes                    no           v1           false        Node
persistentvolumeclaims   pvc          v1           true         PersistentVolumeClaim
persistentvolumes        pv           v1           false        PersistentVolume
pods                     po           v1           true         Pod
```

`NAME` is the resource name in the URL. `SHORTNAMES` are abbreviations `kubectl` accepts, so `kubectl get po` and `kubectl get pods` are the same. `NAMESPACED` says whether objects of that type live in a namespace. `KIND` is the type name you write in a manifest.

You now know where `kubectl` finds its cluster, how to check which one it uses, and that each command is an HTTP request to the API server. The next part uses those requests to read objects.

## Common pitfalls

> [!WARNING]
> - Check the current context before a command that changes something. `kubectl config get-contexts` shows the star; one wrong context sends your change to another cluster.
> - The kubeconfig holds credentials. Do not share it, paste it into a chat or commit it to Git.
> - Without `-n`, `kubectl` uses the namespace of the context, which is usually `default`. "No resources found" often means the wrong namespace, not a missing object.
