# Playground Guide: Read, Inspect And Debug With kubectl

This playground is a kind cluster with one control plane node and one worker node. The namespace `starfleet` runs the Deployment `bridge` (two nginx pods, container `web`) and the bare pod `shuttle`, which writes a log line every ten seconds.

## Connect to the playground

The terminal of the browser workspace is already connected. To work from a shell on your own computer instead, select the playground's kubeconfig and check the context:

```sh
export KUBECONFIG="$(astrona kubeconfig ats-166-playground-010-01)"
test "$(kubectl config current-context)" = "kind-astro-ats-166-playground-010-01" || exit 1
```

## How kubectl finds the cluster

```sh
kubectl config get-contexts
kubectl config view --minify
kubectl cluster-info
kubectl get pods -n starfleet -v=6
```

## Read objects

```sh
kubectl -n starfleet get pods -o wide
kubectl -n starfleet get pods -o custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[0].image
kubectl -n starfleet get pod shuttle -o jsonpath='{.status.podIP}'; echo
kubectl -n starfleet describe pod shuttle
kubectl explain pod.spec.containers.image
kubectl api-resources | head
```

## Debug a pod

Break a Deployment with a wrong image tag, read the events and fix it:

```sh
kubectl -n starfleet create deployment probe --image=docker.io/library/nginx:1.30.8-alpline
kubectl -n starfleet get pods
kubectl -n starfleet get events --field-selector type=Warning
kubectl -n starfleet set image deployment/probe nginx=docker.io/library/nginx:1.30.8-alpine
kubectl -n starfleet rollout status deployment/probe
```

Start a container that crashes, and read the log of the crashed run:

```sh
kubectl -n starfleet run crasher --image=docker.io/library/busybox:1.37.0 -- sh -c 'echo "error: course file /etc/starfleet/course is missing"; exit 1'
kubectl -n starfleet get pod crasher
kubectl -n starfleet logs crasher --previous
```

Look inside a running container, and reach it from your machine:

```sh
kubectl -n starfleet logs shuttle --tail=3
kubectl -n starfleet exec shuttle -- ps
kubectl -n starfleet port-forward deployment/bridge 8080:80
```

While the port-forward runs, open a second terminal and run `curl -sI http://127.0.0.1:8080`. Stop the port-forward with Ctrl+C.

## Clean up

```sh
kubectl -n starfleet delete deployment probe
kubectl -n starfleet delete pod crasher
```

The summary page of the module removes the playground.
