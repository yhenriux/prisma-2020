#' Build and validate PRISMA 2020 study-flow counts
#'
#' Counts represent records, reports, and studies separately. Reports may
#' include multiple publications about one study, so reports_included and
#' studies_included are explicit inputs. The function checks arithmetic and
#' does not infer missing search or screening results.
#'
#' @param databases Records identified through databases.
#' @param registers Records identified through registers.
#' @param other_sources Records identified through other sources.
#' @param duplicates Duplicate records removed before screening.
#' @param removed_by_automation Records removed by automation before screening.
#' @param other_removed Other records removed before screening.
#' @param records_screened Records screened by title/abstract. Defaults to the derived count.
#' @param records_excluded Records excluded at title/abstract screening.
#' @param reports_sought Reports sought for retrieval. Defaults to the derived count.
#' @param reports_not_retrieved Reports that could not be retrieved.
#' @param reports_assessed Reports assessed for eligibility. Defaults to the derived count.
#' @param full_text_exclusions Data.frame with columns reason and n.
#' @param reports_included Reports included in the review. Defaults to derived count.
#' @param studies_included Studies included in the review. Defaults to reports_included.
#' @return A list containing counts, reasons, and validation results.
#' @export
prisma_flow <- function(databases = 0L, registers = 0L, other_sources = 0L,
                        duplicates = 0L, removed_by_automation = 0L, other_removed = 0L,
                        records_screened = NULL, records_excluded = 0L,
                        reports_sought = NULL, reports_not_retrieved = 0L,
                        reports_assessed = NULL,
                        full_text_exclusions = data.frame(reason = character(), n = integer()),
                        reports_included = NULL, studies_included = NULL) {
  vals <- list(databases = databases, registers = registers, other_sources = other_sources,
               duplicates = duplicates, removed_by_automation = removed_by_automation,
               other_removed = other_removed, records_excluded = records_excluded,
               reports_not_retrieved = reports_not_retrieved)
  .check_counts(vals)
  identified <- databases + registers + other_sources
  screened_expected <- identified - duplicates - removed_by_automation - other_removed
  if (screened_expected < 0) stop("Pre-screening removals exceed identified records.", call. = FALSE)
  if (is.null(records_screened)) records_screened <- screened_expected
  .check_counts(list(records_screened = records_screened))
  if (records_screened != screened_expected) stop("records_screened does not reconcile with identified records and pre-screening removals.", call. = FALSE)
  sought_expected <- records_screened - records_excluded
  if (sought_expected < 0) stop("records_excluded exceeds records_screened.", call. = FALSE)
  if (is.null(reports_sought)) reports_sought <- sought_expected
  .check_counts(list(reports_sought = reports_sought))
  if (reports_sought != sought_expected) stop("reports_sought must equal records_screened minus records_excluded.", call. = FALSE)
  assessed_expected <- reports_sought - reports_not_retrieved
  if (assessed_expected < 0) stop("reports_not_retrieved exceeds reports_sought.", call. = FALSE)
  if (is.null(reports_assessed)) reports_assessed <- assessed_expected
  .check_counts(list(reports_assessed = reports_assessed))
  if (reports_assessed != assessed_expected) stop("reports_assessed must equal reports_sought minus reports_not_retrieved.", call. = FALSE)
  if (!is.data.frame(full_text_exclusions) || !all(c("reason", "n") %in% names(full_text_exclusions)))
    stop("full_text_exclusions must be a data.frame with columns reason and n.", call. = FALSE)
  if (nrow(full_text_exclusions)) .check_counts(as.list(stats::setNames(full_text_exclusions$n, full_text_exclusions$reason)))
  if (any(!nzchar(trimws(as.character(full_text_exclusions$reason))))) stop("Every full-text exclusion needs a reason.", call. = FALSE)
  excluded_ft <- if (nrow(full_text_exclusions)) sum(full_text_exclusions$n) else 0L
  included_expected <- reports_assessed - excluded_ft
  if (included_expected < 0) stop("Full-text exclusions exceed reports assessed.", call. = FALSE)
  if (is.null(reports_included)) reports_included <- included_expected
  .check_counts(list(reports_included = reports_included))
  if (reports_included != included_expected) stop("reports_included must equal reports_assessed minus full-text exclusions.", call. = FALSE)
  if (is.null(studies_included)) studies_included <- reports_included
  .check_counts(list(studies_included = studies_included))
  if (studies_included > reports_included) stop("studies_included cannot exceed reports_included; one study can have multiple reports.", call. = FALSE)
  result <- list(
    counts = list(databases = databases, registers = registers, other_sources = other_sources,
                  identified = identified, duplicates = duplicates,
                  removed_by_automation = removed_by_automation, other_removed = other_removed,
                  records_screened = records_screened, records_excluded = records_excluded,
                  reports_sought = reports_sought, reports_not_retrieved = reports_not_retrieved,
                  reports_assessed = reports_assessed, full_text_reports_excluded = excluded_ft,
                  reports_included = reports_included, studies_included = studies_included),
    full_text_exclusions = full_text_exclusions,
    validation = list(valid = TRUE, errors = character())
  )
  class(result) <- "prisma_flow"
  result
}

