.PHONY: dev test build check lint ci setup deps hooks

dev:
	blood run

test:
	blood --frozen test

build:
	blood --frozen build -o ./university_api

check:
	blood --frozen check

lint:
	blood --frozen lint

ci: check lint test build

setup: deps hooks

deps:
	blood pkg fetch

hooks:
	@case "$$(git config --get core.hooksPath)" in \
		""|.githooks) ;; \
		*) echo "Custom Git hooks are already configured. Check core.hooksPath before switching." >&2; exit 1 ;; \
	esac
	git config --local core.hooksPath .githooks
