# How Kubernetes Uses Labels

Labels are not only for people who run `kubectl get -l`. Kubernetes objects find each other by labels: a Service finds the pods that receive its traffic, and a Deployment, through its ReplicaSet, finds the pods it counts. A pod with a wrong label gets traffic it should not, or loses traffic it should get. This part follows both links, and changes a label to show what the controllers do.

## A Service selects its pods

A **Service** gives a group of pods one stable IP address and spreads requests over them. It names the group with a label selector, not with pod names, because pods come and go. Look at the Service `scout`:

```sh
kubectl -n starfleet describe service scout
```

```text
Name:                     scout
Namespace:                starfleet
Labels:                   <none>
Annotations:              <none>
Selector:                 app=scout
Type:                     ClusterIP
IP Family Policy:         SingleStack
IP Families:              IPv4
IP:                       10.96.161.209
IPs:                      10.96.161.209
Port:                     <unset>  80/TCP
TargetPort:               80/TCP
Endpoints:                10.244.1.36:80,10.244.1.37:80
Session Affinity:         None
Internal Traffic Policy:  Cluster
Events:                   <none>
```

The IP addresses differ on your screen. `Selector` is the query, and `Endpoints` are the addresses of the pods that match it. The EndpointSlice controller in the control plane keeps that list current: it watches pods, and for each ready pod that matches the selector, it writes the pod's IP address into an **EndpointSlice**, an object that lists the endpoints of a Service:

```sh
kubectl -n starfleet get endpointslices -l kubernetes.io/service-name=scout
```

```text
NAME          ADDRESSTYPE   PORTS   ENDPOINTS                 AGE
scout-gxvnc   IPv4          80      10.244.1.36,10.244.1.37   32s
```

Compare the addresses with `kubectl -n starfleet get pods -l app=scout -o wide`: they are the IP addresses of the two `scout` pods. kube-proxy on each node reads the EndpointSlices and sends the traffic of the Service to those addresses.

## A Deployment owns pods through a selector

A Deployment has a selector too, in `spec.selector`. Its ReplicaSet uses that selector, plus the `pod-template-hash` label, to count the pods it owns. Each owned pod names its ReplicaSet in `metadata.ownerReferences`:

```sh
kubectl -n starfleet get pod scout-584b8c685b-vpkhc -o jsonpath='{.metadata.ownerReferences[0].kind}/{.metadata.ownerReferences[0].name}'
```

```text
ReplicaSet/scout-584b8c685b
```

Use a name of one of your own `scout` pods. Because the selector is the link, the API server enforces two rules. The labels in the pod template must match the selector, or it rejects the Deployment with `` `selector` does not match template `labels` ``. And the selector cannot change after the Deployment is created: the API server answers `field is immutable`.

## Change a label and watch the controllers

Change the `app` label of one `scout` pod. Use the name of one of your pods:

```sh
kubectl -n starfleet label pod scout-584b8c685b-hq82n app=quarantine --overwrite
kubectl -n starfleet get pods -L app
```

```text
pod/scout-584b8c685b-hq82n labeled
NAME                     READY   STATUS    RESTARTS   AGE   APP
drifter                  1/1     Running   0          36s   drifter
probe-584575bd98-r8dgp   1/1     Running   0          36s   probe
scout-584b8c685b-fdp49   1/1     Running   0          4s    scout
scout-584b8c685b-hq82n   1/1     Running   0          36s   quarantine
scout-584b8c685b-vpkhc   1/1     Running   0          36s   scout
```

Two controllers acted. The ReplicaSet controller no longer counted the pod as its own, so it had only one pod where it wants two, and it created `scout-584b8c685b-fdp49`. It also removed itself from the old pod's `ownerReferences`, so that pod is now a bare pod that nothing owns. The EndpointSlice controller took the old pod out of the Service:

```sh
kubectl -n starfleet get endpointslices -l kubernetes.io/service-name=scout
```

```text
NAME          ADDRESSTYPE   PORTS   ENDPOINTS                 AGE
scout-gxvnc   IPv4          80      10.244.1.37,10.244.1.41   36s
```

The old pod keeps running with no traffic, which is useful to inspect a pod that misbehaves without the Deployment or the Service touching it. Nothing will remove it, so delete it when you are done:

```sh
kubectl -n starfleet delete pod scout-584b8c685b-hq82n
```

![Diagram: the Service scout selects app=scout and its EndpointSlice lists the matching pods; the ReplicaSet owns pods with app=scout and the pod-template-hash; a pod relabelled app=quarantine leaves both, and the ReplicaSet creates a replacement](images/label-links.svg)

The drawing shows both links. A Service and a ReplicaSet never store a list of pods; they ask the selector again whenever pods change. A label change moves a pod in or out of both groups at once.

## Labels and annotations

Objects also carry **annotations**: keys and values in `metadata.annotations`. Annotations are for information that tools and people read, such as the last-applied configuration that `kubectl apply` stores, a description or a contact. They can be long, and no selector can query them. Labels are short and exist to be selected.

Kubernetes recommends a set of label keys with the prefix `app.kubernetes.io/`, so tools can read them the same way in every project. Examples are `app.kubernetes.io/name` for the application name, `app.kubernetes.io/instance` for one installation of it, and `app.kubernetes.io/part-of` for the larger system it belongs to.

You can now explain how a Service and a Deployment find their pods by labels, predict what the controllers do when a label changes, and tell labels from annotations. The lab after this page gives you a Service that selects the wrong pod.

## Common pitfalls

> [!WARNING]
> - A Service with a selector that matches no ready pod has no endpoints, and requests to it fail. Check `Endpoints` in `kubectl describe service` first.
> - A bare pod with labels that match a Service selector receives traffic too. The selector does not care who created the pod.
> - Change the labels of a Deployment's pods in its pod template. A label set by hand on a pod is lost when the pod is replaced.
