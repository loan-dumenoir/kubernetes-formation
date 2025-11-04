
---

## 1 Namespace

```bash
kubectl apply -f manifests/namespace.yml
kubectl get ns
kubectl describe ns demo-namespace
```
## 2 ConfigMap
```bash
kubectl apply -f manifests/config-map.yml
kubectl get configmap -n demo-namespace
kubectl describe configmap <nom-du-configmap> -n demo-namespace
kubectl get configmap <nom-du-configmap> -n demo-namespace -o yaml
```
## 3 Secret
```bash
kubectl apply -f manifests/secret.yml
kubectl get secret -n demo-namespace
kubectl describe secret <nom-du-secret> -n demo-namespace
kubectl get secret <nom-du-secret> -n demo-namespace -o yaml
```
💡 Pour décoder un secret :

```bash
kubectl get secret <nom-du-secret> -n demo-namespace -o jsonpath="{.data}" | base64 --decode
```
## 4 Pod
```bash
kubectl apply -f manifests/pod.yml
kubectl get pods -n demo-namespace
kubectl describe pod <nom-du-pod> -n demo-namespace
kubectl logs <nom-du-pod> -n demo-namespace
```
## 5 ReplicaSet
```bash
kubectl apply -f manifests/replicaset.yml
kubectl get rs -n demo-namespace
kubectl describe rs <nom-du-replicaset> -n demo-namespace
kubectl get pods -n demo-namespace -l app=<label>
```
## 6 Deployment
```bash
kubectl apply -f manifests/deployment.yml
kubectl get deploy -n demo-namespace
kubectl describe deploy <nom-du-deployment> -n demo-namespace
kubectl get pods -n demo-namespace -l app=<label>
kubectl rollout status deploy/<nom-du-deployment> -n demo-namespace
```
## 7 Service (ClusterIP)
```bash
kubectl apply -f manifests/service.yml
kubectl get svc -n demo-namespace
kubectl describe svc demo-service -n demo-namespace
kubectl get endpoints -n demo-namespace
```

### Si le Service pointe vers un Pod (ex: Nginx), tu verras ses endpoints s’ajouter automatiquement.

## 8 Job
```bash
Copier le code
kubectl apply -f manifests/job.yml
kubectl get jobs -n demo-namespace
kubectl describe job demo-job -n demo-namespace
kubectl get pods -l job-name=demo-job -n demo-namespace
kubectl logs -l job-name=demo-job -n demo-namespace
```

## ⏰ 9️ CronJob
```bash
kubectl apply -f manifests/cronjob.yml
kubectl get cronjobs -n demo-namespace
kubectl describe cronjob <nom-du-cronjob> -n demo-namespace
kubectl get jobs -n demo-namespace
```
###💡 Pour exécuter manuellement un CronJob :

```bash
kubectl create job --from=cronjob/<nom-du-cronjob> test-run -n demo-namespace
```
## 💾 🔗 🔟 PV & PVC

```bash
kubectl apply -f manifests/pv_pvc.yml
kubectl get pv
kubectl get pvc -n demo-namespace
kubectl describe pv <nom-du-pv>
kubectl describe pvc <nom-du-pvc> -n demo-namespace
```
## 🧹 🔚 Nettoyage global
Une fois tous les tests effectués, supprime les objets dans cet ordre :

```bash
kubectl delete -f manifests/cronjob.yml
kubectl delete -f manifests/job.yml
kubectl delete -f manifests/service.yml
kubectl delete -f manifests/deployment.yml
kubectl delete -f manifests/replicaset.yml
kubectl delete -f manifests/pod.yml
kubectl delete -f manifests/pv_pvc.yml
kubectl delete -f manifests/config-map.yml
kubectl delete -f manifests/secret.yml
kubectl delete -f manifests/namespace.yml
```
## 🧠 Bonus : Vérifications rapides
Lister tout dans le namespace :

```bash
kubectl get all -n demo-namespace
```
Voir les événements récents :

```bash
kubectl get events -n demo-namespace --sort-by=.metadata.creationTimestamp
Inspecter une ressource spécifique :
```

```bash
kubectl describe <type> <nom> -n demo-namespace
```
