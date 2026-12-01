# =============================================================================
# Project constants
# =============================================================================
IOS_BAZEL   := bazel --bazelrc=.bazelrc --bazelrc=ios/.bazelrc
# PUBLIC_BUILD=1 (CI and public clones only) builds without the git-ignored private school data.
PUBLIC_FLAGS := $(if $(filter 1,$(PUBLIC_BUILD)),--config=public)
APP_NAME    := FamilyPlanner
BUNDLE_ID   := io.github.foxyberry.familyplanner
APP_TARGET  := //ios:$(APP_NAME)

# Simulator config — override via CLI:
#   make run SIM_DEVICE="iPad Pro 11-inch (M5)" SIM_OS=26.5
SIM_DEVICE ?= iPad Pro 13-inch (M5)
SIM_OS     ?= 26.5
# Debug builds start the app clock elsewhere (time machine): make run NOW=2026-11-09T07:30 SPEED=60
LAUNCH_ARGS = $(if $(NOW),-fpNow $(NOW)) $(if $(SPEED),-fpSpeed $(SPEED)) $(if $(GRID),-fpGrid) \
              $(if $(SKIP_FACE_ID),-fpSkipFaceID) $(if $(FAMILY),-fpFamily $(FAMILY)) $(if $(DRIVER),-fpDriver)
