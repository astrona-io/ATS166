# kubectl And The API

Every change you make to a Kubernetes cluster is a request to its API server. Most of the time, `kubectl` writes that request for you. This section teaches you to use `kubectl` with confidence: to read what is in the cluster, to find out why something fails, and to describe what you want in a manifest the API server accepts.

The section starts with `kubectl` itself. You learn how it finds your cluster through a kubeconfig, how it turns a command into an HTTP request, and which commands show you the state of objects. Then you use events, logs and `kubectl exec` to find out why a pod does not run.

Next, you look closely at Kubernetes objects. Every object has the same few top-level fields, and every manifest you write fills them in. You learn where to look up a field, how to generate a manifest instead of typing it, and how to read the error messages the API server sends back when a manifest is wrong.

Last, you organize objects. Namespaces split a cluster into named groups. Labels tag objects, and selectors find them again. Deployments and Services depend on labels to find their pods, so a wrong label is a common reason why traffic does not arrive.

## What you will learn

When you finish this section, you will be able to:

- Explain how `kubectl` uses a kubeconfig and talks to the API server.
- Read objects with `kubectl get`, `describe` and `explain`, with the output format you need.
- Find the cause of a failing pod with events, `kubectl logs` and `kubectl exec`.
- Name the top-level fields of a Kubernetes object and the API group and version of a kind.
- Write and generate manifests, and fix the errors the API server reports.
- Work with namespaces, labels and label selectors, and explain how Deployments and Services use them.
