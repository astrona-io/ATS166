# Labels And Selectors

Names identify one object. Most questions are about groups, though: all pods of one application, all objects of the web tier, every namespace used for staging. A **label** is a key and a value that you attach to an object, such as `app=scout`. A **label selector** is a query that picks every object whose labels match. This part shows how to read, add, change and remove labels, and how to write selectors.

## Show the labels

`--show-labels` adds a column with all labels of each object:

```sh
kubectl -n starfleet get pods --show-labels
```

```text
NAME                     READY   STATUS    RESTARTS   AGE   LABELS
drifter                  1/1     Running   0          5s    app=drifter,tier=tools
probe-584575bd98-r8dgp   1/1     Running   0          5s    app=probe,pod-template-hash=584575bd98,tier=api
scout-584b8c685b-hq82n   1/1     Running   0          5s    app=scout,pod-template-hash=584b8c685b,tier=web
scout-584b8c685b-vpkhc   1/1     Running   0          5s    app=scout,pod-template-hash=584b8c685b,tier=web
```

The labels `app` and `tier` come from the manifests. The Deployment controller added `pod-template-hash`; it marks which version of the pod template a pod was made from. With many labels, the column gets long. `-L` shows chosen label keys as their own columns:

```sh
kubectl -n starfleet get pods -L app,tier
```

```text
NAME                     READY   STATUS    RESTARTS   AGE   APP       TIER
drifter                  1/1     Running   0          5s    drifter   tools
probe-584575bd98-r8dgp   1/1     Running   0          5s    probe     api
scout-584b8c685b-hq82n   1/1     Running   0          5s    scout     web
scout-584b8c685b-vpkhc   1/1     Running   0          5s    scout     web
```

## Select with equality

`-l` (short for `--selector`) keeps only the objects that match a selector. The simplest selector is `key=value`:

```sh
kubectl -n starfleet get pods -l tier=web
```

```text
NAME                     READY   STATUS    RESTARTS   AGE
scout-584b8c685b-hq82n   1/1     Running   0          6s
scout-584b8c685b-vpkhc   1/1     Running   0          6s
```

`key!=value` selects objects where the label has another value or is missing. A comma joins requirements, and an object must match all of them. `-l 'app=scout,tier!=web'` matches nothing here, because both `scout` pods have `tier=web`. The API server applies the selector, so only matching objects come back over the network.

## Select with sets

Set-based selectors test a key against a list of values, or test whether a key exists:

```sh
kubectl -n starfleet get pods -l 'tier in (web,api)'
```

```text
NAME                     READY   STATUS    RESTARTS   AGE
probe-584575bd98-r8dgp   1/1     Running   0          6s
scout-584b8c685b-hq82n   1/1     Running   0          6s
scout-584b8c685b-vpkhc   1/1     Running   0          6s
```

`tier notin (tools)` is the opposite. A key alone, such as `-l tier`, selects every object that has the key, whatever its value; `-l '!tier'` selects the objects without it. Put set-based selectors in single quotes, so the shell does not read the brackets or the `!`.

![Diagram: four pods with their app and tier labels, and three selectors: tier=web picks the two scout pods, tier in (web,api) adds the probe pod, and !tier picks none](images/selectors.svg)

The drawing shows the same pods and selectors. Each selector is a test that every pod's labels pass or fail.

## Add, change and remove a label

`kubectl label` adds a label to a running object:

```sh
kubectl -n starfleet label pod drifter owner=ops
```

```text
pod/drifter labeled
```

To change a label that already has a value, `kubectl` needs `--overwrite`. Without it, the command refuses:

```sh
kubectl -n starfleet label pod drifter tier=debug
```

```text
error: 'tier' already has a value (tools), and --overwrite is false
```

The same command with `--overwrite` prints `pod/drifter labeled`. A key followed by a minus sign removes the label:

```sh
kubectl -n starfleet label pod drifter owner-
```

```text
pod/drifter unlabeled
```

Set the `tier` label of `drifter` back with `kubectl -n starfleet label pod drifter tier=tools --overwrite`. A label you add by hand is not in the manifest. When the object is created again from the manifest, the label is gone, so put labels that must last in the manifest.

## Rules for keys and values

A key is a name of up to 63 characters, with an optional prefix such as `app.kubernetes.io/` in front. A value is up to 63 characters, or empty. Both use letters, digits, `-`, `_` and `.`, and start and end with a letter or digit. Prefixes that end in `kubernetes.io/` are reserved for Kubernetes itself, as in `kubernetes.io/metadata.name`, which the API server puts on every namespace.

You can now show labels, select objects by equality and by sets, and add, change and remove a label. The next part shows why the labels on pods matter so much.

## Common pitfalls

> [!WARNING]
> - A comma means "and". `-l app=scout,tier=api` needs both labels on the same object; to match either value, use `tier in (web,api)`.
> - `kubectl label` refuses to change an existing value without `--overwrite`.
> - Quote selectors with spaces, brackets or `!`, such as `-l '!tier'`, or the shell changes them before `kubectl` sees them.
