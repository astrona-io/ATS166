# Fix And Apply A Broken Manifest

The namespace `starfleet-166-010-02-01` is empty. The manifest `~/resources/shuttle.yaml` describes the ConfigMap `shuttle-config` and the Deployment `shuttle`, but the API server rejects it.

1. Fix the manifest so that the ConfigMap `shuttle-config` has the keys `mode` with the value `orbit` and `port` with the value `8080`, and apply it with `kubectl apply -f`.
2. Fix the manifest so that the Deployment `shuttle` uses `apiVersion: apps/v1` and runs 2 ready replicas that load `shuttle-config` as environment variables, and apply it with `kubectl apply -f`.

You are done when `astrona submit --watch` shows every check passing. Create both objects from the file with `kubectl apply`, not with `kubectl create`, and keep the image and the object names.
