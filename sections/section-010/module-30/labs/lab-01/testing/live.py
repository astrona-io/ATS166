# This lab's own checks. check.py runs this file in its own globals, so
# wants(), kubectl(), kubectl_result() and get() are available here.
import json

STAGING = 'starfleet-staging-166-010-03-01'


def ready(pod):
    conditions = pod.get('status', {}).get('conditions', [])
    return not pod['metadata'].get('deletionTimestamp') and any(c['type'] == 'Ready' and c['status'] == 'True' for c in conditions)


if wants('service-endpoints'):
    service = get('service', 'scout')
    assert service['spec'].get('selector') == {'app': 'scout', 'tier': 'web'}, 'Keep the selector of the Service scout as app=scout, tier=web'
    decoy = get('pod', 'decoy')
    assert ready(decoy), 'The pod decoy must keep running'
    deployment = get('deployment', 'scout')
    labels = deployment['spec']['template']['metadata'].get('labels', {})
    assert labels.get('tier') == 'web', 'The pod template of the Deployment scout must carry the label tier=web'
    status = deployment.get('status', {})
    assert status.get('observedGeneration', 0) >= deployment['metadata']['generation'], 'The scout rollout has not been observed yet'
    assert all(status.get(field, 0) == 2 for field in ('replicas', 'updatedReplicas', 'readyReplicas', 'availableReplicas')), 'The 2 scout pods are not all ready yet'
    sets = {item['metadata']['name'] for item in json.loads(kubectl('-n', NAMESPACE, 'get', 'replicasets', '-o', 'json'))['items']
            if any(owner.get('kind') == 'Deployment' and owner.get('name') == 'scout' for owner in item['metadata'].get('ownerReferences', []))}
    pods = json.loads(kubectl('-n', NAMESPACE, 'get', 'pods', '-o', 'json'))['items']
    wanted = {pod['status'].get('podIP') for pod in pods if ready(pod)
              and any(owner.get('kind') == 'ReplicaSet' and owner.get('name') in sets for owner in pod['metadata'].get('ownerReferences', []))}
    assert len(wanted) == 2, 'The Deployment scout must have 2 ready pods'
    slices = json.loads(kubectl('-n', NAMESPACE, 'get', 'endpointslices', '-l', 'kubernetes.io/service-name=scout', '-o', 'json'))['items']
    actual = {address for item in slices for endpoint in item.get('endpoints') or []
              if (endpoint.get('conditions') or {}).get('ready') for address in endpoint.get('addresses', [])}
    assert decoy['status'].get('podIP') not in actual, 'The Service scout still sends traffic to the pod decoy'
    assert actual == wanted, 'The Service scout must send traffic to exactly the 2 pods of the Deployment scout'
if wants('namespace-labelled'):
    namespace = get('namespace', STAGING, namespace=None)
    assert namespace['metadata'].get('labels', {}).get('env') == 'staging', 'The namespace ' + STAGING + ' must have the label env=staging'
