# Get, Describe And Explain

A cluster holds many objects, and each object has dozens of fields. Most of the time you need only a few of them: which node a pod runs on, which image it uses, why it is not ready. This part shows the three commands that read objects, and the output formats that pick out exactly the value you need.

## List objects with get

`kubectl get` lists objects of one type in a short table. The option `-o wide` adds more columns:

```sh
kubectl -n starfleet get pods -o wide
```

```text
NAME                      READY   STATUS    RESTARTS   AGE   IP           NODE                                     NOMINATED NODE   READINESS GATES
bridge-7cb6bf8946-qrxcm   1/1     Running   0          18s   10.244.1.2   astro-ats-166-playground-010-01-worker   <none>           <none>
bridge-7cb6bf8946-rnqp4   1/1     Running   0          18s   10.244.1.4   astro-ats-166-playground-010-01-worker   <none>           <none>
shuttle                   1/1     Running   0          18s   10.244.1.3   astro-ats-166-playground-010-01-worker   <none>           <none>
```

`READY` counts the ready containers of the pod. `RESTARTS` counts how often the kubelet restarted a container. `IP` is the address of the pod, and `NODE` is the node it runs on. Your IP addresses differ.

## Choose your own columns

The API server sends the whole object as JSON, and `kubectl` prints only some fields. With `-o custom-columns`, you choose the columns yourself. Each column is a name and a path into the object:

```sh
kubectl -n starfleet get pods -o custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[0].image,NODE:.spec.nodeName
```

```text
NAME                      IMAGE                                   NODE
bridge-7cb6bf8946-qrxcm   docker.io/library/nginx:1.30.8-alpine   astro-ats-166-playground-010-01-worker
bridge-7cb6bf8946-rnqp4   docker.io/library/nginx:1.30.8-alpine   astro-ats-166-playground-010-01-worker
shuttle                   docker.io/library/busybox:1.37.0        astro-ats-166-playground-010-01-worker
```

The path `.spec.containers[0].image` means: the field `spec`, then the list `containers`, its first item, then `image`. The paths follow the structure of the object, which you can see in full with `-o yaml` or `-o json`.

## Print one value with jsonpath

In a script, you often need a single value without a table. `-o jsonpath` prints only what the template selects:

```sh
kubectl -n starfleet get pod shuttle -o jsonpath='{.status.podIP}'
```

```text
10.244.1.3
```

The template uses the same paths as custom columns, inside `{ }`. jsonpath prints no line break at the end, so the next prompt starts on the same line; add `; echo` to the command if that bothers you. Put the template in single quotes, so the shell does not change the braces.

## Read the details with describe

`kubectl describe` collects everything about one object into a long, readable report. It adds the events that belong to the object, which `get` does not show. The output below is shortened to the parts you read most often:

```sh
kubectl -n starfleet describe pod shuttle
```

```text
Name:             shuttle
Namespace:        starfleet
Node:             astro-ats-166-playground-010-01-worker/10.89.0.25
Labels:           app=shuttle
Status:           Running
IP:               10.244.1.3
Containers:
  shuttle:
    Image:         docker.io/library/busybox:1.37.0
    Command:
      sh
      -c
      i=0; while true; do i=$((i+1)); echo "shuttle check $i: all systems nominal"; sleep 10; done
    State:          Running
      Started:      Tue, 01 Dec 2026 13:11:18 +0100
    Ready:          True
    Restart Count:  0
Events:
  Type    Reason     Age   From               Message
  ----    ------     ----  ----               -------
  Normal  Scheduled  23s   default-scheduler  Successfully assigned starfleet/shuttle to astro-ats-166-playground-010-01-worker
  Normal  Pulling    22s   kubelet            spec.containers{shuttle}: Pulling image "docker.io/library/busybox:1.37.0"
  Normal  Pulled     15s   kubelet            spec.containers{shuttle}: Successfully pulled image "docker.io/library/busybox:1.37.0" in 2.269s (7.252s including waiting). Image size: 1911395 bytes.
  Normal  Created    15s   kubelet            spec.containers{shuttle}: Container created
  Normal  Started    14s   kubelet            spec.containers{shuttle}: Container started
```

The events tell the story of the pod in order. The scheduler (`default-scheduler`) picked a node. Then the kubelet on that node pulled the image, created the container and started it. The `From` column names the component that acted. In your playground the image is preloaded, so the `Pulled` event says the image was already present.

## Look up a field with explain

You do not need to remember every field. `kubectl explain` reads the API's own documentation for a field:

```sh
kubectl explain pod.spec.containers.image
```

```text
KIND:       Pod
VERSION:    v1

FIELD: image <string>


DESCRIPTION:
    Container image name. More info:
    https://kubernetes.io/docs/concepts/containers/images This field is optional
    to allow higher level config management to default or override container
    images in workload controllers like Deployments and StatefulSets.
```

The path is the kind in lower case, followed by the field names. `<string>` is the type of the field. Without a field path, `kubectl explain pod` lists the top-level fields, and `--recursive` prints the whole tree. The answer comes from the API server, so it always matches your cluster's version.

![Diagram: three ways to read one object: get for a table or one value, describe for a report with events, explain for the documentation of a field](images/get-describe-explain.svg)

The drawing sums it up. `get` reads objects and formats them the way you ask. `describe` writes a report about one object, with its events. `explain` does not read an object at all: it reads the documentation of a type.

You can now list objects, pick out a single field, read the full story of one object, and look up what a field means. The next part uses these commands to find out why a pod fails.

## Common pitfalls

> [!WARNING]
> - jsonpath and custom-columns paths start with a dot and use the field names exactly as in `-o yaml`, with the same upper and lower case. A wrong path is not an error: jsonpath prints nothing, and custom columns print `<none>`.
> - Events are kept for about one hour. An old problem may have no events left; the pod's `status` still shows its current state.
> - `kubectl explain` needs the kind, not the name of an object: `kubectl explain pod.spec`, not `kubectl explain shuttle`.
