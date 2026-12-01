# Debug A Deployment And Collect Evidence

The namespace `starfleet-166-010-01-01` runs the Deployment `bridge`, the pod `shuttle` and the Deployment `probe`. The pod of `probe` does not start.

1. Find out why the `probe` pod does not start, and fix the Deployment so that it runs `docker.io/library/nginx:1.30.8-alpine` with every pod ready.
2. Read the launch code that the pod `shuttle` wrote to its log.
3. Read the token in the file `/srv/bridge/token` inside the container `web` of the `bridge` pod.
4. Create the ConfigMap `report` in `starfleet-166-010-01-01` with the key `code` set to the launch code and the key `token` set to the token.

You are done when `astrona submit --watch` shows every check passing. Do not delete or recreate the Deployments `bridge` and `probe` or the pod `shuttle`.
