# Fix And Apply A Broken Manifest — Solution

You solve this lab with `nano`, `kubectl apply` and its server dry run. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

## Step 1: look at the starting state

Apply the manifest once and read the errors:

```sh
kubectl apply -f ~/resources/shuttle.yaml
```

The output has two errors:

```text
resource mapping not found for name: "shuttle" namespace: "starfleet-166-010-02-01" from "/home/student/resources/shuttle.yaml": no matches for kind "Deployment" in version "apps/v1beta1"
ensure CRDs are installed first
Error from server (BadRequest): error when creating "/home/student/resources/shuttle.yaml": ConfigMap in version "v1" cannot be handled as a ConfigMap: json: cannot unmarshal number into Go struct field ConfigMap.data of type string
```

The path in your output may differ. Nothing was created.

## Step 2: fix the ConfigMap (check `configmap-applied`)

The values in a ConfigMap's `data` must be strings. YAML reads `8080` as a number. Open the manifest in `nano`:

```sh
nano ~/resources/shuttle.yaml
```

Put the port in quotes, so the line reads:

```yaml
  port: "8080"
```

## Step 3: fix the Deployment (check `deployment-applied`)

In the same file, the API server does not serve Deployments in `apps/v1beta1`. Change the `apiVersion` of the Deployment to:

```yaml
apiVersion: apps/v1
```

Save with Ctrl+O and Enter, and leave with Ctrl+X. Ask the API server to check the whole file without saving anything:

```sh
kubectl apply -f ~/resources/shuttle.yaml --dry-run=server
```

The output reports one more error: `strict decoding error: unknown field "spec.replica"`. The field is called `replicas`. Open the file again and change the line to:

```yaml
  replicas: 2
```

Run the server dry run again. It prints `configmap/shuttle-config created (server dry run)` and `deployment.apps/shuttle created (server dry run)`.

## Step 4: apply the manifest

```sh
kubectl apply -f ~/resources/shuttle.yaml
kubectl -n starfleet-166-010-02-01 rollout status deployment/shuttle
```

The apply prints `configmap/shuttle-config created` and `deployment.apps/shuttle created`, and the rollout ends with `deployment "shuttle" successfully rolled out`. Check that the pods see the ConfigMap:

```sh
kubectl -n starfleet-166-010-02-01 exec deployment/shuttle -- printenv mode port
```

It prints `orbit` and `8080`.

## Check your work

```sh
astrona submit
```

Every check passes.