# Agent driver on the simulator (ios/Journeys/Tests/Driver):
#   make run NOW=2026-11-10T07:30 FAMILY=sample SKIP_FACE_ID=1 DRIVER=1, then python3 tools/driver/fp-driver.py ls
# OPEN=missions opens a screen deep link (familyplanner://missions) on launch. Grown-up boards
# (OPEN=c2, debug builds) open after the unlock; SKIP_FACE_ID=1 passes it on a simulator only.
OPEN_URL = $(if $(OPEN),--payload-url familyplanner://$(OPEN))
# One simulator for tests and the app (8 GB Mac): `make run` uses the tests' own
# BAZEL_TEST_<device>_<os> simulator (//ios:test_runner finds it by that name), so it stays booted
# between runs and test runs. A test run installs its copy of the app over the dev one; the next
# `make run` puts the dev build back. Pass the same SIM_DEVICE to run and to tests.
SIM_NAME    = BAZEL_TEST_$(SIM_DEVICE)_$(SIM_OS)
SIM_RUNTIME = com.apple.CoreSimulator.SimRuntime.iOS-$(subst .,-,$(SIM_OS))
SIMULATOR   = $(shell xcrun simctl list devices "iOS $(SIM_OS)" available -j \
                | python3 -c "import sys,json; devs=[d for ds in json.load(sys.stdin)['devices'].values() for d in ds if '$(SIM_NAME)' == d['name']]; print(devs[0]['udid'] if devs else '')" 2>/dev/null)

.PHONY: build run device test test-one test-affected ui-test ux-sweep ux-states driver-check swiftlint snapshots snapshots-record sim-stop stop-dev-sims art art-scenes art-private private xcodeproj clean clean-expunge fmt lint \
        check-prereqs setup setup-ios board

# =============================================================================
# iOS
# =============================================================================

build:
	@bash scripts/check-disk.sh
	$(IOS_BAZEL) build $(PUBLIC_FLAGS) $(APP_TARGET)

# Build first, then boot the simulator, so Bazel and the Simulator never compete
# for memory at the same time (8 GB Mac). The app runs on the tests' simulator (SIM_NAME), made
# here when no test has made it yet; any other booted simulator is shut down, this one stays up.
# The app's files all carry the 1980 build time, so an install can skip a new binary of the
# same size (as on the iPad, see `device`); a touched copy in bazel-sim always installs.
run: build
	@APP=$$(find bazel-bin/ios -name "$(APP_NAME).app" -type d | head -1) && \
	rm -rf bazel-sim && mkdir bazel-sim && cp -R "$$APP" bazel-sim/ && chmod -R u+w bazel-sim && \
	find bazel-sim -exec touch {} + && \
	SIM="$(SIMULATOR)" && \
	if [ -z "$$SIM" ]; then SIM=$$(xcrun simctl create "$(SIM_NAME)" "$(SIM_DEVICE)" "$(SIM_RUNTIME)"); fi && \
	for udid in $(BOOTED_DEV_SIMS); do xcrun simctl shutdown "$$udid"; done; \
	xcrun simctl boot "$$SIM" 2>/dev/null || true && \
	open -a Simulator && \
	xcrun simctl install "$$SIM" bazel-sim/$(APP_NAME).app && \
	xcrun simctl launch --terminate-running-process "$$SIM" $(BUNDLE_ID) $(LAUNCH_ARGS) \
	$(if $(OPEN),&& sleep 3 && xcrun simctl openurl "$$SIM" familyplanner://$(OPEN))

# Build, sign and install on a real iPad, by cable or over the same Wi-Fi once it has been
# paired by cable. With a free Apple ID the
# profile lasts 7 days: run this again to renew it (installing over keeps the app's data).
# The ipa stores every file at 1980-01-01 (deterministic builds) and devicectl's incremental
# install skips files whose size and time match, so a same-size new binary never reached the
# iPad. Touching the unpacked app makes every install copy everything.
device:
	@bash scripts/check-disk.sh
	@UDID=$$(scripts/connected-ipad.sh) && \
	scripts/device-profile.sh $(BUNDLE_ID) "$$UDID" && \
	$(IOS_BAZEL) build $(PUBLIC_FLAGS) $(APP_TARGET) --config=device && \
	rm -rf bazel-device && mkdir bazel-device && \
	unzip -q bazel-bin/ios/$(APP_NAME).ipa -d bazel-device && \
	find bazel-device -exec touch {} + && \
	xcrun devicectl device install app --device "$$UDID" bazel-device/Payload/$(APP_NAME).app && \
	xcrun devicectl device process launch --terminate-existing --device "$$UDID" $(OPEN_URL) $(BUNDLE_ID) -- $(LAUNCH_ARGS) && \
	scripts/device-check.sh $(APP_NAME) bazel-device/Payload/$(APP_NAME).app/$(APP_NAME) "$$UDID"

# The shared xctestrun runner (//ios:test_runner) picks the simulator from these flags.
# Failed snapshots leave their new picture in the git-ignored __Diffs__ folder (local runs
# only: CI does not set SNAPSHOT_ARTIFACTS, keeps no artifacts and logs one line per failure).
SNAPSHOT_ENV := $(if $(CI),,SNAPSHOT_ARTIFACTS="$(CURDIR)/ios/DesignSystem/SnapshotTests/__Diffs__")

# Tests reuse their own BAZEL_TEST_<device>_<os> simulator (//ios:test_runner) and leave it
# booted, so the next run skips a 15-20 s boot. Any other booted simulator (the dev one from
# `make run`, or a test one for another SIM_DEVICE/SIM_OS) makes tests time out or fail to
# install and costs memory, so it is shut down first.
# `make sim-stop` gives the memory back when you are done testing.
BOOTED_DEV_SIMS = $(shell xcrun simctl list devices booted -j 2>/dev/null \
                    | python3 -c "import sys,json; print(' '.join(d['udid'] for ds in json.load(sys.stdin)['devices'].values() for d in ds if d['name'] != 'BAZEL_TEST_$(SIM_DEVICE)_$(SIM_OS)'))" 2>/dev/null)
stop-dev-sims:
	@for udid in $(BOOTED_DEV_SIMS); do echo "shutting down simulator $$udid"; xcrun simctl shutdown "$$udid"; done

# Every test except the snapshot pictures (tag "snapshot") and the UI tests (tag "ui").
# Extra Bazel flags: make test TEST_ARGS=--nocache_test_results (re-runs every test).
# Run `make snapshots` whenever you change DesignSystem, KitArt or a screen.
test: stop-dev-sims
	@bash scripts/check-disk.sh
	$(IOS_BAZEL) test $(PUBLIC_FLAGS) //ios/... --test_tag_filters=-snapshot,-ui $(TEST_ARGS) \
	  --ios_simulator_device="$(SIM_DEVICE)" \
	  --ios_simulator_version="$(SIM_OS)"

# One test target with the same flags as `make test` (keeps Bazel's caches warm):
#   make test-one TARGET=//ios/AppCore/Tests:AppCoreTests
test-one: stop-dev-sims
	@bash scripts/check-disk.sh
	@[ -n "$(TARGET)" ] || { echo "usage: make test-one TARGET=//ios/<Pkg>/Tests:<Target>"; exit 2; }
	$(SNAPSHOT_ENV) $(IOS_BAZEL) test $(PUBLIC_FLAGS) $(TARGET) $(TEST_ARGS) \
	  --ios_simulator_device="$(SIM_DEVICE)" \
	  --ios_simulator_version="$(SIM_OS)"

# Only the test targets the change can affect (changed files under ios/ and their Bazel rdeps), with
# the same flags: make test-affected [BASE=<rev>]  (default: the merge base with origin/develop).
test-affected:
	@bash scripts/test-affected.sh $(BASE)

# The snapshot pictures only: compares every part with its committed baseline.
SNAPSHOT_TARGET := //ios/DesignSystem/SnapshotTests:ComponentSnapshotTests
# Whole screens at journey states (ios/Journeys/Tests/Screens).
SCREEN_SNAPSHOT_TARGET := //ios/Journeys/Tests/Screens:ScreenSnapshots
snapshots: stop-dev-sims
	@bash scripts/check-disk.sh
	$(SNAPSHOT_ENV) $(IOS_BAZEL) test $(PUBLIC_FLAGS) $(SNAPSHOT_TARGET) $(SCREEN_SNAPSHOT_TARGET) $(TEST_ARGS) \
	  --ios_simulator_device="$(SIM_DEVICE)" \
	  --ios_simulator_version="$(SIM_OS)"
	@if [ -d ios/KitArt/Private/KitArtPrivate.xcassets ]; then echo "note: private art is in this checkout, so the screen snapshots skipped (PASSED compared nothing); compare them from a worktree without it"; fi

# Re-record the design system snapshot baselines into the source tree (the run itself fails:
# recording is not a pass). Compare the new pictures with the design boards before committing.
snapshots-record: stop-dev-sims
	@bash scripts/check-disk.sh
	SNAPSHOT_RECORD_DIR="$(CURDIR)/ios/DesignSystem/SnapshotTests/__Snapshots__" \
	SCREEN_SNAPSHOT_RECORD_DIR="$(CURDIR)/ios/Journeys/Tests/Screens/__Snapshots__" \
	$(IOS_BAZEL) test $(PUBLIC_FLAGS) $(SNAPSHOT_TARGET) $(SCREEN_SNAPSHOT_TARGET) --nocache_test_results \
	  --ios_simulator_device="$(SIM_DEVICE)" \
	  --ios_simulator_version="$(SIM_OS)" || true
	@ls ios/DesignSystem/SnapshotTests/__Snapshots__ | wc -l | xargs echo "part baselines:"
	@ls ios/Journeys/Tests/Screens/__Snapshots__ 2>/dev/null | wc -l | xargs echo "screen baselines:"

# The UX review's home sweep (skill ux-review): the home every 15 minutes through four days, drawn
# into .ux-review/sweep-<time>/ (git-ignored: it holds the private home drawing where there is one).
UX_SWEEP_TARGET := //ios/Journeys/Tests/Sweep:HomeSweep
ux-sweep: stop-dev-sims
	@bash scripts/check-disk.sh
	@dir="$(CURDIR)/.ux-review/sweep-$$(date +%Y%m%d-%H%M)"; mkdir -p "$$dir"; \
	UX_SWEEP_DIR="$$dir" $(IOS_BAZEL) test $(PUBLIC_FLAGS) $(UX_SWEEP_TARGET) --nocache_test_results $(TEST_ARGS) \
	  --ios_simulator_device="$(SIM_DEVICE)" \
	  --ios_simulator_version="$(SIM_OS)" && echo "home sweep: $$dir"

# Every screen state the code marks (ux-states) has a board, or is in scripts/ux-states-pending.txt.
ux-states:
	@bash scripts/ux-states.sh --check

# The thin UI tests (tag "ui"): the debug app on the simulator, for what journeys can't show.
# Slow, so not in make test, pre-push or CI.
UI_TEST_TARGET := //ios/Journeys/Tests/UI:UITests
ui-test: stop-dev-sims
	@bash scripts/check-disk.sh
	$(IOS_BAZEL) test $(PUBLIC_FLAGS) $(UI_TEST_TARGET) $(TEST_ARGS) \
	  --ios_simulator_device="$(SIM_DEVICE)" \
	  --ios_simulator_version="$(SIM_OS)"

# The agent driver's JSON journeys on the connected iPad (test mode, throwaway world), then the app
# back in normal mode: make driver-check [SKIP_INSTALL=1] [JOURNEYS="first-run"]. Manual, not CI.
driver-check:
	@SKIP_INSTALL=$(SKIP_INSTALL) bash scripts/driver-check.sh $(JOURNEYS)

# This repo's SwiftLint native rules over ios/ (tools/swiftlint). The first run builds SwiftLint
# (about 12 min), later runs take seconds. make swiftlint ARGS=--self-test checks the rules' fixtures.
swiftlint:
	@bash scripts/check-disk.sh
	@bash scripts/swiftlint.sh $(ARGS)

# Give the Simulator's memory back when you are done looking.
sim-stop:
	xcrun simctl shutdown all

# Generate an Xcode project only when Xcode is really needed.
xcodeproj:
	@if ! /opt/homebrew/bin/rsync --version >/dev/null 2>&1; then \
		echo "Installing GNU rsync (required for rules_xcodeproj on macOS 15.4+)..."; \
		brew install rsync; \
	fi
	$(IOS_BAZEL) run $(PUBLIC_FLAGS) //ios:xcodeproj
	open ios/$(APP_NAME).xcodeproj

# =============================================================================
# Crayon kit pictures
# =============================================================================

# Regenerate the public crayon kit (v0 of every drawing slot). Same input, same files.
art:
	cd tools/crayon-art && npm ci --no-audit --no-fund && node kit.js . ../../ios/KitArt/Resources/KitArt.xcassets

# The holiday scenes behind the home clock (spec A1 "Holiday scene"): build/scenes/, git-ignored.
# Debug builds bundle build/scenes/holiday/ when it is there. Needs the installed Google Chrome.
art-scenes:
	@bash scripts/art-scenes.sh

# Build the local-only override catalog from git-ignored ios/KitArt/Private/<slot>.svg.
art-private:
	@./scripts/kitart-private.sh

# Copy the school and preschool research data from the sibling private repo
# (../family-planner-private, cloned with gh when missing) into the git-ignored
# ios/Clients/SchoolDirectoryLive/Private/school-data/. Skips cleanly without access.
private:
	@./scripts/private-sync.sh

# =============================================================================
# Shared
# =============================================================================

# Local status board of the sessions' PRs, branches and the machine: http://127.0.0.1:8765
board:
	python3 tools/board/board.py --serve

clean:
	bazel clean

clean-expunge:
	bazel clean --expunge

# Only tracked Bazel files: git-ignored folders (.build from SwiftPM indexing, bazel-*) hold
# other projects' BUILD files that are not ours to format.
BAZEL_FILES = git ls-files -z '*.bazel' '*.bzl' 'BUILD' 'WORKSPACE' 'MODULE.bazel'

fmt:
	$(BAZEL_FILES) | xargs -0 buildifier

lint:
	$(BAZEL_FILES) | xargs -0 buildifier --lint=warn --mode=check

# =============================================================================
# Setup
# =============================================================================

check-prereqs:
	@./scripts/check-prereqs.sh

setup-ios:
	@./scripts/setup-ios.sh $(APP_TARGET)

setup: check-prereqs setup-ios
	@[ -f user.bazelrc ] || { cp user.bazelrc.example user.bazelrc && echo "  created user.bazelrc"; }
	@./scripts/private-sync.sh
	@[ -f .private-terms ] || { cp .private-terms.example .private-terms && echo "  created .private-terms (add your real private words)"; }
	@git config core.hooksPath .githooks && echo "  git hooks enabled (.githooks)"
	@command -v pymobiledevice3 >/dev/null || echo "  optional: uv tool install pymobiledevice3 (make device checks the iPad for crashes)"
	@echo "=== Setup complete: make build | make run | make test ==="
