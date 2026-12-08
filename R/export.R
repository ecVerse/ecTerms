source("R/validate.R")
dir.create("website/downloads", recursive = TRUE, showWarnings = FALSE)
# Keep full metadata in JSON, flatten lists in the convenience CSV.
for (i in seq_along(terms)) {
  for (key in c("alternative_terms", "source", "related_concepts", "broader_concepts"))
    terms[[i]][[key]] <- as.list(terms[[i]][[key]])
}
jsonlite::write_json(terms, "website/downloads/terminology.json", auto_unbox = TRUE, pretty = TRUE)
rows <- lapply(terms, function(x) {
  x$source <- as.character(jsonlite::toJSON(x$source, auto_unbox = TRUE))
  x <- lapply(x, function(v) paste(unlist(v), collapse = "; "))
  as.data.frame(x, stringsAsFactors = FALSE)
})
write.csv(do.call(rbind, rows), "website/downloads/terminology.csv", row.names = FALSE, fileEncoding = "UTF-8")
