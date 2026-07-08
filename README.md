# TP WordPress — Docker et Kubernetes

## Partie 1 — WordPress avec Docker Compose

### Objectif
L'agence web veut livrer un environnement WordPress isolé, reproductible et démarrable en une commande.

### Démarrage
```bash
docker compose up -d
```

Ensuite, récupérer le port attribué automatiquement :

```bash
docker compose ps wordpress
```

Ouvrir l'URL affichée, par exemple :

```text
http://127.0.0.1:32768
```

### Vérifier la persistance
1. Créer un article dans WordPress.
2. Arrêter les conteneurs :
   ```bash
   docker compose stop
   ```
3. Relancer :
   ```bash
   docker compose up -d
   ```
4. L'article doit toujours être présent.

Attention : ne pas faire `docker compose down -v` si on veut conserver les volumes, car `-v` supprime les données.

### Lancer un deuxième client en parallèle
Depuis le même dossier, lancer un deuxième projet Compose avec un autre nom :

```bash
docker compose -p client2 up -d
```

Comme le port hôte est attribué automatiquement, il n'y a pas de conflit de ports.

### Choix techniques
- Le mot de passe MySQL est généré au premier lancement par le service `secrets-init`.
- Il est stocké dans un volume Docker nommé `wp-secrets`, donc il n'apparaît dans aucun fichier versionné.
- Les articles WordPress survivent grâce au volume `db-data`, qui persiste les données MySQL.
- Les fichiers WordPress sont conservés grâce au volume `wp-data`.
- WordPress et MySQL sont sur un réseau interne Docker.
- La base MySQL n'a aucun port exposé vers la machine hôte.

## Partie 2 — WordPress avec Kubernetes

### Créer le namespace et le secret
Le mot de passe n'est pas mis dans un fichier YAML versionné. Il est créé par commande :

```bash
kubectl apply -f k8s/00-namespace.yaml
kubectl -n wordpress-client create secret generic mysql-secret \
  --from-literal=mysql-password="$(openssl rand -base64 24)"
```

### Déployer l'application
```bash
kubectl apply -f k8s/01-mysql.yaml
kubectl apply -f k8s/02-wordpress-configmap.yaml
kubectl apply -f k8s/03-wordpress.yaml
```

### Accéder au site
Avec Docker Desktop Kubernetes :

```text
http://localhost:30080
```

Avec Minikube :

```bash
minikube service wordpress-service -n wordpress-client
```

### Tester la haute disponibilité WordPress
```bash
kubectl get pods -n wordpress-client
kubectl delete pod -n wordpress-client -l app=wordpress
kubectl get pods -n wordpress-client -w
```

Comme le Deployment WordPress a 2 replicas, le Service continue de router le trafic vers un pod disponible pendant que Kubernetes recrée le pod supprimé.

### Vérifier que MySQL n'est pas exposée
```bash
kubectl get svc -n wordpress-client
```

Le service MySQL doit être en `ClusterIP`, donc accessible uniquement depuis l'intérieur du cluster.
