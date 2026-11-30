# Estonian Case-Law Citation Network

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.21598030.svg)](https://doi.org/10.5281/zenodo.21598030)
[![Licence: CC BY-SA 4.0](https://img.shields.io/badge/licence-CC%20BY--SA%204.0-blue.svg)](https://creativecommons.org/licenses/by-sa/4.0/)

Every citation made by an Estonian court, as a machine-readable graph.

Estonian courts publish their decisions, and the state publishes its legislation,
but nobody publishes the link between them. This dataset is that link: which
decision relies on which statutory provision, which decision cites which earlier
case, and which decisions apply EU law. It was extracted from the full text of
571,293 published decisions spanning 1993 to 2026.

It contains **no judgment text and no party names** — only identifiers, case
numbers, section numbers and dates.

| | |
|---|---|
| Decision → statutory provision | **5,147,543** edges (95.2% resolved to a specific act) |
| Decision → earlier case | **279,930** edges |
| Decision → EU instrument | **20,367** edges |
| Decisions (nodes) | **571,293** (571,046 with full text available) |
| Acts actually cited | **224** |
| Distinct provisions cited | **12,700** |
| Period covered | 21 October 1993 – 27 November 2026 |

## Why this exists

Empirical legal research on Estonia has had no citation graph to work with.
Riigi Teataja publishes decisions as documents; commercial legal databases build
citation indexes but keep them proprietary. Questions that are routine in other
jurisdictions — which provisions actually get litigated, how precedent
propagates between instances, whether a rule is settled or contested — have not
been answerable at scale here.

A few things the data shows immediately:

- **Case law concentrates hard.** 5.15 million citations resolve to just 224
  acts, and to 12,700 distinct provisions.
- **Procedure dominates substance.** The single most-cited provision is
  Tsiviilkohtumenetluse seadustik § 162 (allocation of costs), cited by 91,568
  decisions, ahead of Kriminaalmenetluse seadustik § 180 (costs on conviction)
  at 83,988 and Võlaõigusseadus § 113 (default interest) at 83,919.
- **Much of litigation is about money.** Five of the ten most-cited provisions
  concern procedural costs or default interest.
- **Drunk driving is the most-cited offence.** Karistusseadustik § 424
  (driving while intoxicated) is cited by 62,099 decisions, the most of any
  provision defining a crime.

## Files

| File | Rows | What it is |
|---|---|---|
| `data/rulings.csv.gz` | 571,293 | Decisions (nodes): court, instance, case type, date, authority score |
| `data/acts.csv.gz` | 224 | Cited legislation (nodes) |
| `data/ruling_law_citations.csv.gz` | 5,147,543 | Decision → provision (the main edge table) |
| `data/ruling_citations.csv.gz` | 279,930 | Decision → earlier case |
| `data/eu_citations.csv.gz` | 20,367 | Decision → EU instrument (CELEX) |

Full field descriptions are in `datapackage.json`
([Frictionless Data Package](https://specs.frictionlessdata.io/data-package/),
validates with `frictionless validate datapackage.json`).

Every identifier resolves to a public page:

- a decision → `https://lahend.ee/lahend/{ruling_id}-{case_no_slug}`
- an act → `https://www.riigiteataja.ee/akt/{act_id}`
- a provision → `https://lahend.ee/praktika/{act_id}/{paragraph}`
- an EU instrument → `https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:{celex}`

## Getting started

```python
import pandas as pd

cites = pd.read_csv("data/ruling_law_citations.csv.gz")
acts  = pd.read_csv("data/acts.csv.gz")

# The most-litigated provisions
top = (cites.dropna(subset=["act_id"])
            .groupby(["act_id", "paragraph"])["ruling_id"].nunique()
            .sort_values(ascending=False).head(20)
            .reset_index()
            .merge(acts[["act_id", "abbrevs"]], on="act_id"))
print(top)
```

```python
# Precedent in-degree: which cases the courts keep coming back to
prec = pd.read_csv("data/ruling_citations.csv.gz")
print(prec["cited_case_root"].value_counts().head(20))
```

## How it was built

Citations were extracted from decision full text by pattern matching, then
resolved against the consolidated legislation corpus:

1. **Provision references** (`TsMS § 162 lg 1`, `VÕS § 113 lõige 1`) are parsed
   into an act abbreviation, a section number and, where present, a subsection.
2. **Abbreviations are resolved** through a curated mapping of 321 abbreviation
   forms to Riigi Teataja act group ids. This is deliberately not taken from
   Riigi Teataja's own `lyhend` field, which is populated for only a few hundred
   of 117,000 acts and contains errors — in that field `KarS` points at a 1990s
   ministry funding decree rather than the Penal Code.
3. **Case references** are matched to a case root, the part of a case number
   shared by every instance hearing the same case.

## Limitations

Read these before drawing conclusions.

- **4.8% of provision citations are unresolved** (`act_id` is null). These are
  abbreviations with no curated mapping, mostly rare or repealed instruments.
  The abbreviation as written is retained in `act_abbrev_as_cited` so they can
  still be analysed or resolved by others.
- **Only decisions with available full text could be mined.** 571,046 of
  571,293 decisions have text (up from 353,812 in version 1.0.0); the rest
  appear as nodes with no outgoing edges. Riigi Teataja publishes far fewer
  decisions for early years, so **citation counts are not comparable across
  decades** without normalising by the number of decisions in each year.
- **Cited case roots are not resolved to decision ids.** A case root may match
  several decisions (one per instance) or none in this corpus.
- **A citation is not an endorsement.** The extraction records that a decision
  referred to a provision, not whether it applied, distinguished or rejected it.
- **The corpus is what Riigi Teataja publishes.** Decisions withheld from
  publication are absent, and Estonian courts do not publish everything.

## Licence and attribution

Released under
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
The underlying decisions and legislation are public documents of the Republic of
Estonia; the citation extraction, resolution and structuring are the work of
Nimistu MTÜ.

## Changelog

- **1.1.0** (2026-11-30) - re-extracted once the corpus held full text for
  almost every decision: statute citations 3.05M -> 5.15M,
  decisions with text 353,812 -> 571,046, period extended to 27 November 2026.
- **1.0.0** (2026-07-26) - first release.

## Citation

Archived on Zenodo with a DOI. The concept DOI below always resolves to the
newest version; cite the version DOI if you need to pin an exact release.

| | |
|---|---|
| Concept DOI (all versions) | [10.5281/zenodo.21598030](https://doi.org/10.5281/zenodo.21598030) |
| Version 1.1.0 | [10.5281/zenodo.24683023](https://doi.org/10.5281/zenodo.24683023) |
| Version 1.0.0 | [10.5281/zenodo.21598031](https://doi.org/10.5281/zenodo.21598031) |

> Nimistu MTÜ (2026). *Estonian Case-Law Citation Network* (Version 1.1.0)
> [Data set]. Zenodo. https://doi.org/10.5281/zenodo.21598030

BibTeX:

```bibtex
@dataset{nimistu_2026_case_law_citations,
  author    = {{Nimistu MTÜ}},
  title     = {Estonian Case-Law Citation Network},
  year      = {2026},
  publisher = {Zenodo},
  version   = {1.1.0},
  doi       = {10.5281/zenodo.21598030},
  url       = {https://doi.org/10.5281/zenodo.21598030}
}
```

## About

Built and maintained by [Nimistu MTÜ](https://nimistu.ee), a non-profit that
publishes Estonian public data. The corpus behind this dataset is searchable for
free, in full text, at [lahend.ee](https://lahend.ee) — including
[case law by provision](https://lahend.ee/praktika) and
[consolidated legislation](https://lahend.ee/seadused).

Corrections and questions: info@nimistu.ee
