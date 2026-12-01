---
title: Why Each Step Works
order: 1
summary: How the Service, the EndpointSlice controller and the Deployment use labels, and what the checks read.
---

# Why Each Step Works

This page explains why the traffic went to the wrong pod and why each step fixes it. Read it after you finished the lab, or when a check stays red and you want to know why.

## Why decoy received the traffic

A Service does not know about Deployments. The EndpointSlice controller looks for every pod in the namespace whose labels match all the labels in the Service selector, and writes the IP addresses of the ready ones into an EndpointSlice. `decoy` had both `app=scout` and `tier=web`; the `scout` pods had only `app=scout`. A selector with two labels needs both.

## Why the template, not the pods

The Deployment creates its pods from `spec.template`. A label you add to a running pod with `kubectl label` works until the pod is replaced, for example after a rollout or a node failure. A label in the template is on every pod the Deployment ever creates. Adding a label to the template does not touch the selector of the Deployment, which cannot change after creation.

## Why removing one label is enough

Labels are only keys and values on the pod. When `tier` is gone, `decoy` no longer matches `app=scout,tier=web`, so the EndpointSlice controller removes its address. The pod itself keeps running. No controller owns `decoy`, so nothing changes it back.

## Why a label on the namespace

Namespaces are objects too, and they carry labels like any object. A label such as `env=staging` lets you select namespaces with `kubectl get namespaces -l env=staging`, and other tools use namespace labels to pick the namespaces they act on.

## What the checks read

`service-endpoints` reads the selector of the Service, the pod `decoy`, the pod template and status of the Deployment, and the EndpointSlices of the Service. The ready addresses in the EndpointSlices must equal the IP addresses of the ready pods that the Deployment's ReplicaSets own. `namespace-labelled` reads the labels of the namespace.
