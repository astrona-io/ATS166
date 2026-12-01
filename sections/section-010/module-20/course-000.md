# Objects And YAML Manifests

Everything in a Kubernetes cluster is an object: a pod, a Deployment, a ConfigMap, even a namespace. Each object has the same four top-level fields, and each belongs to one API group and version. Once you can read that structure, you can read any manifest, including ones for types you have never used.

This module shows the object model first, then how to write a manifest by hand or generate one with `kubectl`. It ends with what happens when the API server rejects a manifest: which part of the request fails, how the error message names the line to fix, and how to test a file before you change the cluster.

**KCNA link:** Kubernetes Fundamentals — Kubernetes Core Concepts

## What you will learn

After this module, you can:

- name the four top-level fields of an object and say what each holds;
- find the API group and version of a resource type, and whether it lives in a namespace;
- write a manifest with more than one object, or generate one with `--dry-run=client -o yaml`;
- read back an object and tell your fields from the defaults and the status the cluster added;
- read the error messages of a rejected manifest and test a file with `--dry-run=server`.

## How the module is laid out

**The Object Model** explains the fields every object has and the API groups and versions behind `apiVersion`. **Write A Manifest** builds a ConfigMap and a Deployment in one file and applies it. **Create, Validate And Read Back** walks through a broken manifest, error by error, and shows what the API server adds to an object. A graded lab follows that part, and a knowledge check closes the module.

## Before you start

A manifest is a YAML file. You wrote YAML maps, lists and quoted strings in [YAML & Config Fundamentals: YAML Syntax](https://github.com/astrona-io/ATS161), and you saw that YAML is a different way to write JSON in [YAML & Config Fundamentals: Data Formats](https://github.com/astrona-io/ATS160). The API server stores and sends objects as JSON. Checking a file before you use it, and reading values back with a query, come from [YAML & Config Fundamentals: Validating And Querying](https://github.com/astrona-io/ATS162). Configuration passed to a program as environment variables was covered in [YAML & Config Fundamentals: Config In Practice](https://github.com/astrona-io/ATS163).

You applied a first manifest, and learned that `spec` is the desired state and `status` the current state, in [Kubernetes Fundamentals: Why Kubernetes And Cloud Native](https://github.com/astrona-io/ATS164). The API server, etcd and the controllers that act on objects come from [Kubernetes Fundamentals: Kubernetes Architecture](https://github.com/astrona-io/ATS165). You edit files in `nano`, as in [Linux Fundamentals: Files And The Filesystem](https://github.com/astrona-io/ATS149).

## Your playground

Your playground is a kind cluster with one control plane node and one worker node, and an empty namespace `starfleet`. You write every manifest yourself while you read.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
