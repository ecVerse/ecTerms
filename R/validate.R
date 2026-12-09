# Run from the repository root.
read_terms <- function() {
  files <- sort(list.files("terminology", pattern = "[.]yml$", full.names = TRUE))
  stopifnot(length(files) > 0L)
  terms <- lapply(files, yaml::read_yaml)
  validator <- jsonvalidate::json_validator("schema/terminology.schema.json", engine = "ajv")
  for (i in seq_along(terms)) {
    x <- terms[[i]]
    for (key in c("alternative_terms", "source", "related_concepts", "broader_concepts"))
      x[[key]] <- as.list(x[[key]])
    result <- validator(jsonlite::toJSON(x, auto_unbox = TRUE, null = "null"), verbose = TRUE)
    if (!isTRUE(result)) {
      errors <- capture.output(
       print(attr(result, "errors"))
     )
      stop(
        "Invalid concept: ", files[i],
        "\n\nValidation errors:\n",
        paste(errors, collapse = "\n"),
        call. = FALSE
       )
    }
    stopifnot(basename(files[i]) == paste0(x$id, ".yml"))
    if (x$definition_type %in% c("adopted", "adapted") &&
      !length(x$source)) {
        stop("Source required: ", x$id)
      }
    if (numeric_version(x$modified_in) < numeric_version(x$introduced_in)) stop("Invalid version history: ", x$id)
  }
  ids <- vapply(terms, `[[`, "", "id")
  stopifnot(!anyDuplicated(ids))
  for (x in terms) {
    links <- unlist(c(x$related_concepts, x$broader_concepts))
    if (any(!links %in% ids) || x$id %in% links) stop("Invalid concept links: ", x$id)
  }
  terms
}
terms <- read_terms()
message("Validated ", length(terms), " concepts")
