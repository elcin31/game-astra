#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/checks.XXXXXX")"
export ROMA_TEST_HOME="$XDG_DATA_HOME"
trap 'rm -rf "$ROMA_TEST_HOME"' EXIT
run_engine() {
    output="$ROMA_TEST_HOME/test.log"
    status=0
    godot "$@" >"$output" 2>&1 || status=$?
    cat "$output"
    if grep -Eq '(^| )ERROR:|^FAIL[: ]' "$output"; then
        echo "Engine diagnostics in $*" >&2
        return 1
    fi
    return "$status"
}
run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/run.gd
run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/run.gd -- service
for action in write read; do
    run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/restart.gd -- "$action"
done
for action in write read; do
    run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/service.gd -- "$action"
done
run_engine --headless --resolution 1280x720 -s tests/diagnostics.gd
run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/mechanics.gd
run_engine --headless --fixed-fps 60 -s tests/stride.gd
run_engine --headless -s tests/wardrobe.gd
run_engine --headless --fixed-fps 60 -s tests/combat.gd
run_engine --headless --fixed-fps 60 -s tests/trade.gd
run_engine --headless --fixed-fps 60 -s tests/commissions.gd
run_engine --headless --fixed-fps 60 -s tests/helm.gd
run_engine --headless --fixed-fps 60 -s tests/director.gd
for test in market94 receipts contacts; do
    run_engine --headless --resolution 1280x720 --fixed-fps 60 -s "tests/$test.gd"
done
for way in hist alt; do
    run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/run.gd -- "$way"
    run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/tour.gd -- "$way"
    run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/reenter.gd -- "$way"
done
run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/field.gd
run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/tableaux.gd
run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/command.gd
run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/mandates.gd
run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/relics.gd
run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/registry.gd
run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/rations.gd
run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/civic_input.gd
run_engine --headless --resolution 1280x720 --fixed-fps 60 -s tests/naval_budget.gd
run_engine --headless -s tests/lifecycle.gd
for test in markers pilots galley tow; do
    run_engine --headless --resolution 1280x720 --fixed-fps 60 -s "tests/$test.gd"
done
