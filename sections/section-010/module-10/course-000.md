# kubectl Basics

In the earlier courses, you ran `kubectl apply` and `kubectl get` and trusted that they reached the cluster. This module opens that box. `kubectl` is a client: it reads a file to find the cluster, turns each command into an HTTP request and prints the API server's answer. Once you see that, every other command makes sense.

You then learn the commands you use all day: `get` with its output formats, `describe` and `explain`. The module ends where real work often starts: a pod that does not run. You read its events, its logs and its files, and you fix it.

**KCNA link:** Cloud Native Application Delivery — Debugging; Container Orchestration — Troubleshooting

## What you will learn

After this module, you can:

- read a kubeconfig and tell its clusters, users and contexts apart;
- see the HTTP requests `kubectl` sends to the API server;
- read objects with `kubectl get`, choose the output format, and look up fields with `kubectl explain`;
- read the events of a pod with `kubectl describe` and `kubectl get events`;
- find out why a pod fails with `kubectl logs`, `kubectl exec` and `kubectl port-forward`.

## How the module is laid out

**How kubectl Talks To The API Server** shows the kubeconfig, contexts and the requests behind a command. **Get, Describe And Explain** covers the commands that read objects and the output formats that pick out one value. **Debug A Pod** walks through a pod that cannot pull its image and a container that crashes, and shows the tools that find the cause. A graded lab follows that part, and a knowledge check closes the module.

## Before you start

You should know the parts of a cluster: the API server, the nodes and the kubelet, from [Kubernetes Fundamentals: Kubernetes Architecture](https://github.com/astrona-io/ATS165). You used `kubectl apply` and read a Deployment in [Kubernetes Fundamentals: Why Kubernetes And Cloud Native](https://github.com/astrona-io/ATS164).

You work in a terminal the whole time, as in [Linux Fundamentals: Linux And The Shell](https://github.com/astrona-io/ATS148), and you pipe output into `grep`, `head` and `tail`, which [Linux Fundamentals: Text, Pipes And The Environment](https://github.com/astrona-io/ATS151) taught. Logs and `exec` work like `docker logs` and `docker exec` from [Docker Fundamentals: Running Containers](https://github.com/astrona-io/ATS138). A port-forward connects a local port to a port in a pod; ports were explained in [Networking Fundamentals: Ports, TCP And UDP](https://github.com/astrona-io/ATS156). The API server speaks HTTP, from [Networking Fundamentals: HTTP, Load Balancing And Troubleshooting](https://github.com/astrona-io/ATS159).

## Your playground

Your playground is a kind cluster with one control plane node and one worker node. The namespace `starfleet` runs the Deployment `bridge` with two nginx pods and the bare pod `shuttle`, which writes a status line to its log every ten seconds.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
