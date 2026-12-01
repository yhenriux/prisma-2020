#' Create a PRISMA 2020 reporting checklist
#'
#' Returns the PRISMA 2020 main checklist, the 12-item abstract checklist, or
#' both. Each row includes a reporting status and space for manuscript location
#' and evidence notes. A checklist entry is a reporting prompt, not a quality
#' score or a certification of methodological validity.
#'
#' @param type One of "main", "abstract", or "all".
#' @return A data.frame ready to edit and export.
#' @export
prisma_checklist <- function(type = c("main", "abstract", "all")) {
  type <- match.arg(type)
  main <- .prisma_main_items()
  abstract <- .prisma_abstract_items()
  x <- switch(type, main = main, abstract = abstract, all = rbind(main, abstract))
  x$entry_id <- paste(x$checklist, x$item_id, sep = ":")
  x$status <- "not_started"
  x$location <- ""
  x$evidence_note <- ""
  x$reviewer <- ""
  x
}

.prisma_main_items <- function() {
  ids <- c("1","2","3","4","5","6","7","8","9","10a","10b","11","12",
           paste0("13", letters[1:6]),"14","15","16a","16b","17","18","19",
           paste0("20",letters[1:4]),"21","22",paste0("23",letters[1:4]),
           paste0("24",letters[1:3]),"25","26","27")
  sections <- c("Title","Abstract","Introduction","Introduction",rep("Methods",17),
                rep("Results",11),rep("Discussion",4),rep("Other information",6))
  topics <- c("Title","Abstract","Rationale","Objectives","Eligibility criteria",
              "Information sources","Search strategy","Selection process","Data collection process",
              "Data items","Data items","Risk of bias assessment","Effect measures",
              rep("Synthesis methods",6),"Reporting bias assessment","Certainty assessment",
              "Study selection","Study selection","Study characteristics","Risk of bias in studies",
              "Results of individual studies",rep("Results of syntheses",4),"Reporting biases",
              "Certainty of evidence",rep("Discussion",4),rep("Registration and protocol",3),
              "Support","Competing interests","Availability of data, code and other materials")
  text <- c(
    "Identify the report as a systematic review.",
    "See the PRISMA 2020 for Abstracts checklist.",
    "Describe the rationale for the review in the context of existing knowledge.",
    "Provide an explicit statement of the objective(s) or question(s) the review addresses.",
    "Specify the inclusion and exclusion criteria for the review and how studies were grouped for the syntheses.",
    "Specify all databases, registers, websites, organisations, reference lists and other sources searched or consulted to identify studies. Specify the date when each source was last searched or consulted.",
    "Present the full search strategies for all databases, registers and websites, including any filters and limits used.",
    "Specify the methods used to decide whether a study met the inclusion criteria, including reviewer counts, independence, and automation tools where applicable.",
    "Specify the methods used to collect data, including reviewer counts, independence, contact with investigators, and automation tools where applicable.",
    "List and define all outcomes sought, and explain how compatible results were selected when not all were collected.",
    "List and define all other variables sought and describe assumptions made about missing or unclear information.",
    "Specify methods used to assess risk of bias, including tools, reviewer counts, independence, and automation tools where applicable.",
    "Specify the effect measure(s) used for each outcome.",
    "Describe how studies were judged eligible for each synthesis.",
    "Describe methods used to prepare data for presentation or synthesis.",
    "Describe methods used to tabulate or visually display results.",
    "Describe synthesis methods and rationale; include model, heterogeneity methods, and software for meta-analysis.",
    "Describe methods used to explore possible causes of heterogeneity.",
    "Describe sensitivity analyses used to assess robustness.",
    "Describe methods used to assess risk of bias due to missing results.",
    "Describe methods used to assess certainty or confidence in the body of evidence.",
    "Describe results of the search and selection process, ideally using a flow diagram.",
    "Cite studies that might appear eligible but were excluded, and explain why.",
    "Cite each included study and present its characteristics.",
    "Present risk-of-bias assessments for each included study.",
    "Present results for each study and outcome, including summary statistics and effect estimates where applicable.",
    "Summarise characteristics and risk of bias among studies contributing to each synthesis.",
    "Present results of all statistical syntheses, including estimates, precision, heterogeneity and direction where applicable.",
    "Present results of investigations of possible causes of heterogeneity.",
    "Present results of sensitivity analyses.",
    "Present assessments of risk of bias due to missing results for each synthesis assessed.",
    "Present assessments of certainty or confidence in the body of evidence for each outcome assessed.",
    "Provide a general interpretation of the results in the context of other evidence.",
    "Discuss limitations of the evidence included in the review.",
    "Discuss limitations of the review processes and their potential impact.",
    "Discuss implications for practice, policy and future research.",
    "Provide registration information or state that the review was not registered.",
    "Indicate where the protocol can be accessed or state that one was not prepared.",
    "Describe and explain amendments to registration or protocol information.",
    "Describe sources of support and the role of funders or sponsors.",
    "Declare competing interests of review authors.",
    "Report which data, code and other materials are publicly available and where they can be found."
  )
  data.frame(checklist = "PRISMA 2020", item_id = ids, section = sections,
             topic = topics, reporting_prompt = text, stringsAsFactors = FALSE)
}

