# Debug A Pod

Sooner or later, a pod does not run. `kubectl get pods` shows a status such as `ImagePullBackOff` or `CrashLoopBackOff`, and nothing more. The status names the symptom, not the cause. This part follows two broken pods from the symptom to the cause, and shows the tools that look inside a running container.

## A pod that cannot pull its image

Create a Deployment with a typo in the image tag, `alpline` instead of `alpine`:

```sh
kubectl -n starfleet create deployment probe --image=docker.io/library/nginx:1.30.8-alpline
kubectl -n starfleet get pods
```

```text
deployment.apps/probe created
NAME                      READY   STATUS             RESTARTS   AGE
bridge-7cb6bf8946-qrxcm   1/1     Running            0          41s
bridge-7cb6bf8946-rnqp4   1/1     Running            0          41s
probe-695bb5d7d4-88xkr    0/1     ImagePullBackOff   0          14s
shuttle                   1/1     Running            0          41s
```

The pod exists, but its container never started. The status alternates between `ErrImagePull` and `ImagePullBackOff`. "Back-off" means the kubelet waits longer after each failed attempt before it tries again.

## Read the events

The events of the pod hold the cause. The output is shortened to the `Events` table:

```sh
kubectl -n starfleet describe pod probe-695bb5d7d4-88xkr
```

```text
Events:
  Type     Reason     Age               From               Message
  ----     ------     ----              ----               -------
  Normal   Scheduled  14s               default-scheduler  Successfully assigned starfleet/probe-695bb5d7d4-88xkr to astro-ats-166-playground-010-01-worker
  Normal   BackOff    12s               kubelet            spec.containers{nginx}: Back-off pulling image "docker.io/library/nginx:1.30.8-alpline"
  Warning  Failed     12s               kubelet            spec.containers{nginx}: Error: ImagePullBackOff
  Normal   Pulling    1s (x2 over 13s)  kubelet            spec.containers{nginx}: Pulling image "docker.io/library/nginx:1.30.8-alpline"
  Warning  Failed     0s (x2 over 12s)  kubelet            spec.containers{nginx}: Failed to pull image "docker.io/library/nginx:1.30.8-alpline": rpc error: code = NotFound desc = failed to pull and unpack image "docker.io/library/nginx:1.30.8-alpline": failed to resolve reference "docker.io/library/nginx:1.30.8-alpline": docker.io/library/nginx:1.30.8-alpline: not found
  Warning  Failed     0s (x2 over 12s)  kubelet            spec.containers{nginx}: Error: ErrImagePull
```

The scheduler did its job. The kubelet then asked the container runtime to pull the image, and the registry answered `not found`. That points at the image name. `kubectl get events` shows the same records for the whole namespace; a field selector keeps only the warnings:

```sh
kubectl -n starfleet get events --field-selector type=Warning
```

```text
LAST SEEN   TYPE      REASON   OBJECT                       MESSAGE
0s          Warning   Failed   pod/probe-695bb5d7d4-88xkr   Failed to pull image "docker.io/library/nginx:1.30.8-alpline": rpc error: code = NotFound desc = failed to pull and unpack image "docker.io/library/nginx:1.30.8-alpline": failed to resolve reference "docker.io/library/nginx:1.30.8-alpline": docker.io/library/nginx:1.30.8-alpline: not found
0s          Warning   Failed   pod/probe-695bb5d7d4-88xkr   Error: ErrImagePull
12s         Warning   Failed   pod/probe-695bb5d7d4-88xkr   Error: ImagePullBackOff
```

## Fix the Deployment, not the pod

The pod belongs to a ReplicaSet, which belongs to the Deployment `probe`. The fix goes into the pod template of the Deployment. `kubectl set image` changes the image of one container; `kubectl create deployment` named the container `nginx`:

```sh
kubectl -n starfleet set image deployment/probe nginx=docker.io/library/nginx:1.30.8-alpine
kubectl -n starfleet rollout status deployment/probe
```

```text
deployment.apps/probe image updated
Waiting for deployment "probe" rollout to finish: 1 old replicas are pending termination...
deployment "probe" successfully rolled out
```

The Deployment controller made a new ReplicaSet with the right image and removed the broken pod. In a project with manifests, change the image in the file and apply it instead, so the file stays correct. Remove the Deployment when you are done:

```sh
kubectl -n starfleet delete deployment probe
```

## A container that crashes

