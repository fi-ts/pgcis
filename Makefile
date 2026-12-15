.PHONY: all check audit debug gencollectors all lint

VERSION    = 17
CISVERSION:= $(shell ls assets/cis-benchmarks-pdfs/*$(VERSION)* | sed -e 's/.*_//' -e 's/.pdf//') 
TPL        = CIS-Benchmark.typ
CITPL      = CIS-Benchmark-CI.typ
COLLECTORS = assets/collectors
TS        := $(shell date --rfc-3339 date)
OUT        = Nachweis-CIS-Benchmark-Postgres-$(VERSION)-$(TS).pdf
MASTER    := $(shell kubectl get pod --output=custom-columns='NAME:.metadata.name' -l spilo-role=master --no-headers)
REPLICA   := $(shell kubectl get pod --output=custom-columns='NAME:.metadata.name' -l spilo-role=replica --no-headers | head -1)
PVC       := $(shell kubectl get pod $(MASTER) -o yaml | yq '.spec.volumes | filter(.name == "pgdata") | .[0].persistentVolumeClaim.claimName')
CLASS     := $(shell kubectl get pvc "$(PVC)" -o yaml | yq '.spec.storageClassName')
nachweis   = nachweis
LABELS     = --label-pass passed --label-fail failed --label-disabled "not applicable"
ENV        = -V "CIS-Version=$(CISVERSION)" -V master=$(MASTER) -V replica=$(REPLICA) -V PostgreSQLVersion=$(VERSION) -V ExitDisabled=42 -V PVC=$(PVC) -V StorageClass=$(CLASS)
OPTS       = --ignore-warnings -t assets/templates/$(TPL) -N 0 $(LABELS) $(ENV)





all: check audit

check:
	@echo -n "master pod $(MASTER) is "
	@kubectl get pod $(MASTER) -o yaml | yq .status.phase

audit:
	ls -ld $(COLLECTORS)/$(VERSION)
	$(nachweis) $(OPTS) -a $(COLLECTORS)/$(VERSION) -o $(OUT)


debug:
	@echo pvc: $(PVC)
	@echo class: $(CLASS)


gencollectors:
	./scripts/gencollectors.sh
	./scripts/gentemplates.sh $(CITPL)


lint:
	golangci-lint run --timeout=5m --show-stats=false