.prisma_abstract_items <- function() {
  ids <- as.character(1:12)
  topic <- c("Title","Objectives","Eligibility criteria","Information sources","Risk of bias",
             "Synthesis of results","Included studies","Synthesis of results","Limitations of evidence",
             "Interpretation","Funding","Registration")
  text <- c(
    "Identify the report as a systematic review.",
    "Provide an explicit statement of the main objective(s) or question(s).",
    "Specify the inclusion and exclusion criteria.",
    "Specify information sources and the date each was last searched.",
    "Specify methods used to assess risk of bias in included studies.",
    "Specify methods used to present and synthesise results.",
    "Give the number of included studies and summarise relevant characteristics.",
    "Present main results; include numbers of studies and participants where relevant, estimates and precision for meta-analysis, and direction of effects when comparing groups.",
    "Summarise limitations of the included evidence.",
    "Provide a general interpretation and important implications.",
    "Specify the primary source of funding for the review.",
    "Provide register name and registration number, if applicable."
  )
  data.frame(checklist = "PRISMA 2020 for Abstracts", item_id = ids,
             section = c("Title","Background",rep("Methods",4),"Results","Results",
                         "Discussion","Discussion","Other", "Other"),
             topic = topic, reporting_prompt = text, stringsAsFactors = FALSE)
}

#' Update a checklist entry
#'
#' @param checklist Checklist data.frame returned by [prisma_checklist()].
#' @param item_id Item identifier, such as "8", "13d", or abstract item "4".
#' @param status One of not_started, in_progress, reported, or not_applicable.
#' @param location Manuscript section, page, table, figure, or supplement.
#' @param evidence_note Brief note explaining the reported content or N/A rationale.
#' @param reviewer Optional reviewer/editor initials.
#' @return Updated checklist data.frame.
#' @export
prisma_checklist_mark <- function(checklist, item_id, status,
                                  location = "", evidence_note = "", reviewer = "") {
  status <- match.arg(status, c("not_started", "in_progress", "reported", "not_applicable"))
  .assert_checklist(checklist)
  idx <- which(checklist$entry_id == item_id)
  if (!length(idx)) idx <- which(checklist$item_id == item_id)
  if (length(idx) != 1L) stop("Use an item_id that matches one row, or the qualified entry_id shown in the checklist.", call. = FALSE)
  checklist$status[idx] <- status
  checklist$location[idx] <- as.character(location)[1]
  checklist$evidence_note[idx] <- as.character(evidence_note)[1]
  checklist$reviewer[idx] <- as.character(reviewer)[1]
  checklist
}

#' Validate checklist structure and completion
#'
#' @param checklist Checklist data.frame.
#' @param require_complete If TRUE, every item must be reported or have a documented N/A rationale.
#' @return A list with valid, errors, and pending item identifiers.
#' @export
prisma_checklist_validate <- function(checklist, require_complete = FALSE) {
  errors <- character()
  required <- c("checklist","item_id","entry_id","section","topic","reporting_prompt","status","location","evidence_note","reviewer")
  if (!is.data.frame(checklist) || !all(required %in% names(checklist))) {
    return(list(valid = FALSE, errors = "Checklist is missing required columns.", pending = character()))
  }
  if (anyDuplicated(checklist$entry_id)) errors <- c(errors, "Duplicate qualified checklist item identifiers.")
  allowed <- c("not_started","in_progress","reported","not_applicable")
  if (any(!checklist$status %in% allowed)) errors <- c(errors, "Unknown status value.")
  reported_without_location <- !is.na(checklist$status) & checklist$status == "reported" &
    (is.na(checklist$location) | !nzchar(trimws(checklist$location)))
  if (any(reported_without_location)) errors <- c(errors, paste("Manuscript location missing for:", paste(checklist$item_id[reported_without_location], collapse = ", ")))
  na_without_reason <- !is.na(checklist$status) & checklist$status == "not_applicable" &
    (is.na(checklist$evidence_note) | !nzchar(trimws(checklist$evidence_note)))
  if (any(na_without_reason)) errors <- c(errors, paste("N/A rationale missing for:", paste(checklist$item_id[na_without_reason], collapse = ", ")))
  pending <- checklist$item_id[checklist$status %in% c("not_started","in_progress")]
  if (require_complete && length(pending)) errors <- c(errors, paste("Unresolved items:", paste(pending, collapse = ", ")))
  list(valid = !length(errors), errors = errors, pending = pending)
}

#' Export checklist as CSV or Markdown
#'
#' @param checklist Checklist data.frame.
#' @param file Output path.
#' @param format csv or markdown.
#' @return Invisibly returns file path.
#' @export
prisma_checklist_export <- function(checklist, file, format = c("csv", "markdown")) {
  format <- match.arg(format)
  .assert_checklist(checklist)
  if (format == "csv") {
    utils::write.csv(checklist, file, row.names = FALSE, na = "")
  } else {
    rows <- paste0("| ", checklist$checklist, " | ", checklist$item_id, " | ",
                   gsub("\\|", "\\\\|", checklist$reporting_prompt), " | ", checklist$status,
                   " | ", checklist$location, " | ", checklist$evidence_note, " |")
    header <- c("| Checklist | Item | Reporting prompt | Status | Location | Evidence / N/A rationale |",
                "|---|---:|---|---|---|---|")
    writeLines(c(header, rows), file, useBytes = TRUE)
  }
  invisible(normalizePath(file, winslash = "/", mustWork = FALSE))
}

.assert_checklist <- function(x) {
  if (!is.data.frame(x) || !all(c("checklist","item_id","status","location","evidence_note") %in% names(x)))
    stop("Provide a checklist created by prisma_checklist().", call. = FALSE)
}
