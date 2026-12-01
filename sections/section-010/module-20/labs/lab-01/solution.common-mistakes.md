---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is always one or two commands.

## The error changes after each fix

`kubectl` stops at the first problem it finds in each object. After you fix one line, the next problem shows up. Use `kubectl apply -f ~/resources/shuttle.yaml --dry-run=server` until it reports no error, then apply for real.

## `configmap-applied` stays red with a created ConfigMap

The ConfigMap was made with `kubectl create configmap`, so it has no last-applied configuration. Delete it with `kubectl -n starfleet-166-010-02-01 delete configmap shuttle-config` and apply the file.

## The indentation broke

If `nano` changes the spaces, the API server reports `error converting YAML to JSON` and a line number. YAML uses spaces, never tabs. `replicas` must line up with `selector` under `spec`.

## `deployment-applied` stays red with ready pods

The `envFrom` block or the image changed while you edited the file. Compare the container section with the one in the case study: container `web`, image `docker.io/library/nginx:1.30.8-alpine`, `envFrom` with `configMapRef` `shuttle-config`.
