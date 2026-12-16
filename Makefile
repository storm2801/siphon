SHELL := /bin/bash

.PHONY: check lint test security

check: lint test security

lint:
	bash -n siphon
	bash -n install.sh
	bash -n Siphon.command
	bash -n tests/smoke.sh
	bash -n tests/security.sh
	shellcheck -S warning siphon install.sh Siphon.command tests/smoke.sh tests/security.sh

test:
	bash tests/smoke.sh

security:
	bash tests/security.sh
