# Playground Guide: Namespaces, Labels And Selectors

This playground is a kind cluster with one control plane node and one worker node. The namespace `starfleet` runs the Deployment `scout` with two pods (`app=scout`, `tier=web`), the Deployment `probe` with one pod (`app=probe`, `tier=api`), the bare pod `drifter` (`app=drifter`, `tier=tools`), and the Service `scout`, which selects `app=scout`.

## Connect to the playground

The terminal of the browser workspace is already connected. To work from a shell on your own computer instead, select the playground's kubeconfig and check the context:

```sh
export KUBECONFIG="$(astrona kubeconfig ats-166-playground-010-03)"
test "$(kubectl config current-context)" = "kind-astro-ats-166-playground-010-03" || exit 1
```

## Namespaces

```sh
kubectl get namespaces
kubectl create namespace starfleet-staging
kubectl label namespace starfleet-staging env=staging
kubectl get namespaces -l env=staging
kubectl delete namespace starfleet-staging
```

## Labels and selectors

```sh
kubectl -n starfleet get pods --show-labels
kubectl -n starfleet get pods -L app,tier
kubectl -n starfleet get pods -l tier=web
kubectl -n starfleet get pods -l 'tier in (web,api)'
kubectl -n starfleet get pods -l '!tier'
kubectl -n starfleet label pod drifter owner=ops
kubectl -n starfleet label pod drifter owner-
```

## How a Service uses its selector

```sh
kubectl -n starfleet describe service scout
kubectl -n starfleet get endpointslices -l kubernetes.io/service-name=scout
```

## Clean up

Every change above is undone by the command after it. The summary page of the module removes the playground.