A different failure: the image is fine, but the program in the container exits with an error. Start a pod whose command prints an error and exits with status 1:

```sh
kubectl -n starfleet run crasher --image=docker.io/library/busybox:1.37.0 -- sh -c 'echo "error: course file /etc/starfleet/course is missing"; exit 1'
kubectl -n starfleet get pod crasher
```

```text
pod/crasher created
NAME      READY   STATUS             RESTARTS      AGE
crasher   0/1     CrashLoopBackOff   4 (62s ago)   2m26s
```

The kubelet restarts the container each time it exits, and waits longer each time; that is `CrashLoopBackOff`. `describe` shows the last exit. The output is shortened to the container state:

```sh
kubectl -n starfleet describe pod crasher
```

```text
    State:          Waiting
      Reason:       CrashLoopBackOff
    Last State:     Terminated
      Reason:       Error
      Exit Code:    1
      Started:      Tue, 01 Dec 2026 13:23:36 +0100
      Finished:     Tue, 01 Dec 2026 13:23:36 +0100
    Ready:          False
    Restart Count:  4
```

The exit code is 1, so the program itself failed. Only the program can say why, and it says it in its log.

## Read the logs

`kubectl logs` prints what a container wrote to standard output and standard error. The container runtime on the node keeps that log, and the API server fetches it from the kubelet. `--previous` reads the log of the run before the last restart, which matters when the current run has just started:

```sh
kubectl -n starfleet logs crasher --previous
```

```text
error: course file /etc/starfleet/course is missing
```

The cause is a missing file. For a long-running pod, `--tail` limits the output to the last lines, and `-f` follows new lines until you press Ctrl+C. For a Deployment, `kubectl` picks one of its pods:

```sh
kubectl -n starfleet logs deployment/bridge --tail=2
```

```text
Found 2 pods, using pod/bridge-7cb6bf8946-qrxcm
```

The two nginx log lines that follow differ on your screen. Remove the crashing pod:

```sh
kubectl -n starfleet delete pod crasher
```

## Look inside with exec

Some evidence is not in the log: a file, an environment variable, a process. `kubectl exec` runs a command inside a running container, much like `docker exec`. Everything after `--` is the command:

```sh
kubectl -n starfleet exec shuttle -- cat /etc/hostname
kubectl -n starfleet exec deployment/bridge -- nginx -v
```

```text
shuttle
nginx version: nginx/1.30.8
```

The command runs with the tools of the image. busybox has `cat`, `ls` and `sh`; a minimal image may have no shell at all. For a pod with more than one container, `-c <name>` picks the container. `kubectl exec -it shuttle -- sh` opens an interactive shell; type `exit` to leave it.

## Reach a pod from your machine

To test the application itself, you need to reach its port. `kubectl port-forward` opens a local port and sends its traffic through the API server to a port of a pod:

```sh
kubectl -n starfleet port-forward deployment/bridge 8080:80
```

```text
Forwarding from 127.0.0.1:8080 -> 80
Forwarding from [::1]:8080 -> 80
```

The command keeps running. In a second terminal, send a request to the local port:

```sh
curl -sI http://127.0.0.1:8080
```

```text
HTTP/1.1 200 OK
Server: nginx/1.30.8
```

The output is shortened to the first two lines. The first terminal prints `Handling connection for 8080`. Stop the port-forward with Ctrl+C.

![Diagram: the order of debugging a pod: get shows the status, describe shows the events, logs shows the program's output, exec and port-forward look inside the running container](images/debug-order.svg)

The drawing shows the order that works for most problems. Start with `get` for the status. If the container never started, the events in `describe` name the cause. If it started and failed, the logs name it. If it runs but behaves wrongly, look inside with `exec` or send it a request with `port-forward`.

You can now follow a failing pod from its status to its cause, fix the object that owns it, and check a running container from the inside. The lab after this page asks you to do the same on a fresh cluster.

## Common pitfalls

> [!WARNING]
> - Fix the Deployment, not its pod. A change to a pod that a ReplicaSet owns is lost when the pod is replaced.
> - `kubectl set image` needs the container name, not the Deployment name. Read it with `kubectl get deployment <name> -o jsonpath='{.spec.template.spec.containers[*].name}'`.
> - After a restart, `kubectl logs` shows only the new run. Use `--previous` to see why the last run ended.
> - `kubectl exec` needs a running container, so it cannot help with `ImagePullBackOff` or a container that exits at once.
