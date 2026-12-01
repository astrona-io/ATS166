# This lab's own checks. check.py runs this file in its own globals, so
# wants(), kubectl(), kubectl_result() and get() are available here.
import re

IMAGE = 'docker.io/library/nginx:1.30.8-alpine'


def report():
    return get('configmap', 'report').get('data') or {}


if wants('image-fixed'):
    deployment = get('deployment', 'probe')
    images = [container['image'] for container in deployment['spec']['template']['spec']['containers']]
    assert images == [IMAGE], 'The probe Deployment must run ' + IMAGE
    status = deployment.get('status', {})
    replicas = deployment['spec'].get('replicas', 1)
    assert replicas >= 1, 'The probe Deployment must run at least one pod'
    assert status.get('observedGeneration', 0) >= deployment['metadata']['generation'], 'The probe rollout has not been observed yet'
    assert all(status.get(field, 0) == replicas for field in ('updatedReplicas', 'readyReplicas', 'availableReplicas')), 'The probe pods are not all ready yet'
    assert status.get('replicas', 0) == replicas, 'An old probe pod is still running'
if wants('code-reported'):
    match = re.search(r'launch code ([0-9a-f]{8})', kubectl('-n', NAMESPACE, 'logs', 'shuttle'))
    assert match, 'The log of shuttle has no launch code; restart the lab'
    assert report().get('code') == match.group(1), 'The key code of the ConfigMap report must hold the launch code from the shuttle log'
if wants('token-reported'):
    token = kubectl('-n', NAMESPACE, 'exec', 'deployment/bridge', '-c', 'web', '--', 'cat', '/srv/bridge/token')
    assert re.fullmatch(r'[0-9a-f]{8}', token), 'The token file in bridge is gone; restart the lab'
    assert report().get('token') == token, 'The key token of the ConfigMap report must hold the content of /srv/bridge/token'
