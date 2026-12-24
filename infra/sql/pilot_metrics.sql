-- Aggregate-only pilot metrics for RepairQuote.
-- No customer, shop, phone, or email fields are selected.
--
-- Run as a read-only reporting/operator role (not the API runtime role) with:
--   psql "$DATABASE_URL" \
--     -v pilot_start='2026-12-22 00:00:00+05:45' \
--     -v pilot_end='2027-01-19 00:00:00+05:45' \
--     -f infra/sql/pilot_metrics.sql
--
-- The window is [pilot_start, pilot_end) over repair_requests.submitted_at.

\set ON_ERROR_STOP on

\if :{?pilot_start}
\else
  \echo 'pilot_start is required (example: 2026-12-22 00:00:00+05:45)'
  \quit
\endif
\if :{?pilot_end}
\else
  \echo 'pilot_end is required (example: 2027-01-19 00:00:00+05:45)'
  \quit
\endif

\echo 'Pilot window summary'
WITH params AS (
    SELECT :'pilot_start'::timestamptz AS start_at,
           :'pilot_end'::timestamptz AS end_at
),
window_requests AS (
    SELECT r.id, r.status, r.submitted_at
    FROM repair_requests AS r
    CROSS JOIN params AS p
    WHERE r.submitted_at >= p.start_at
      AND r.submitted_at < p.end_at
),
eligible AS (
    SELECT * FROM window_requests WHERE status <> 'cancelled'
),
quoted AS (
    SELECT e.id, min(q.created_at) AS first_quote_at
    FROM eligible AS e
    JOIN quotes AS q ON q.repair_request_id = e.id
    GROUP BY e.id
),
accepted AS (
    SELECT e.id
    FROM eligible AS e
    JOIN quotes AS q
      ON q.repair_request_id = e.id
     AND q.status = 'accepted'
),
timings AS (
    SELECT extract(epoch FROM (q.first_quote_at - e.submitted_at)) / 3600.0 AS hours_to_first_quote
    FROM quoted AS q
    JOIN eligible AS e ON e.id = q.id
)
SELECT
    (SELECT count(*) FROM window_requests) AS submitted_requests,
    (SELECT count(*) FROM eligible) AS eligible_requests,
    (SELECT count(*) FROM quoted) AS requests_with_quote,
    round(
        (SELECT count(*) FROM quoted)::numeric
        / NULLIF((SELECT count(*) FROM eligible)::numeric, 0),
        4
    ) AS response_rate,
    round(
        (SELECT count(*) FROM timings WHERE hours_to_first_quote <= 24)::numeric
        / NULLIF((SELECT count(*) FROM eligible)::numeric, 0),
        4
    ) AS quote_within_24h_rate,
    (SELECT count(*) FROM accepted) AS accepted_requests,
    round(
        (SELECT count(*) FROM accepted)::numeric
        / NULLIF((SELECT count(*) FROM quoted)::numeric, 0),
        4
    ) AS acceptance_rate_among_quoted,
    round(
        (SELECT count(*) FROM accepted)::numeric
        / NULLIF((SELECT count(*) FROM eligible)::numeric, 0),
        4
    ) AS acceptance_rate_among_eligible,
    round(percentile_cont(0.5) WITHIN GROUP (ORDER BY hours_to_first_quote)::numeric, 2)
        AS median_hours_to_first_quote,
    round(percentile_cont(0.9) WITHIN GROUP (ORDER BY hours_to_first_quote)::numeric, 2)
        AS p90_hours_to_first_quote
FROM timings;

\echo 'Revisions in the pilot window'
WITH params AS (
    SELECT :'pilot_start'::timestamptz AS start_at,
           :'pilot_end'::timestamptz AS end_at
),
eligible AS (
    SELECT r.id
    FROM repair_requests AS r
    CROSS JOIN params AS p
    WHERE r.submitted_at >= p.start_at
      AND r.submitted_at < p.end_at
      AND r.status <> 'cancelled'
),
accepted AS (
    SELECT e.id
    FROM eligible AS e
    JOIN quotes AS q
      ON q.repair_request_id = e.id
     AND q.status = 'accepted'
),
revision_rows AS (
    SELECT q.id, q.repair_request_id, q.revision_no, q.status
    FROM quotes AS q
    JOIN eligible AS e ON e.id = q.repair_request_id
    WHERE q.revision_no > 1
),
accepted_revision_rows AS (
    SELECT q.id, q.repair_request_id, q.revision_no, q.status
    FROM quotes AS q
    JOIN accepted AS a ON a.id = q.repair_request_id
    WHERE q.revision_no > 1
)
SELECT
    (SELECT count(*) FROM revision_rows) AS revision_estimates_submitted,
    (SELECT count(DISTINCT repair_request_id) FROM revision_rows) AS requests_with_revision,
    (SELECT count(*) FROM accepted) AS accepted_requests,
    (SELECT count(DISTINCT repair_request_id) FROM accepted_revision_rows) AS accepted_requests_with_revision,
    (SELECT count(*) FROM accepted_revision_rows) AS revisions_on_accepted_requests
FROM accepted;
