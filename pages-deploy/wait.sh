#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 Damián Búho <damian.buho@proton.me>
#
# SPDX-License-Identifier: MIT

# wait.sh — poll this run until artifact PAGES_ARTIFACT is listed, bounded by PAGES_WAIT_TRIES with doubling backoff

set -euo pipefail

name="${PAGES_ARTIFACT:?}"
tries="${PAGES_WAIT_TRIES:-8}"
delay=1
for ((try = 1; try <= tries; try++)); do
	if ! count="$(gh api "repos/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID}/artifacts?name=${name}" --jq '.total_count')"; then
		echo "pages-deploy: artifact=${name} listing unavailable, deploying without the wait" >&2
		exit 0
	fi
	echo "pages-deploy: artifact=${name} try=${try}/${tries} listed=${count}"
	if ((count > 0)); then
		exit 0
	fi
	sleep "$((delay + RANDOM % delay))"
	delay=$((delay * 2))
done
echo "pages-deploy: artifact=${name} still unlisted after ${tries} tries" >&2
exit 1
