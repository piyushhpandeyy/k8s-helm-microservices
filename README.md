# Microservice Helm Chart (Reusable)

This chart lets you deploy simple microservices (nginx serving ConfigMap content) in a reusable way.  
With a single chart, you can spin up multiple independent services by providing different values files.

---

## Features
- Deploy multiple services using different values files
- Includes:
  - Deployment, Service, ConfigMap, Secret, ServiceAccount
  - HPA (v2) and PDB
- Configurable probes, resources, labels, and annotations
- Rolling updates automatically triggered when ConfigMap data changes (via checksum annotation)
- Demonstrates Helm history and rollback commands

---

## Tested Environment
- Minikube **v1.33.x**
- Kubernetes **v1.30.x**
- Helm **v3.14.x**

---

## Quickstart

### Prerequisites
1. Install Kubernetes CLI, Helm, and Minikube  
   ```bash
   brew install kubernetes-cli helm minikube
   ```

   Verify installation:
   ```bash
   kubectl version --client
   helm version
   minikube version
   ```

2. Install and open Docker Desktop  
   - [macOS Install Guide](https://docs.docker.com/desktop/install/mac)  
   - Launch Docker Desktop and wait until it shows **“Docker is running”**

---

### Setup & Deployment

Start Minikube with sufficient resources:
```bash
minikube start --driver=docker --cpus=4 --memory=7000
```

Enable metrics-server so HPA objects are active:
```bash
minikube addons enable metrics-server
```

Create a namespace and set context:
```bash
kubectl create namespace demo
kubectl config set-context --current --namespace=demo
```

Install two services from the same chart:
```bash
cd microservice
helm install svc-a . -n demo -f values/values-service-a.yaml
helm install svc-b . -n demo -f values/values-service-b.yaml
```

Verify deployments and pods:
```bash
kubectl get deploy,rs,pods,svc -n demo
kubectl rollout status deploy/svc-a-microservice -n demo
kubectl rollout status deploy/svc-b-microservice -n demo
```

---

### Port-Forward & Test
```bash
# Terminal 1
kubectl -n demo port-forward svc/svc-a-microservice 8080:80

# Terminal 2
curl http://localhost:8080

# Terminal 3
kubectl -n demo port-forward svc/svc-b-microservice 8081:80

# Terminal 4
curl http://localhost:8081
```

---

### Trigger Rolling Update via ConfigMap
Update service A’s message:
```bash
sed -i.bak 's/message: "Hello from service A v1"/message: "Hello from service A UPDATED!"/' values/values-service-a.yaml
```

Upgrade and observe:
```bash
helm upgrade svc-a . -n demo -f values/values-service-a.yaml
kubectl get rs -n demo | grep svc-a
kubectl rollout status deploy/svc-a-microservice -n demo
curl http://localhost:8080
```

---

### Helm History & Rollback
```bash
helm history svc-a -n demo
helm rollback svc-a <REVISION> -n demo
kubectl rollout status deploy/svc-a-microservice -n demo
curl http://localhost:8080
```

---

### Optional Checks
```bash
kubectl get hpa -n demo
kubectl describe hpa svc-a-microservice -n demo
kubectl get pdb -n demo
kubectl get sa -n demo
```

---

### Cleanup
```bash
helm uninstall svc-a -n demo
helm uninstall svc-b -n demo
kubectl delete ns demo
minikube delete
```

---

## Using the Makefile

To simplify commands, a `Makefile` is included.

1. **Prepare namespace**
   ```bash
   make ns                # default: demo
   make ns NAMESPACE=test # override
   ```

2. **Install services**
   ```bash
   make install NAME=svc-a
   make install NAME=svc-b
   ```

3. **Upgrade a service**
   ```bash
   make upgrade NAME=svc-a
   ```

4. **View history**
   ```bash
   make history NAME=svc-a
   ```

5. **Rollback a service**
   ```bash
   make rollback NAME=svc-a REV=1
   ```

6. **Uninstall services**
   ```bash
   make uninstall NAME=svc-a
   make uninstall NAME=svc-b
   ```

7. **Port-forward for testing**
   ```bash
   make port-a   # forwards svc-a on localhost:8080
   make port-b   # forwards svc-b on localhost:8081
   ```

---

## Author
**Piyush Pandey**  
Open for feedback and collaboration.
