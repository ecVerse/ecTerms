source("R/export.R")
dir.create("website/terms", showWarnings = FALSE)
for (x in terms) {
  links <- function(ids) if (length(ids)) paste(sprintf("[%s](%s.qmd)", unlist(ids), unlist(ids)), collapse = ", ") else "None"
  sources <- if (length(x$source)) vapply(x$source, function(s) paste(unlist(s), collapse = ", "), "") else "No verified source yet."
  writeLines(c("---", paste0("title: ", jsonlite::toJSON(x$preferred_term, auto_unbox = TRUE)), "---", "", paste0("**Concept ID:** `", x$id, "`"), "", paste0("**Status:** ", x$status, " | **Definition type:** ", x$definition_type), "", "## Definition", x$definition, "", "## Usage notes", x$usage_note, "", "## Alternative terms", paste(unlist(x$alternative_terms), collapse = ", "), "", "## Related concepts", links(x$related_concepts), "", "## Broader concepts", links(x$broader_concepts), "", "## Sources", sources, "", paste0("Introduced in ", x$introduced_in, "; modified in ", x$modified_in, ".")), file.path("website/terms", paste0(x$id, ".qmd")), useBytes = TRUE)
}
version <- Sys.getenv("ECTERMS_VERSION", "dev")
versions <- strsplit(Sys.getenv("ECTERMS_VERSIONS", "dev"), ",", fixed = TRUE)[[1]]
options <- paste(sprintf('<option value="%s"%s>%s</option>', versions, ifelse(versions == version, ' selected', ''), versions), collapse = "")
# Paths are relative to the current version's root; the script locates that root from the page URL.
nav <- paste0(
  '<div id="ecterms-version" style="padding: .5rem 1rem">',
  '<label for="ecterms-select">Vocabulary version: </label>',
  '<select id="ecterms-select">',
  options,
  '</select></div>',
  r"(
    <script>
      document.getElementById("ecterms-select")
        .addEventListener("change", function() {
          const u = new URL(location.href);
          const m = u.pathname.match(/^(.*?)(?:\/versions\/[^/]+|\/dev)(?:\/|$)/);
          if (!m) return;
          const base = m[1];
          location.href = base + (
            this.value === "dev"
              ? "/dev/"
              : "/versions/" + this.value + "/"
          );
        });
    </script>
  )"
)
writeLines(nav, "website/version-nav.html")
