# This lab's own checks. check.py runs this file in its own globals, so
# wants(), kubectl(), kubectl_result() and get() are available here.
import json

LAST_APPLIED = 'kubectl.kubernetes.io/last-applied-configuration'
IMAGE = 'docker.io/library/nginx:1.30.8-alpine'


def applied(item):
    text = item['metadata'].get('annotations', {}).get(LAST_APPLIED)
    assert text, 'Apply the manifest with kubectl apply -f; ' + item['metadata']['name'] + ' has no last-applied configuration'
    return json.loads(text)


if wants('configmap-applied'):
    config = get('configmap', 'shuttle-config')
    assert config.get('data') == {'mode': 'orbit', 'port': '8080'}, 'The ConfigMap shuttle-config must hold mode: orbit and port: "8080"'
    assert applied(config).get('data') == {'mode': 'orbit', 'port': '8080'}, 'The applied manifest must set mode: orbit and port: "8080"'
if wants('deployment-applied'):
    deployment = get('deployment', 'shuttle')
    last = applied(deployment)
    assert last.get('apiVersion') == 'apps/v1', 'The applied manifest must use apiVersion apps/v1'
    assert last.get('spec', {}).get('replicas') == 2, 'The applied manifest must set replicas: 2'
    assert deployment['spec'].get('replicas') == 2, 'The Deployment shuttle must want 2 replicas'
    containers = deployment['spec']['template']['spec']['containers']
    assert [container['image'] for container in containers] == [IMAGE], 'The Deployment shuttle must run ' + IMAGE
    sources = [source.get('configMapRef', {}).get('name') for source in containers[0].get('envFrom', [])]
    assert 'shuttle-config' in sources, 'The container must load shuttle-config with envFrom'
    status = deployment.get('status', {})
    assert status.get('observedGeneration', 0) >= deployment['metadata']['generation'], 'The rollout has not been observed yet'
    assert all(status.get(field, 0) == 2 for field in ('replicas', 'updatedReplicas', 'readyReplicas', 'availableReplicas')), 'The 2 shuttle pods are not all ready yet'