#' Validate a PRISMA flow object
#'
#' @param flow Object returned by [prisma_flow()].
#' @return A list with valid and errors.
#' @export
prisma_flow_validate <- function(flow) {
  if (!inherits(flow, "prisma_flow")) return(list(valid = FALSE, errors = "Object is not a prisma_flow."))
  c <- flow$counts
  errors <- character()
  if (c$identified != c$databases + c$registers + c$other_sources) errors <- c(errors, "Identified-record total does not reconcile.")
  if (c$records_screened != c$identified - c$duplicates - c$removed_by_automation - c$other_removed) errors <- c(errors, "Screening count does not reconcile.")
  if (c$reports_sought != c$records_screened - c$records_excluded) errors <- c(errors, "Reports sought do not reconcile.")
  if (c$reports_assessed != c$reports_sought - c$reports_not_retrieved) errors <- c(errors, "Reports assessed do not reconcile.")
  if (c$reports_included != c$reports_assessed - c$full_text_reports_excluded) errors <- c(errors, "Reports included do not reconcile.")
  list(valid = !length(errors), errors = errors)
}

.check_counts <- function(x) {
  if (any(lengths(x) != 1L)) stop("Each count must be a single value.", call. = FALSE)
  v <- unlist(x, use.names = FALSE)
  if (!is.numeric(v)) stop("Counts must be numeric whole numbers.", call. = FALSE)
  if (anyNA(v) || any(!is.finite(v)) || any(v < 0) || any(v != floor(v)))
    stop("Counts must be finite, non-missing, non-negative whole numbers.", call. = FALSE)
}

#' Render PRISMA flow as Mermaid text
#'
#' @param flow Object returned by [prisma_flow()].
#' @param title Diagram title.
#' @return Character string containing Mermaid flowchart syntax.
#' @export
prisma_flow_mermaid <- function(flow, title = "PRISMA 2020 flow of studies") {
  chk <- prisma_flow_validate(flow)
  if (!chk$valid) stop(paste(chk$errors, collapse = " "), call. = FALSE)
  counts <- flow$counts
  quote_node <- function(x) gsub('["\\r\\n]', " ", as.character(x))
  source_lines <- c(sprintf("Records identified from databases (n = %s)", counts$databases),
                    sprintf("Records identified from registers (n = %s)", counts$registers),
                    sprintf("Records identified from other sources (n = %s)", counts$other_sources))
  excluded_lines <- if (nrow(flow$full_text_exclusions))
    paste0(flow$full_text_exclusions$reason, " (n = ", flow$full_text_exclusions$n, ")") else "None (n = 0)"
  lines <- c("flowchart TD",
    sprintf("  T[\"%s\"]", quote_node(title)),
    sprintf("  A[\"%s\"]", paste(quote_node(source_lines), collapse = "<br/>")),
    sprintf("  B[\"Records removed before screening<br/>Duplicates: %s<br/>Automation: %s<br/>Other: %s\"]", counts$duplicates, counts$removed_by_automation, counts$other_removed),
    sprintf("  C[\"Records screened (n = %s)\"]", counts$records_screened),
    sprintf("  D[\"Records excluded (n = %s)\"]", counts$records_excluded),
    sprintf("  E[\"Reports sought for retrieval (n = %s)\"]", counts$reports_sought),
    sprintf("  F[\"Reports not retrieved (n = %s)\"]", counts$reports_not_retrieved),
    sprintf("  G[\"Reports assessed for eligibility (n = %s)\"]", counts$reports_assessed),
    sprintf("  H[\"Reports excluded<br/>%s\"]", paste(quote_node(excluded_lines), collapse = "<br/>")),
    sprintf("  I[\"Reports included (n = %s)<br/>Studies included (n = %s)\"]", counts$reports_included, counts$studies_included),
    "  T --> A --> B --> C --> E --> G --> I", "  C --> D", "  E --> F", "  G --> H")
  paste(lines, collapse = "\n")
}

#' Export flow diagram data and Mermaid source
#'
#' @param flow Object returned by [prisma_flow()].
#' @param file File path ending in .mmd or .md.
#' @param title Diagram title.
#' @return Invisibly returns file path.
#' @export
prisma_flow_export <- function(flow, file, title = "PRISMA 2020 flow of studies") {
  writeLines(prisma_flow_mermaid(flow, title), file, useBytes = TRUE)
  invisible(normalizePath(file, winslash = "/", mustWork = FALSE))
}
