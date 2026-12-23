# Requirement-level traceability: Baseline 3 R2 and Baseline 4 R1

The app now has a **Trace** tab and a strict, version-aware record format. This implementation does **not** claim any unverified requirement to be verified. `assets/data/traceability.json` is intentionally empty until actual clause-level source evidence is available.

## Official source editions
- Baseline 3 R2 SUBSET-026 v3.6.0: https://www.era.europa.eu/era-folder/archived-set-specifications-3-etcs-b3-r2-gsm-r-b1
- Baseline 4 R1 SUBSET-026 v4.0.0: https://www.era.europa.eu/era-folder/1-ccs-tsi-appendix-mandatory-specifications-etcs-b4-r1-rmr-gsm-r-b1-mr1-frmcs-b0-ato-b1

## Record contract
Each record must include `baseline`, `subset`, `version`, `requirement_id`, `clause`, `title`, `summary`, `source_url`, `review_evidence`, `verification_status: verified`. Optional `cross_baseline_id` and `comparison_status` record a reviewed crosswalk. The same numeric requirement identifier does not by itself establish equivalence across editions.

The validator checks required fields, unique keys, ERA source URL, edition consistency and verification label. It **cannot** independently establish that the clause text and summary are correct; that needs a human technical review against the actual official document and relevant change requests. Do not mark a record verified without evidence.

## Import workflow
1. Obtain the official ERA SUBSET-026 edition, check permitted use.
2. Extract each clause/requirement with exact identifier and version.
3. Write a concise original summary; capture source and review evidence.
4. Review applicability and baseline crosswalk separately.
5. Add JSON objects to `assets/data/traceability.json` and run `python tools/validate_traceability.py assets/data/traceability.json`.
6. Commit and build APK with GitHub Actions. The app shows verified records for the selected baseline in **Trace**.

**Current verified requirement-level records: 0.** Document edition mappings are verified; requirement-level records are pending source review.
