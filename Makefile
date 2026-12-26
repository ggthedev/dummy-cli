# Made from blueprint 0.42.0

# ── FILLED IN BY THE TOOL, from rules.yaml ───────────────────────────────
PROJECT = dummy-cli
PACKAGE_ID = com.ggthedev.dummy-cli
MODULES =
CMD_build = go build -o bin/dummy-cli ./cmd/dummy-cli
CMD_run = ./bin/dummy-cli
CMD_test = go test ./...
CMD_coverage = go test -cover ./...
CMD_lint = gofmt -d . | (! grep .) && go vet ./...
CMD_fmt = gofmt -w .
CMD_docs = go list ./... | xargs -n 1 go doc -cmd -all -u
CLEAN = bin coverage.out
TOOLS = go:1.26

# ── SAME IN EVERY PROJECT ────────────────────────────────────────────────
.DEFAULT_GOAL := help
PID := .run/server.pid
LOG := .run/server.log
ALIVE = [ -f $(PID) ] && kill -0 "$$(cat $(PID))" 2>/dev/null

##@ Everyday
help: ## Show this list
	@awk 'BEGIN {FS = ":.*## "} \
	  /^##@ / {printf "\n%s\n", substr($$0, 5)} \
	  /^[a-z-]+:.*## / {printf "  make %-14s %s\n", $$1, $$2}' Makefile
doctor: ## Check that the needed tools are installed (installs nothing)
	@./scripts/common/doctor.sh $(TOOLS)
hooks: ## Turn on the commit checks (once after cloning)
	@git config core.hooksPath scripts/common/hooks && echo "Commit checks are on."
build: ## Build the project
run: build ## Run in the foreground (Ctrl-C stops it)
	$(CMD_run)
test: ## Run the tests
coverage: ## Run the tests and show coverage
lint: ## Check the code for problems
fmt: ## Format the code
docs: ## Build the documentation pages from the code comments
ci: lint test build ## Everything the pipeline runs, in one go
clean: ## Delete build output and temporary files
	rm -rf dist $(CLEAN)
	@for m in $(MODULES); do $(MAKE) -C $$m $@ || exit 1; done

##@ Service
start: build ## Start in the background
	@if $(ALIVE); then echo "Already running (pid $$(cat $(PID)))"; exit 0; fi; \
	mkdir -p .run; nohup $(CMD_run) > $(LOG) 2>&1 & echo $$! > $(PID); sleep 1; \
	if $(ALIVE); then echo "Started (pid $$(cat $(PID)))"; \
	else echo "Failed to start:"; cat $(LOG); rm -f $(PID); exit 1; fi
stop: ## Stop the background service
	@if $(ALIVE); then kill "$$(cat $(PID))" && echo "Stopped"; else echo "Not running"; fi; rm -f $(PID)
restart: stop start ## Stop, then start again
status: ## Is the service running?
	@if $(ALIVE); then echo "Running (pid $$(cat $(PID)))"; else echo "Not running"; fi
logs: ## Follow the service log live (Ctrl-C to leave)
	@if [ -f $(LOG) ]; then tail -f $(LOG); else echo "No log yet. Run make start first."; fi

##@ Paperwork
version: ## Show the current and next version
	@./scripts/common/semver.sh --dry-run
	@./scripts/common/changelog.sh check || true
changelog: ## Add new commits to CHANGELOG.md (keeps your edits)
	@./scripts/common/changelog.sh update
dist: build ## Pack the build into dist/ for a release
	@./scripts/common/dist.sh $(PROJECT) $(firstword $(CMD_run))
package: $(if $(APP),,build) ## Make a signed .dmg or .pkg for other Macs (only when you want one)
	@./scripts/common/package.sh $(PROJECT) $(PACKAGE_ID) $(firstword $(CMD_run))
release: ## Prepare a release (ask your AI tool to do it, so the docs are checked first)
	@DOCS="$(DOCS)" VERSION_FILES="$(VERSION_FILES)" ./scripts/common/release.sh prepare
pr: ## Write the PR description from the commits
	@./scripts/common/gen-pr.sh
release-notes: ## Show the newest release from CHANGELOG.md
	@./scripts/common/changelog.sh notes

# Runs this project's own command, then the same target in every module.
build test coverage lint fmt docs:
	$(if $(CMD_$@),$(CMD_$@),@:)
	@for m in $(MODULES); do $(MAKE) -C $$m $@ || exit 1; done

.PHONY: help doctor hooks build test coverage lint fmt docs ci clean run start stop restart status logs version changelog dist package release pr release-notes
