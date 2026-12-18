# Bug 6: BIMO was worried after the danger was already gone (Magdy)

- **What happened:** we ran the feverish test (600 processes for 30 s, then we killed them). A minute later
  BIMO was **worried**: "processes will reach 500 in about N min", while the page showed 40 processes.
- **What we thought:** the brain was reading an old `history.csv`.
- **What it really was:** the brain draws one straight line through the last 30 minutes. The short spike to 640
  pulls the line up at the end, so the line still "goes up" even after the processes went back to 40.
  A straight line cannot tell "a spike that is over" from "a number that keeps growing".
- **The fix:** before getting worried, the brain checks that the line agrees with the **last minute** of real
  readings: the last-minute average must be within 25 % of the range (max - min) from the line.
  After a spike, "now" (40) is far below the line, so the brain says ok.
- **How we tested:** fake data in awk: a spike of 30 s then 3 min at normal -> `ok` (before: `worried`);
  a steady climb of +36 processes/min -> still `worried ... in about 7 min`.
