\name{prisma2020R}
\alias{prisma2020R}
\alias{prisma_checklist}
\alias{prisma_checklist_mark}
\alias{prisma_checklist_validate}
\alias{prisma_checklist_export}
\alias{prisma_search_template}
\alias{prisma_screening_template}
\alias{prisma_screening_validate}
\alias{prisma_adjudication_template}
\alias{prisma_flow}
\alias{prisma_flow_validate}
\alias{prisma_flow_mermaid}
\alias{prisma_flow_export}
\alias{prisma_report}
\title{Tools for documenting PRISMA 2020 reporting}
\description{
Creates editable PRISMA 2020 and PRISMA 2020 for Abstracts checklists,
templates for search and reviewer-level screening records, validated study
selection counts, and Mermaid flow diagrams. The package supports reporting
and traceability. It does not certify methodological quality or replace
reviewer decisions.
}
\usage{
prisma_checklist(type = c("main", "abstract", "all"))

prisma_checklist_mark(checklist, item_id, status, location = "",
  evidence_note = "", reviewer = "")

prisma_checklist_validate(checklist, require_complete = FALSE)

prisma_checklist_export(checklist, file, format = c("csv", "markdown"))

prisma_search_template(n = 1L)

prisma_screening_template(record_ids = character(),
  reviewers = c("reviewer_1", "reviewer_2"))

prisma_screening_validate(decisions, require_complete = FALSE,
  require_dual = TRUE)

prisma_adjudication_template(decisions, only_disagreements = TRUE)

prisma_flow(databases = 0L, registers = 0L, other_sources = 0L,
  duplicates = 0L, removed_by_automation = 0L, other_removed = 0L,
  records_screened = NULL, records_excluded = 0L, reports_sought = NULL,
  reports_not_retrieved = 0L, reports_assessed = NULL,
  full_text_exclusions = data.frame(reason = character(), n = integer()),
  reports_included = NULL, studies_included = NULL)

prisma_flow_validate(flow)

prisma_flow_mermaid(flow, title = "PRISMA 2020 flow of studies")

prisma_flow_export(flow, file,
  title = "PRISMA 2020 flow of studies")

prisma_report(checklist, flow = NULL)
}
\arguments{
  \item{type}{Checklist selection: main, abstract, or both.}
  \item{checklist}{A checklist data frame returned by \code{prisma_checklist()}.}
  \item{item_id}{Checklist item number or qualified entry identifier.}
  \item{status}{One of not_started, in_progress, reported, or not_applicable.}
  \item{location}{Manuscript section, page, table, figure, or supplement.}
  \item{evidence_note}{Evidence note or rationale for a not-applicable item.}
  \item{reviewer}{Optional reviewer or editor identifier.}
  \item{require_complete}{Whether blank or in-progress entries invalidate validation.}
  \item{file}{Output file path.}
  \item{format}{Checklist export format.}
  \item{n}{Number of blank search-log rows.}
  \item{record_ids}{Stable record identifiers for the screening template.}
  \item{reviewers}{Reviewer identifiers used to expand screening rows.}
  \item{decisions}{Screening data frame returned by \code{prisma_screening_template()} and completed by reviewers.}
  \item{require_dual}{Whether each completed record-stage must have at least two reviewers.}
  \item{only_disagreements}{Whether the adjudication template should contain only conflicting decisions.}
  \item{databases}{Records identified through bibliographic databases.}
  \item{registers}{Records identified through study registers.}
  \item{other_sources}{Records identified through other sources.}
  \item{duplicates}{Duplicate records removed before screening.}
  \item{removed_by_automation}{Records removed by automation before screening.}
  \item{other_removed}{Other records removed before screening.}
  \item{records_screened}{Records screened by title or title and abstract.}
  \item{records_excluded}{Records excluded during screening.}
  \item{reports_sought}{Reports sought for retrieval.}
  \item{reports_not_retrieved}{Reports that could not be retrieved.}
  \item{reports_assessed}{Reports assessed for eligibility.}
  \item{full_text_exclusions}{Data frame with columns \code{reason} and \code{n} for full-text exclusions.}
  \item{reports_included}{Reports included in the review.}
  \item{studies_included}{Studies included in the review.}
  \item{flow}{Object returned by \code{prisma_flow()}.}
  \item{title}{Title to place in the generated flow diagram.}
}
\value{
Checklist and template functions return data frames. Validation functions
return a list containing a logical \code{valid} field and diagnostic details.
\code{prisma_flow()} returns a validated \code{prisma_flow} object.
Export functions write files and invisibly return their paths.
\code{prisma_flow_mermaid()} returns Mermaid source text.
\code{prisma_report()} returns a readiness summary.
}
\details{
The main checklist contains the PRISMA 2020 items and subitems. The abstract
checklist contains 12 items. Their reporting prompts are adapted from official
PRISMA resources; attribution and license information are also installed in
\code{PRISMA-CHECKLIST-ATTRIBUTION.md}.

Flow counts for records, reports, and studies are kept distinct. One study can
have multiple reports. Arithmetic validation cannot establish that entered
counts reflect the actual search and screening history.
}
\references{
Page MJ, McKenzie JE, Bossuyt PM, et al. The PRISMA 2020 statement: an updated
guideline for reporting systematic reviews. BMJ. 2021;372:n71.
doi:10.1136/bmj.n71.
}
\seealso{
\url{https://www.prisma-statement.org/prisma-2020}
}
