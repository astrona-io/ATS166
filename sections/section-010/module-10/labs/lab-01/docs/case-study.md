# Starting Environment

The namespace `starfleet-166-010-01-01` runs three workloads:

- The Deployment `bridge` runs one nginx pod (container `web`). At start, a token was written to the file `/srv/bridge/token` inside that container.
- The bare pod `shuttle` runs busybox. When it starts, it writes a random launch code to its log, then a status line every ten seconds.
- The Deployment `probe` (container `web`) should run `docker.io/library/nginx:1.30.8-alpine`, but its pod does not start.

No ConfigMap named `report` exists yet.
