---
title: Why Each Step Works
order: 1
summary: Which part of the API server rejects each mistake, and what kubectl apply records.
---

# Why Each Step Works

This page explains why the API server rejected each line of the manifest, and what the checks read. Read it after you finished the lab, or when a check stays red and you want to know why.

## Why the version was not found

Before `kubectl` sends an object, it asks the API server which resource serves the `apiVersion` and `kind` of the object. The server offers Deployments only in the group `apps` at version `v1`; `apps/v1beta1` was removed years ago. `kubectl` finds no match and stops for that object, with the hint about CRDs (custom resource definitions) because an unknown kind is often a custom one.

## Why the number was rejected

YAML gives every value a type. `8080` without quotes is an integer, `"8080"` is a string. The `data` field of a ConfigMap is a map of strings, so the API server cannot decode the integer and answers `BadRequest`. The same happens with `yes`, `true` or `1.0`.

## Why the field name was rejected

The API server decodes manifests strictly: a field it does not know is an error, not something to ignore. `replica` is not a field of a Deployment spec, so the server reports `unknown field "spec.replica"`. Without this check, the Deployment would get the default of 1 replica and you would not notice the typo. `--dry-run=server` runs every check of a real request, but stores nothing.

## What the checks read

`kubectl apply` stores the manifest it applied in the annotation `kubectl.kubernetes.io/last-applied-configuration`. The checks read that annotation, so they pass only when the objects came from the file. They also read the live objects: the ConfigMap data, the Deployment's image, its `envFrom` and the number of ready pods.
