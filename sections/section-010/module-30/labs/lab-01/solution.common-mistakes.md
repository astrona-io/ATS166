---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is always one or two commands.

## `service-endpoints` stays red after `kubectl label pod`

You added `tier=web` to the running `scout` pods, not to the template. The check reads the template, because a label on a pod is lost when the Deployment replaces the pod. Patch the template as in the solution.

## `service-endpoints` stays red with three addresses

The `scout` pods now match, but `decoy` still does too. Remove its label with `kubectl -n starfleet-166-010-03-01 label pod decoy tier-`.

## The Service selector was changed

The check needs the selector `app=scout,tier=web`. If you changed it, set it back:

```sh
kubectl -n starfleet-166-010-03-01 patch service scout --type=merge -p '{"spec":{"selector":{"app":"scout","tier":"web"}}}'
```

## The selector of the Deployment was changed

The API server refuses a new selector with `field is immutable`. Leave `spec.selector` as it is and change only `spec.template.metadata.labels`.

## `namespace-labelled` stays red

The namespace name must be exactly `starfleet-staging-166-010-03-01`, and the label key `env` with the value `staging`. Check with `kubectl get namespace starfleet-staging-166-010-03-01 --show-labels`.
