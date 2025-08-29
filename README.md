Microservice Helm Chart (Reusable)

This chart lets you deploy simple microservices (nginx serving ConfigMap content) in a reusable way. With a single chart, you can spin up multiple independent services by providing different values files.

Features
	•	One chart can deploy multiple services using different values files
	•	Includes Deployment, Service, ConfigMap, Secret, ServiceAccount, HPA (v2), and PDB
	•	Configurable probes, resources, labels, and annotations
	•	Rolling updates are triggered automatically when ConfigMap data changes (using a checksum annotation)
	•	Demonstrates Helm history and rollback commands

Tested Environment
	•	Minikube v1.33.x
	•	Kubernetes v1.30.x
	•	Helm v3.14.x

Quickstart

Pre-requistes:
1. Install kubernetes-cli helm minikube (for mac: brew install kubernetes-cli helm minikube)
Verify Installation:
   • kubectl version --client
	• helm version
   • minikube version
2.	Install and open Docker Desktop
	•	macOS: https://docs.docker.com/desktop/install/mac
	•	After install, launch Docker Desktop and wait until it says “Docker is running”.


# Start Minikube with sufficient resources
minikube start --driver=docker --cpus=4 --memory=7000

# Enable metrics-server so HPA objects are active
minikube addons enable metrics-server

# Create a namespace and set context
kubectl create namespace demo
kubectl config set-context --current --namespace=demo

# Install two services from the same chart
# cd into the chart root
cd microservice
helm install svc-a . -n demo -f values/values-service-a.yaml
helm install svc-b . -n demo -f values/values-service-b.yaml

# Verify deployments and pods
kubectl get deploy,rs,pods,svc -n demo
kubectl rollout status deploy/svc-a-microservice -n demo
kubectl rollout status deploy/svc-b-microservice -n demo

# Port-forward and Test the setup
# Terminal 1
kubectl -n demo port-forward svc/svc-a-microservice 8080:80
# Terminal 2
curl http://localhost:8080 or go to this link in browser
# Terminal 3
kubectl -n demo port-forward svc/svc-b-microservice 8081:80
# Terminal 4
curl http://localhost:8081 or go to this link in browser


# Show ConfigMap change triggers a rolling update
# Change only service A’s message:
# from chart root run
sed -i.bak 's/message: "Hello from service A v1"/message: "Hello from service A UPDATED!"/' values/values-service-a.yaml

# Upgrade and observe:
helm upgrade svc-a . -n demo -f values/values-service-a.yaml
kubectl get rs -n demo | grep svc-a
# There will be a new ReplicaSet for svc-a.
kubectl rollout status deploy/svc-a-microservice -n demo

# Check the new content:
# if port-forward still running, just curl again (else # Terminal 1: kubectl -n demo port-forward svc/svc-a-microservice 8080:80)
curl http://localhost:8080 
# You should see the updated message. 

# Show helm history and rollback
helm history svc-a -n demo
# note the previous revision number from above command result, then:
helm rollback svc-a <REVISION> -n demo
kubectl rollout status deploy/svc-a-microservice -n demo
# if port-forward still running, just curl again (else # Terminal 1: kubectl -n demo port-forward svc/svc-a-microservice 8080:80)
curl http://localhost:8080
You should see the message revert to the previous value.

# Optional checks:
kubectl get hpa -n demo
kubectl describe hpa svc-a-microservice -n demo
kubectl get pdb -n demo
kubectl get sa -n demo

# Cleanup
helm uninstall svc-a -n demo
helm uninstall svc-b -n demo
kubectl delete ns demo
minikube delete

###########################################
Using the Makefile to make life easier
############################################

For convenience, common operations are automated in the included Makefile.
This avoids long Helm commands and ensures consistency.

1. Prepare namespace
make ns
Creates the namespace (default: demo) and sets the current context to it.
You can override with:
make ns NAMESPACE=test

2. Install services
make install NAME=svc-a
make install NAME=svc-b
Installs svc-a and svc-b releases from the chart, each using its own values file.

3. Upgrade a service
# Edit values/values-service-a.yaml (change config.message), then:
make upgrade NAME=svc-a

4. View history
make history NAME=svc-a

5. Rollback a service
make rollback NAME=svc-a REV=1
Rolls back svc-a to the specified revision.

6. Uninstall services
make uninstall NAME=svc-a
make uninstall NAME=svc-b

7. Port-forward for testing
make port-a   # forwards svc-a on localhost:8080
make port-b   # forwards svc-b on localhost:8081


## Author ##
Piyush Pandey

Open for feedback and collaboration.  