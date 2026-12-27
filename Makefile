SHELL := /bin/bash
# Everything generated goes to WORK, outside the collection tree if you set it in the environment.
WORK ?= .work
# current (newest ansible-core, with lint) or minimum (oldest supported ansible-core).
REQUIREMENTS ?= current
PYTHON ?= python3

override WORK := $(abspath $(WORK))
NAMESPACE := $(shell sed -n 's/^namespace: *//p' galaxy.yml)
NAME := $(shell sed -n 's/^name: *//p' galaxy.yml)
VERSION := $(shell sed -n 's/^version: *//p' galaxy.yml)
# One folder per ansible-core version, so both can be tested at the same time.
OUT := $(WORK)/$(REQUIREMENTS)
VENV := $(OUT)/venv
BIN := $(VENV)/bin
TREE := $(OUT)/tree/ansible_collections/$(NAMESPACE)/$(NAME)
# With make -j, sanity and units would otherwise create the same virtual environment at once.
ANSIBLE_TEST := flock $(OUT)/ansible-test.lock ansible-test
ARTIFACT := $(OUT)/dist/$(NAMESPACE)-$(NAME)-$(VERSION).tar.gz

export PATH := $(BIN):$(PATH)
export ANSIBLE_HOME := $(OUT)/ansible
export ANSIBLE_COLLECTIONS_PATH := $(OUT)/tree

.PHONY: help version setup tree lint sanity units build install test integration changelog release-check clean

help: ## Show the targets
	@sed -n 's/^\([a-z-]*\):.*## /\1\t/p' $(MAKEFILE_LIST) | expand -t 16

version: ## Print the version in galaxy.yml
	@echo $(VERSION)

setup: $(VENV)/.done ## Create the virtual environment from requirements/

$(VENV)/.done: requirements/$(REQUIREMENTS).txt
	$(PYTHON) -m venv --clear $(VENV)
	$(BIN)/python -m pip install -q --disable-pip-version-check --require-hashes -r $<
	touch $@

# ansible-test only runs inside ansible_collections/<namespace>/<name>: copy the files git knows
# or would add there.
tree: setup
	rm -rf $(TREE)
	mkdir -p $(TREE)
	if [ -f requirements/collections.yml ]; then \
	  ansible-galaxy collection install -r requirements/collections.yml -p $(OUT)/tree; fi
	git ls-files -z --cached --others --exclude-standard --deduplicate | \
	  while IFS= read -r -d '' f; do [ ! -e "$$f" ] || printf '%s\0' "$$f"; done | \
	  xargs -0 cp --parents -Pt $(TREE)
# Its own index: ansible-test takes its files from git, which ignores WORK inside this repository.
	git -C $(TREE) init -q
	git -C $(TREE) add --all

lint: tree ## ansible-lint, production profile (REQUIREMENTS=current only)
ifeq ($(REQUIREMENTS),current)
	cd $(TREE) && ansible-lint --offline --strict
endif

sanity: tree ## ansible-test sanity
	cd $(TREE) && set -o pipefail && $(ANSIBLE_TEST) sanity --venv --color no 2>&1 | tee $(OUT)/sanity.log
	@! grep -q 'All targets skipped' $(OUT)/sanity.log || { echo "Sanity checked no files."; exit 1; }

units: tree ## Unit tests in tests/unit, if there are any
	cd $(TREE) && if find tests/unit -name 'test_*.py' | grep -q .; then \
	  $(ANSIBLE_TEST) units --venv --color no; else echo "No unit tests."; fi

build: tree ## Build the collection
	rm -rf $(OUT)/dist
	ansible-galaxy collection build $(TREE) --output-path $(OUT)/dist

install: build ## Install the built collection in an empty folder and list its content
	rm -rf $(OUT)/installed
	ANSIBLE_COLLECTIONS_PATH=$(OUT)/installed ansible-galaxy collection install --no-deps --offline -p $(OUT)/installed $(ARTIFACT)
	ANSIBLE_COLLECTIONS_PATH=$(OUT)/installed tests/check-installed $(NAMESPACE).$(NAME)

test: lint sanity units install ## Every check that needs no container

integration: tree ## Integration tests in a container (Docker or Podman), if there are any
	@for t in tests/integration/targets/*/; do t=$$(basename "$$t"); [ ! -d "roles/$$t" ] || \
	  { echo "Rename the test target $$t to role_$$t: ansible-test would run the role instead."; exit 1; }; done
	cd $(TREE) && if find tests/integration/targets -mindepth 1 -maxdepth 1 -type d | grep -q .; then \
	  $(ANSIBLE_TEST) integration --docker ubuntu2404 --color no; else echo "No integration tests."; fi

changelog: setup ## Turn the fragments into CHANGELOG.rst for the version in galaxy.yml
	antsibull-changelog release

release-check: tree ## The version in galaxy.yml has a changelog entry and no fragment is left
	@grep -qE "^  $(subst .,\.,$(VERSION)):" changelogs/changelog.yaml || \
	  { echo "No changelog for $(VERSION): run make changelog."; exit 1; }
	@! find changelogs/fragments -name '*.y*ml' | grep . || \
	  { echo "Unreleased fragments: run make changelog."; exit 1; }

clean: ## Delete what the other targets created
	rm -rf $(WORK)/current $(WORK)/minimum
