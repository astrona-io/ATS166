# Welcome To The Course

Welcome, and thank you for joining. This course is about the way you work with Kubernetes every day. You will read objects, write manifests, organize objects with namespaces and labels, and find out why a pod does not start. By the end, `kubectl` feels like a normal tool in your hands and not like a list of commands to copy.

This page tells you who the course is for, what you will be able to do, and how the course works. Read it once before you start. It takes about five minutes.

## Who this course is for

This course is for people who are new to Kubernetes. You should know what a container is, be able to work in a terminal and read a short YAML file. You should also know what a pod, a Deployment and a node are, and what the desired state means; the earlier courses of the track teach these ideas. The course explains every new term the first time it appears.

The course is part of the Kubernetes Fundamentals track of Astrona.io, and it is worth 10% of the track. The track has no exam of its own. It follows the curriculum of the Kubernetes and Cloud Native Associate (KCNA) exam from the Cloud Native Computing Foundation (CNCF) and the Linux Foundation, so it is also a good start if you plan to take that exam later. Each module names the part of the KCNA curriculum it covers.

## What you will be able to do

When you finish, you will be able to:

- Explain how `kubectl` finds a cluster through a kubeconfig, and what it sends to the API server.
- Read objects with `kubectl get`, `describe` and `explain`, and choose the output format you need.
- Find out why a pod fails with events, logs and `kubectl exec`.
- Name the parts of a Kubernetes object and write a manifest that the API server accepts.
- Read the error messages of the API server and fix the manifest that caused them.
- Organise objects with namespaces and labels, and select them with label selectors.

## Words you will see

A few words come back on almost every page. The course uses the real Kubernetes terms, because these are the words you meet in the documentation, in the logs and in `kubectl` output.

- **API server:** the front door of the cluster. Every request to read or change an object goes to it.
- **Object:** a record in the cluster that describes something you want, such as a pod or a Deployment.
- **Manifest:** a YAML file that describes one or more objects.
- **Namespace:** a named group of objects inside a cluster.
- **Label:** a key and value pair on an object, used to find and group objects.
- **Selector:** a query that picks objects by their labels.
- **kubeconfig:** the file that tells `kubectl` which cluster to use and with which credentials.

Each module defines the other terms it needs when they first appear.

## The example application

Every example and lab uses the same small set of names, so you can focus on Kubernetes and not on a new application each time. The workloads have short names: `bridge`, `scout`, `shuttle`, `probe` and `drifter`. Most of them run in a namespace called `starfleet`.

The names have no technical meaning. They are just easy to tell apart in a command or a log line. In a lab, the namespace names get a number at the end, for example `starfleet-166-010-01-01`, so that each lab has its own namespace and labs never get in each other's way.

## How the course is laid out

The course is one section with several modules, and each module covers one topic. A module has four kinds of pages. The landing page lists the goals, what you should know first and the order of the parts. The parts do the real teaching, one idea per part. A graded lab comes right after the part it practises. The summary page closes the module and repeats the key ideas.

Every module comes with a playground. A playground is a private, ungraded practice environment that runs on your machine. Here it is a kind cluster: kind (Kubernetes in Docker) is a tool that runs each Kubernetes node as a container, and a cluster starts in about a minute. You use the playground to follow the hands-on steps in the parts. Labs run in their own separate cluster, so you can try things in the playground without any risk to your lab score.

## How to read a page

Each part reads like a short chapter of a book. It opens with the problem it solves, explains how Kubernetes works, and then shows it on the playground. You run each command yourself and compare your output with the output on the page. Names that Kubernetes makes up, such as the random end of a pod name, IP addresses and ages such as `15s` are different on your screen.

Each part ends with a "Common pitfalls" box. It lists the mistakes people make most often with that topic. Read it carefully, because many problems in real clusters come from exactly these details.

When you reach a lab, try to solve the task on your own first. The task tells you what the result must look like, and the platform checks your cluster when you submit. Open the solution only when you are done or truly stuck.

Ready? The next page shows you how to set up your machine for the course.
