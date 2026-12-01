---
title: Why Each Step Works
order: 1
summary: Where each piece of evidence comes from, and why the fix goes on the Deployment and not on the pod.
---

# Why Each Step Works

This page explains what each step of the solution reads or changes. Read it after you finished the lab, or when a check stays red and you want to know why.

## Why the events point at the image

The kubelet on the node pulls the image before it can start the container. When the registry answers that the tag does not exist, the kubelet records a `Failed` event with the registry's answer, and the pod's container waits with the reason `ErrImagePull`. After a few failures, the kubelet waits longer and longer between attempts, and the reason becomes `ImagePullBackOff`. The events in `kubectl describe` are the only place that shows the exact image name and the registry's answer.

## Why you fix the Deployment

The `probe` pod belongs to a ReplicaSet, which belongs to the Deployment. A change to the pod itself would be lost the next time the ReplicaSet makes a new pod. `kubectl set image` changes the pod template of the Deployment. The Deployment starts a new ReplicaSet with the right image, and removes the old pod when the new one is ready. The `image-fixed` check reads the template and the ready count, and fails while an old pod still runs.

## Why the code is only in the log

The pod `shuttle` makes its launch code with `/dev/urandom` when it starts, and only writes it to standard output. The container runtime keeps standard output as the container log, and `kubectl logs` reads it through the API server. The pod spec shows the script, not the code.

## Why the token needs exec

The token is a file inside the container's own filesystem. No Kubernetes object holds it. `kubectl exec` runs a command in the running container, the same idea as `docker exec`, so `cat` can print the file. With `deployment/bridge`, `kubectl` picks a pod of the Deployment for you; `-c web` names the container.

## Why a ConfigMap

A ConfigMap stores short text values as keys. `--from-literal=key=value` adds one key per flag, so one command creates the whole report. The checks compare each key with the value they read from the log and from the file.
