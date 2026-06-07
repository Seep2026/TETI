.PHONY: env usagi build run run-built package-mac package-bundle

env:
	./scripts/usagi-env-check.sh

usagi build:
	./scripts/usagi-build.sh

run:
	./scripts/usagi-run.sh

run-built:
	./scripts/usagi-run-built.sh

package-mac:
	./scripts/usagi-package-mac.sh

package-bundle:
	./scripts/usagi-package-bundle.sh
