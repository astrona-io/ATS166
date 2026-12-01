# Starting Environment

The namespace `starfleet-166-010-02-01` is empty.

The lab terminal has the manifest `~/resources/shuttle.yaml`. It describes two objects: the ConfigMap `shuttle-config` with the keys `mode` and `port`, and the Deployment `shuttle` with two nginx pods that load the ConfigMap as environment variables. The manifest has mistakes, and the API server rejects it.
