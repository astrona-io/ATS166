# Point A Service At The Right Pods — Solution

You solve this lab with `kubectl get`, `kubectl patch` and `kubectl label`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

## Step 1: look at the starting state

Show the labels of the pods and the selector of the Service:

```sh
kubectl -n starfleet-166-010-03-01 get pods --show-labels
kubectl -n starfleet-166-010-03-01 describe service scout
```

The two `scout` pods have `app=scout` and `pod-template-hash`, but no `tier`. The pod `decoy` has `app=scout,tier=web`. The Service selects `app=scout,tier=web`, so its `Endpoints` line shows only the IP address of `decoy`.

## Step 2: label the pods of the Deployment (check `service-endpoints`)

A label on a pod of a Deployment is lost when the pod is replaced, so add the label to the pod template. The selector of the Deployment stays `app=scout`:

```sh
kubectl -n starfleet-166-010-03-01 patch deployment scout --type=merge -p '{"spec":{"template":{"metadata":{"labels":{"tier":"web"}}}}}'
kubectl -n starfleet-166-010-03-01 rollout status deployment/scout
```

The Deployment controller replaces both pods with pods that carry `tier=web`.

## Step 3: take decoy out of the Service (check `service-endpoints`)

Remove the label `tier` from `decoy`. The pod keeps running, but it no longer matches the selector:

```sh
kubectl -n starfleet-166-010-03-01 label pod decoy tier-
kubectl -n starfleet-166-010-03-01 get endpointslices -l kubernetes.io/service-name=scout
```

The `ENDPOINTS` column now lists the two IP addresses of the `scout` pods. Compare them with `kubectl -n starfleet-166-010-03-01 get pods -o wide`.

## Step 4: create the labelled namespace (check `namespace-labelled`)

```sh
kubectl create namespace starfleet-staging-166-010-03-01
kubectl label namespace starfleet-staging-166-010-03-01 env=staging
kubectl get namespaces -l env=staging
```

The last command lists `starfleet-staging-166-010-03-01`.

## Check your work

```sh
astrona submit
```

Every check passes.
