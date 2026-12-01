#' Create a search-source log template
#'
#' @param n Number of blank rows.
#' @return Empty data.frame with fields useful for PRISMA Items 6 and 7.
#' @export
prisma_search_template <- function(n = 1L) {
  .check_counts(list(n = n))
  data.frame(source_id = rep("", n), source_name = rep("", n),
             source_type = rep("database", n), platform_or_url = rep("", n),
             coverage = rep("", n), searched_on = rep("", n),
             exact_query = rep("", n), filters_and_limits = rep("", n),
             records_identified = rep(NA_integer_, n), export_file = rep("", n),
             sha256 = rep("", n), notes = rep("", n), stringsAsFactors = FALSE)
}

#' Create a screening-decision template
#'
#' @param record_ids Optional vector of stable record identifiers.
#' @param reviewers Reviewer identifiers to create one row per reviewer and record.
#' @return Empty decision data.frame for title/abstract and full-text stages.
#' @export
prisma_screening_template <- function(record_ids = character(), reviewers = c("reviewer_1", "reviewer_2")) {
  if (length(reviewers) == 0L) stop("At least one reviewer identifier is required.", call. = FALSE)
  x <- expand.grid(record_id = as.character(record_ids), reviewer_id = reviewers,
                   stage = c("title_abstract", "full_text"), stringsAsFactors = FALSE)
  x$decision <- ""
  x$exclusion_reason <- ""
  x$decided_at <- ""
  x$evidence_note <- ""
  x
}

#' Validate reviewer-level screening records
#'
#' @param decisions Data.frame created by [prisma_screening_template()] and filled by reviewers.
#' @param require_complete Require a decision for every row.
#' @param require_dual Require two or more distinct reviewers for each record and stage.
#' @return A list with validity, errors, and record-stage disagreements.
#' @export
prisma_screening_validate <- function(decisions, require_complete = FALSE, require_dual = TRUE) {
  required <- c("record_id", "reviewer_id", "stage", "decision", "exclusion_reason")
  if (!is.data.frame(decisions) || !all(required %in% names(decisions)))
    return(list(valid = FALSE, errors = "Screening data are missing required columns.", disagreements = character()))
  errors <- character()
  if (anyDuplicated(paste(decisions$record_id, decisions$reviewer_id, decisions$stage, sep = "\r")))
    errors <- c(errors, "Duplicate record_id/reviewer_id/stage rows.")
  if (any(!decisions$stage %in% c("title_abstract", "full_text"))) errors <- c(errors, "Unknown screening stage.")
  if (require_complete && any(!nzchar(trimws(decisions$decision)))) errors <- c(errors, "One or more screening decisions are blank.")
  filled <- decisions[nzchar(trimws(decisions$decision)), , drop = FALSE]
  allowed <- c("include", "exclude", "uncertain")
  if (any(!filled$decision %in% allowed)) errors <- c(errors, "Decision values must be include, exclude, or uncertain.")
  bad_reason <- filled$stage == "full_text" & filled$decision == "exclude" &
    (is.na(filled$exclusion_reason) | !nzchar(trimws(filled$exclusion_reason)))
  if (any(bad_reason)) errors <- c(errors, "Every full-text exclusion needs a documented reason.")
  key <- paste(decisions$record_id, decisions$stage, sep = " / ")
  reviewer_n <- tapply(decisions$reviewer_id[nzchar(trimws(decisions$decision))],
                       key[nzchar(trimws(decisions$decision))], function(z) length(unique(z)))
  if (require_dual && length(reviewer_n) && any(reviewer_n < 2L))
    errors <- c(errors, "At least one completed record-stage has fewer than two reviewers.")
  decision_key <- paste(filled$record_id, filled$stage, sep = " / ")
  disagreements <- names(which(vapply(split(filled$decision, decision_key), function(z) length(unique(z)) > 1L, logical(1))))
  list(valid = !length(errors), errors = errors, disagreements = disagreements)
}

#' Create an adjudication log from reviewer-level decisions
#'
#' @param decisions Data.frame returned by [prisma_screening_template()] and completed by reviewers.
#' @param only_disagreements Include only record-stage groups with conflicting decisions.
#' @return Data.frame for documenting final decisions and adjudication rationale.
#' @export
prisma_adjudication_template <- function(decisions, only_disagreements = TRUE) {
  required <- c("record_id", "reviewer_id", "stage", "decision")
  if (!is.data.frame(decisions) || !all(required %in% names(decisions)))
    stop("Screening data are missing required columns.", call. = FALSE)
  filled <- decisions[!is.na(decisions$decision) & nzchar(trimws(decisions$decision)), , drop = FALSE]
  if (!nrow(filled)) return(data.frame(record_id=character(), stage=character(), initial_decisions=character(),
    final_decision=character(), adjudicator=character(), resolution_note=character(), resolved_at=character(),
    stringsAsFactors=FALSE))
  key <- paste(filled$record_id, filled$stage, sep = "\r")
  groups <- split(seq_len(nrow(filled)), key)
  rows <- lapply(groups, function(ix) {
    z <- filled[ix, , drop = FALSE]
    decisions_text <- paste(paste0(z$reviewer_id, ": ", z$decision), collapse = "; ")
    disagreement <- length(unique(z$decision)) > 1L
    if (only_disagreements && !disagreement) return(NULL)
    data.frame(record_id = z$record_id[1], stage = z$stage[1], initial_decisions = decisions_text,
               final_decision = "", adjudicator = "", resolution_note = "", resolved_at = "",
               stringsAsFactors = FALSE)
  })
  rows <- Filter(Negate(is.null), rows)
  if (!length(rows)) return(data.frame(record_id=character(), stage=character(), initial_decisions=character(),
    final_decision=character(), adjudicator=character(), resolution_note=character(), resolved_at=character(),
    stringsAsFactors=FALSE))
  do.call(rbind, rows)
}

#' Summarise PRISMA reporting readiness
#'
#' @param checklist Checklist data.frame from [prisma_checklist()].
#' @param flow Optional object from [prisma_flow()].
#' @return A list with checklist and flow status.
#' @export
prisma_report <- function(checklist, flow = NULL) {
  cv <- prisma_checklist_validate(checklist)
  status_counts <- as.list(table(factor(checklist$status,
     levels = c("not_started", "in_progress", "reported", "not_applicable"))))
  names(status_counts) <- c("not_started", "in_progress", "reported", "not_applicable")
  fv <- if (is.null(flow)) list(valid = NA, errors = "No flow object supplied.") else prisma_flow_validate(flow)
  list(checklist = list(valid = cv$valid, errors = cv$errors,
                        pending_items = cv$pending, status_counts = status_counts),
       flow = fv,
       note = "Readiness summary only. It does not certify methodological quality or PRISMA compliance.")
}
