# Point A Service At The Right Pods

The namespace `starfleet-166-010-03-01` runs the Deployment `scout`, the pod `decoy` and the Service `scout`, which selects `app=scout,tier=web`. The Service sends its traffic to `decoy`, not to the pods of the Deployment.

1. Make the Service `scout` send traffic to exactly the 2 pods of the Deployment `scout`, and to no other pod.
2. Create the namespace `starfleet-staging-166-010-03-01` with the label `env=staging`.

You are done when `astrona submit --watch` shows every check passing. Do not change the selector of the Service, and do not delete the pod `decoy`.
