source("R/export.R")

dir.create("website/terms", showWarnings = FALSE)

# Lookup table for concept names
term_names <- setNames(
  vapply(terms, function(x) x$preferred_term, ""),
  vapply(terms, function(x) x$id, "")
)

# Convert YAML field names to readable headings
format_heading <- function(x) {
  x <- gsub("_", " ", x)
  paste0(toupper(substr(x, 1, 1)), substring(x, 2))
}

# Generate links to other concepts
format_links <- function(ids) {
  if (!length(ids)) return("*None*")

  ids <- unlist(ids, use.names = FALSE)
  labels <- unname(term_names[ids])

  labels[is.na(labels)] <- ids[is.na(labels)]

  paste0("- [", labels, "](", ids, ".qmd)")
}

# Recursively format YAML content as Markdown
format_value <- function(x, level = 3) {

  if (is.null(x) || length(x) == 0) {
    return("*Not specified*")
  }

  if (is.list(x) && !is.null(names(x))) {

    return(unlist(lapply(names(x), function(nm) {
      c(
        paste(strrep("#", min(level, 6)), format_heading(nm)),
        "",
        format_value(x[[nm]], level + 1),
        ""
      )
    }), use.names = FALSE))

  }

  if (is.list(x)) {
    return(unlist(lapply(x, function(item) {
      c(format_value(item, level), "")
    }), use.names = FALSE))
  }

  if (length(x) > 1) {
    return(paste0("- ", x))
  }

  as.character(x)
}

# Generate individual concept pages
for (x in terms) {

  content <- c(
    "---",
    paste0(
      "title: ",
      jsonlite::toJSON(x$preferred_term, auto_unbox = TRUE)
    ),
    "---",
    "",
    paste0("**Concept ID:** `", x$id, "`"),
    ""
  )

  # These fields are already displayed above
  exclude <- c("id", "preferred_term")

  # Fields containing references to other concepts
  link_fields <- c(
    "broader_concepts",
    "narrower_concepts",
    "related_concepts",
    "replaced_by"
  )

  # Iterate through all remaining YAML fields
  for (field in setdiff(names(x), exclude)) {

    value <- if (field %in% link_fields) {
      format_links(x[[field]])
    } else {
      format_value(x[[field]])
    }

    content <- c(
      content,
      paste("##", format_heading(field)),
      "",
      value,
      ""
    )
  }

  writeLines(
    enc2utf8(content),
    file.path("website/terms", paste0(x$id, ".qmd")),
    useBytes = TRUE
  )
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
