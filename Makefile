SHELL := /bin/bash

.PHONY: check lint test

check: lint test

lint:
	bash -n siphon
	bash -n install.sh
	bash -n Siphon.command
	bash -n tests/smoke.sh
	shellcheck -S warning siphon install.sh Siphon.command tests/smoke.sh

test:
	bash tests/smoke.sh
