---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is always one or two commands.

## `image-fixed` stays red after kubectl set image

The container in `probe` is called `web`, not `nginx` or `probe`. With the wrong name, `kubectl set image` prints `error: unable to find container named "nginx"` and changes nothing. Run `kubectl -n starfleet-166-010-01-01 get deployment probe -o jsonpath='{.spec.template.spec.containers[*].name}'` to see the name.

## The pod was fixed, not the Deployment

`kubectl edit pod` cannot change the image of a pod that a Deployment owns in a lasting way: the ReplicaSet keeps its own template. Change the Deployment with `kubectl set image deployment/probe` or `kubectl edit deployment probe`.

## `code-reported` stays red

The ConfigMap holds a status line number or the whole line instead of the eight characters after `launch code`. Use only the code, for example `7d0d5c96`.

## The ConfigMap already exists

`kubectl create configmap report` fails with `AlreadyExists` when you run it a second time. Delete it with `kubectl -n starfleet-166-010-01-01 delete configmap report` and create it again with both keys, or change one key with `kubectl -n starfleet-166-010-01-01 edit configmap report`.

## `token-reported` stays red

Without `-n starfleet-166-010-01-01`, `kubectl exec` looks in the `default` namespace and finds no `bridge`. A token copied with an extra space or line break does not match either; copy only the eight characters.
