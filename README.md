# ecTerms

A proposed, community-maintained vocabulary for ecosystem condition accounting, part of ecVerse.

**Status:** development skeleton. Example definitions are illustrative, not approved or verified against SEEA EA.

## Quick start

Install R, Quarto and the R packages below. From the repository root:

```r
install.packages(c("yaml", "jsonlite", "jsonvalidate", "DT", "rmarkdown"))
source("R/validate.R")
source("R/export.R")
source("R/build_site.R")
```

Then run `quarto preview website` in a terminal. Generated files are ignored by Git.

## GitHub setup

1. Create an empty repository, copy these files into it, commit and push to `main`.
2. Under Settings > Pages, select GitHub Actions as the source.
3. Run the Publish website workflow manually once.
4. Connect the repository to Zenodo in your Zenodo GitHub settings before publishing the first release. Check the archive metadata and licence.
5. Create a GitHub release with a tag such as `v0.1.0`. The website workflow builds all tagged releases and the development version. The newest semantic version becomes the landing page. Zenodo archives releases independently.
6. Add the version-specific DOI to the release notes or version metadata in a subsequent commit if desired; do not move existing tags.

The release workflow is triggered by release publication (not merely a tag push). All matching stable numeric tags are rendered from their own source trees; prerelease tags are excluded. Keep compatible build scripts in tagged snapshots. The version menu is generated at deployment time and is navigation metadata, not vocabulary content. Historical pages may be rebuilt by CI, so Zenodo is the archival authority for immutable release bytes.

## Layout

- `terminology/`: canonical YAML, one file per permanent concept ID.
- `schema/`: JSON Schema for concept records.
- `R/`: validation, data export and website generation.
- `website/`: Quarto website; generated term pages and downloads.
- `.github/`: workflows and contribution forms.

Use GitHub issues and pull requests to propose and review changes. See CONTRIBUTING.md.
