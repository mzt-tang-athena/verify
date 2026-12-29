include template.mk

.PHONY: lint lint-docs ci deps ensure-vale sync-styles hooks check-media test-check-media test-worktree-setup

lint: sync-styles lint-docs
lint-docs:
	vale $(DOCS_MD)

ci: check-secrets check-records check-media test-check-media check-doc-layout \
	test-check-doc-layout test-worktree-setup deps ensure-vale sync-packages sync-styles lint-docs

check-media:
	@scripts/check-media.sh

test-check-media:
	@bash scripts/test-check-media.sh

deps:
	npm ci

ensure-vale:
	@command -v vale >/dev/null || { echo "vale is not installed; see docs/guides/toolchain.md"; exit 1; }
	@vale --version

hooks:
	@git config --local core.hooksPath hooks
	@echo "hooks: core.hooksPath set to hooks"

sync-styles:
	npx vale-rules sync

test-worktree-setup:
	@bash scripts/test-worktree-setup.sh
