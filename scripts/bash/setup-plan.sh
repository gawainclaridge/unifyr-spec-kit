#!/usr/bin/env bash

set -e

# Parse command line arguments
JSON_MODE=false
FRESH=false
ARGS=()

for arg in "$@"; do
    case "$arg" in
        --json) 
            JSON_MODE=true 
            ;;
        --fresh)
            FRESH=true
            ;;
        --help|-h) 
            echo "Usage: $0 [--json] [--fresh]"
            echo "  --json    Output results in JSON format"
            echo "  --fresh   Start plan.md again from the template (the old plan is backed up first)"
            echo "  --help    Show this help message"
            exit 0 
            ;;
        *) 
            ARGS+=("$arg") 
            ;;
    esac
done

# Get script directory and load common functions
SCRIPT_DIR="$(CDPATH="" cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

# Get all paths and variables from common functions
eval $(get_feature_paths)

# Check if we're on a proper feature branch (only for git repos)
check_feature_branch "$CURRENT_BRANCH" "$HAS_GIT" || exit 1

# Ensure the feature directory exists
mkdir -p "$FEATURE_DIR"

# Never overwrite an existing plan: it holds decisions and answers recorded in earlier runs.
# A re-run updates it (PLAN_MODE=update). --fresh backs it up, then starts again from the template.
# Status messages go to stderr so --json output stays valid JSON.
TEMPLATE="$REPO_ROOT/.specify/templates/plan-template.md"
PLAN_MODE="new"
PLAN_BACKUP=""

if [[ -s "$IMPL_PLAN" ]] && ! { [[ -f "$TEMPLATE" ]] && cmp -s "$TEMPLATE" "$IMPL_PLAN"; }; then
    if $FRESH; then
        PLAN_BACKUP="$IMPL_PLAN.$(date +%Y%m%d-%H%M%S).bak"
        cp "$IMPL_PLAN" "$PLAN_BACKUP"
        PLAN_MODE="fresh"
        echo "Backed up existing plan to $PLAN_BACKUP" >&2
    else
        PLAN_MODE="update"
        echo "Keeping existing plan at $IMPL_PLAN (update mode; pass --fresh to start again)" >&2
    fi
fi

if [[ "$PLAN_MODE" != "update" ]]; then
    if [[ -f "$TEMPLATE" ]]; then
        cp "$TEMPLATE" "$IMPL_PLAN"
        echo "Copied plan template to $IMPL_PLAN" >&2
    else
        echo "Warning: Plan template not found at $TEMPLATE" >&2
        # Create a basic plan file if template doesn't exist
        touch "$IMPL_PLAN"
    fi
fi

# Output results
if $JSON_MODE; then
    printf '{"FEATURE_SPEC":"%s","IMPL_PLAN":"%s","SPECS_DIR":"%s","BRANCH":"%s","HAS_GIT":"%s","CHARTER":"%s","CONSTITUTION":"%s","PLAN_MODE":"%s","PLAN_BACKUP":"%s"}\n' \
        "$FEATURE_SPEC" "$IMPL_PLAN" "$FEATURE_DIR" "$CURRENT_BRANCH" "$HAS_GIT" "$CHARTER" "$CONSTITUTION" "$PLAN_MODE" "$PLAN_BACKUP"
else
    echo "FEATURE_SPEC: $FEATURE_SPEC"
    echo "IMPL_PLAN: $IMPL_PLAN"
    echo "SPECS_DIR: $FEATURE_DIR"
    echo "BRANCH: $CURRENT_BRANCH"
    echo "HAS_GIT: $HAS_GIT"
    echo "CHARTER: $CHARTER"
    echo "CONSTITUTION: $CONSTITUTION"
    echo "PLAN_MODE: $PLAN_MODE"
    echo "PLAN_BACKUP: $PLAN_BACKUP"
fi

