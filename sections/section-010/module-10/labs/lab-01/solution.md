# Debug A Deployment And Collect Evidence — Solution

You solve this lab with `kubectl get`, `describe`, `set image`, `logs`, `exec` and `create configmap`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

## Step 1: look at the starting state

```sh
kubectl -n starfleet-166-010-01-01 get deployments,pods
```

The `probe` pod shows `ErrImagePull` or `ImagePullBackOff`, and `READY` of `probe` is `0/1`. The other pods run.

## Step 2: find and fix the image (check `image-fixed`)

Read the events of the failing pod:

```sh
kubectl -n starfleet-166-010-01-01 describe pod -l app=probe | tail -n 8
```

The `Failed` event says `Failed to pull image "docker.io/library/nginx:1.30.8-alpline"` and ends with `not found`. The tag has a typo: `alpline` instead of `alpine`. Set the right image on the container `web` of the Deployment, and wait for the rollout:

```sh
kubectl -n starfleet-166-010-01-01 set image deployment/probe web=docker.io/library/nginx:1.30.8-alpine
kubectl -n starfleet-166-010-01-01 rollout status deployment/probe
```

The rollout prints `deployment "probe" successfully rolled out`, and `kubectl -n starfleet-166-010-01-01 get deployment probe` shows `1/1`.

## Step 3: read the launch code (check `code-reported`)

```sh
kubectl -n starfleet-166-010-01-01 logs shuttle | head -n 3
```

The first line reads `shuttle boot: launch code` followed by eight hexadecimal characters, for example `7d0d5c96`. Your code is different. Note it.

## Step 4: read the token (check `token-reported`)

```sh
kubectl -n starfleet-166-010-01-01 exec deployment/bridge -c web -- cat /srv/bridge/token; echo
```

`kubectl exec` runs `cat` inside the container and prints the token, eight hexadecimal characters. The `echo` only adds a line break after it.

## Step 5: create the report

Put both values into one ConfigMap. Replace the two example values with yours:

```sh
kubectl -n starfleet-166-010-01-01 create configmap report --from-literal=code=7d0d5c96 --from-literal=token=7437e855
kubectl -n starfleet-166-010-01-01 get configmap report -o jsonpath='{.data}'; echo
```

The second command prints both keys with your values.

## Check your work

```sh
astrona submit
```

Every check passes.
