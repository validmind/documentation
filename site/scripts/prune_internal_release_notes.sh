#!/bin/bash
# Script to drop internal-only release notes from a populated site/releases tree
#
# The release-notes repository is the source for both the public docs site and
# the internal release notes portal. Backend change pages belong to the portal
# only, so they are removed here rather than rendered and published.
#
# The _pr-*.qmd partials are kept: the CMVM release notes include them. Only
# the standalone pr-*.qmd wrapper pages go, which keeps them out of the render,
# out of sitemap.xml, and lets the next `aws s3 sync --delete` remove the
# copies already in the published bucket.

set -euo pipefail

site="${1:-site}"
releases="$site/releases"
breaking="$releases/breaking-changes-and-deprecations.qmd"

rm -f "$releases/backend-releases.qmd" "$releases/cmvm-releases.qmd"

find "$releases/backend" -name 'pr-*.qmd' -delete

# The breaking changes listing globs the pages just removed. Require the glob
# to be present before dropping it, so a rename upstream fails the build here
# instead of quietly republishing every backend page.
grep -q 'releases/backend/' "$breaking"
grep -v 'releases/backend/' "$breaking" > "$breaking.pruned"
mv "$breaking.pruned" "$breaking"
