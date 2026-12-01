# Namespaces, Labels And Selectors

A cluster is shared. Several teams, several applications and several copies of the same application, such as a test copy and a production copy, run side by side. Kubernetes needs two things to keep them apart and to find the right objects: namespaces, which divide the cluster into separate name spaces, and labels, which tag objects so that a selector can pick them out.

Labels are more than tags for people. A Service finds its pods by a label selector, and a Deployment counts its pods by one. A wrong label sends traffic to the wrong pod or makes a pod disappear from a Deployment. This module shows how both work, and how to find and fix a label that does not match.

**KCNA link:** Kubernetes Fundamentals — Administration

## What you will learn

After this module, you can:

- list, create, label and delete namespaces, and set the default namespace of your context;
- add, change and remove labels on objects;
- select objects with equality and set-based selectors;
- explain how a Service and a Deployment use label selectors to find their pods;
- tell labels from annotations.

## How the module is laid out

**Namespaces** shows how a namespace scopes names and how to work in one. **Labels And Selectors** covers adding labels and the selector syntax of `kubectl get -l`. **How Kubernetes Uses Labels** follows a Service and a Deployment to their pods, and shows what happens when a label changes. A graded lab follows that part, and a knowledge check closes the module.

## Before you start

You applied a Deployment and saw it create pods in [Kubernetes Fundamentals: Why Kubernetes And Cloud Native](https://github.com/astrona-io/ATS164). Controllers, which keep watching objects and act on them, come from [Kubernetes Fundamentals: Kubernetes Architecture](https://github.com/astrona-io/ATS165). A Service spreads requests over several pods, the way a load balancer spreads them over servers in [Networking Fundamentals: HTTP, Load Balancing And Troubleshooting](https://github.com/astrona-io/ATS159).

Selecting lines that match a pattern, as `grep` does in [Linux Fundamentals: Text, Pipes And The Environment](https://github.com/astrona-io/ATS151), is close to what a selector does with objects. Labels are key and value pairs in YAML, as in [YAML & Config Fundamentals: YAML Syntax](https://github.com/astrona-io/ATS161).

## Your playground

Your playground is a kind cluster with one control plane node and one worker node. The namespace `starfleet` runs the Deployment `scout` with two pods, the Deployment `probe` with one pod, the bare pod `drifter`, and the Service `scout`. Each pod has the labels `app` and `tier`.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
