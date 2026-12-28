# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mark LaPointe
#
# Thin wrapper of a fork. The build is upstream's own: see README.md.

REPO_PURPOSE = fork
UPSTREAM_BUILD = none, news.json is read as it is
JSON = 0

help:
	@printf '%s\n' \
		"purpose: $(REPO_PURPOSE)" \
		"build with: $(UPSTREAM_BUILD)" \
		"Targets:" \
		"  make help       this message (default)" \
		"  make purpose    print REPO_PURPOSE" \
		"  make preflight  report missing tools (JSON=1 for JSON)" \
		"  make test       fail when a file still names an upstream repository, and news.json"

.PHONY: help purpose preflight test

purpose:
	@printf '%s\n' "$(REPO_PURPOSE)"

preflight:
	@missing=0; items=; \
	for c in git python3; do \
		if command -v $$c >/dev/null 2>&1; then ok=true; else ok=false; missing=1; fi; \
		[ "$(JSON)" = 1 ] || printf '%s: %s\n' "$$c" "$$ok"; \
		items="$$items$${items:+, }{\"name\": \"$$c\", \"available\": $$ok}"; \
	done; \
	if [ "$(JSON)" = 1 ]; then \
		printf '{"schema_version": "1.0", "tool": "preflight", "purpose": "%s", "status": [%s], "items": []}\n' "$(REPO_PURPOSE)" "$$items"; \
	fi; \
	exit $$missing

test:
	sh tests/fork-links-test.sh
	python3 -m json.tool news.json >/dev/null
