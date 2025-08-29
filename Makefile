NAMESPACE ?= demo
NAME ?= svc-a

.PHONY: ns install upgrade history rollback uninstall port-a port-b all

ns:
	kubectl create namespace $(NAMESPACE) || true
	kubectl config set-context --current --namespace=$(NAMESPACE)

install:
	helm install $(NAME) ./microservice -n $(NAMESPACE) -f values/values-$(NAME).yaml

upgrade:
	helm upgrade $(NAME) ./microservice -n $(NAMESPACE) -f values/values-$(NAME).yaml

history:
	helm history $(NAME) -n $(NAMESPACE)

rollback:
	@if [ -z "$(REV)" ]; then echo "Usage: make rollback REV=<revision>"; exit 1; fi
	helm rollback $(NAME) $(REV) -n $(NAMESPACE)

uninstall:
	helm uninstall $(NAME) -n $(NAMESPACE) || true

port-a:
	kubectl -n $(NAMESPACE) port-forward svc/svc-a-microservice 8080:80

port-b:
	kubectl -n $(NAMESPACE) port-forward svc/svc-b-microservice 8081:80