# Starting Environment

The namespace `starfleet-166-010-03-01` runs the Deployment `scout` with two nginx pods, the bare pod `decoy`, and the Service `scout`.

The Service `scout` selects pods with the labels `app=scout` and `tier=web`. Its traffic reaches the wrong pod: the pods of the Deployment do not match the selector, but `decoy` does. A second namespace for a staging copy is also needed.
