# Banded dotterel molt study

## Age class and late reproductive activity predict delayed post-breeding ornamental molt in Banded Dotterels (*Anarhynchus bicinctus*)

Luke Eberhart-Hertel, Bashar Jarayseh, Ailsa McGilvary-Howard, Ted Howard,
Tony Habraken, Colin F. J. O'Donnell, Emma M. Williams, and Bart Kempenaers

This repository contains the commented analysis, data and saved models prepared
for the initial submission of an *Ornithology* manuscript. The manuscript has not
been accepted or published. Repeated photographs of marked banded dotterels
allow us to estimate baseline ornament expression and post-breeding molt midpoint
together. We compare sex, age class and migratory status, then assess
breeding–molt associations among and within confidently after-first-year (AFY)
birds. In this study, adult includes both first-year and AFY birds.

For correspondence, contact Luke Eberhart-Hertel: `luke.eberhart@gmail.com`.

For the planned, version-specific archival citation and the steps for future
releases, see [CITATION.cff](CITATION.cff) and
[ZENODO_ARCHIVING.md](ZENODO_ARCHIVING.md). A Zenodo DOI should be cited only
after the release has been archived and its DOI resolves.

## Start here

- **[Read the rendered analysis online](https://leberhartphillips.github.io/bdot_moult/?v=2026-12-11)**:
  open the complete analysis, figures, equations and R code in your browser.
- [Commented analysis script](banded_dotterel_moult.qmd): Quarto source with the
  equations, their R implementations, sample definitions, results and diagnostics.
- [Download the rendered HTML](banded_dotterel_moult.html): download this self-contained HTML
  file and open it in a browser. GitHub's file viewer does not display the full
  rendered document.

The HTML includes code folding and a Code menu for viewing the source. Rendering
uses the saved state-specific models in `out/common_calendar_2026-11-27/models/`
and the current AFY breeding models in `out/pooled_afy_2026-12-09/models/`;
**it does not refit any model**. Model-fitting calls are shown in blocks marked
`eval=FALSE` for optional refitting.

### Updating the online analysis

GitHub Pages publishes the committed HTML whenever it or the publishing workflow
changes on `main`. After editing the QMD, render it locally and commit both the QMD
and HTML. The publishing workflow copies the HTML to the website; it does not run
R or refit models.

GitHub Pages may cache the previous version for up to 10 minutes. When publishing
a new render, update the date in the online link above so readers reach the new
page immediately.

For initial setup, choose **GitHub Actions** under **Settings → Pages → Build and
deployment → Source**. Once this change is merged into `main`, the workflow
publishes the site. If Pages is enabled after merging, run **Publish rendered
analysis → Run workflow** from the repository's Actions tab. This follows
[GitHub's Pages workflow setup](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages).

## Manuscript outputs

### Submission figure artwork

The four PNGs below are the figure files selected for the current manuscript
draft being circulated to co-authors. They are included at these exact paths
in the proposed release archive. Recheck them after co-author review, before
the initial submission release. The files under `figs/` are analytical
components or regenerated exports; use the four files below when identifying
the manuscript figures.

| Manuscript figure | Archived file |
| --- | --- |
| Figure 1 | [`doc/ornithology_2026-12-09/fig1.png`](doc/ornithology_2026-12-09/fig1.png) |
| Figure 2 | [`doc/ornithology_2026-12-09/fig2.png`](doc/ornithology_2026-12-09/fig2.png) |
| Figure 3 | [`doc/ornithology_2026-12-09/fig3.png`](doc/ornithology_2026-12-09/fig3.png) |
| Figure 4 | [`doc/ornithology_2026-12-09/Figure4_afy_components_1200dpi.png`](doc/ornithology_2026-12-09/Figure4_afy_components_1200dpi.png) |

Figure 4 uses the x-axis title “Post-breeding molt delay per one-day
breeding-date delay (days).”

| Output | Contents |
| --- | --- |
| Table 1 | Sex, age-class, migratory-status, season and repeatability results |
| Table 2 and Figure 4 | Among- and within-individual breeding–molt associations for three breeding-date measures |
| Table S1 and Figure S3 | Absolute-date AFY associations with and without season adjustment |
| Archive | Exploratory sex interactions, excluded from the current manuscript |
| Figures 1–3 | Scoring examples, nonlinear trajectory schematic and state-specific trajectories |
| Figure S1 | Six panels of raw observations by sex and season, ordered and colour-coded by migratory status |
| Figure S2 | Exploratory comparison of five sibling pairs with alternative pairings |
| Diagnostic only | Approximate power to detect a resident–migrant midpoint difference; omitted from the manuscript |
| Supporting summaries | Observer agreement, breeding-date ranges, recorded attempts, first-year breeding records, Fisher's exact tests and final local plumage scores |

The main AFY analysis uses **47 birds across 86 bird-seasons and 1,045 scored
observations**. Twenty-eight birds contributed repeated AFY seasons. Each breeding
date is fitted separately. Means and deviations are calculated once per retained
bird-season, after restricting the sample to confidently AFY observations. The
main models use absolute breeding dates and include season as a categorical fixed effect on midpoint (Model B). The sensitivity models omit that fixed season effect (Model C). Each breeding measure is centered on its pooled absolute date across the 86 retained bird-seasons; the same reference is used in every season. Means and deviations use one record per retained AFY bird-season. All models use the same photographic calendar scale across seasons. The models estimate a shared within-individual slope, rather than individual plasticity
slopes. No covariate effects on the shared transition-steepness parameter are tested.

## Render from a fresh clone

1. Clone or download the repository and keep its directory structure intact. Run R
   from the repository root.
2. Install R and the Quarto command-line tool. Install the R packages listed in the
   setup section of `banded_dotterel_moult.qmd`; the setup checks for missing
   packages. Figure 4 uses the bundled **Lato Regular** font and the font-rendering
   packages listed in that setup section.
3. Run:

   ```bash
   quarto render banded_dotterel_moult.qmd --to html
   ```

The supplied data and fitted models are read during rendering. Tables and plots
are regenerated, and derived CSV and figure files are written to `out/` and
`figs/`. These generated files are not all tracked. The HTML embeds its images,
styles, scripts and mathematical notation so it can be read without the source
folders or an internet connection.

A working `cmdstanr` and CmdStan installation is required only for refitting.
The saved fits listed in the document's sampler audit use four chains of 10,000
iterations, with 5,000 warmup iterations per chain and the `cmdstanr` backend. The document checks these settings
against the saved fits and reports diagnostics and the render environment.

## Data, models and helper scripts

Rendering and refitting start from the supplied analysis-ready `.rds` data.
Submission DOCX files and historical preparation files are excluded. The
November last-breeding reference fit and exploratory interaction fits are kept
as an audit trail, but they do not supply the current AFY breeding-date results.

- `data/*.rds`: analysis-ready photographic, bird-season and nest data.
- `data/Scoring - test.xlsx`: original observer-agreement worksheet.
- The three `Kaikoura_Dotterel_*.xlsx` workbooks listed in the document: nest-visit
  inputs used to count recorded breeding attempts.
- `R/scoring_validation_correlations.R`: parsing and observer-agreement calculations.
- `assets/fonts/`: Lato Regular, Lato Italic and their SIL Open Font License,
  included so figure typography does not depend on locally installed fonts. Source: [Google Fonts](https://github.com/google/fonts/tree/main/ofl/lato).
- `R/common_calendar_models.R`: shared photographic calendar reference, priors and archived date definitions.
- `R/pooled_afy_breeding.R`: current AFY sample and pooled absolute-date decomposition.
- `R/distinct_scored_observations.R`: the distinct scored observations shared by Figures 1b and S1.
- `scripts/refit_common_calendar_models.R`: fit eleven model structures directly
  from the supplied data, including exploratory interactions, with the shared
  photographic calendar scale and absolute breeding dates. Pass a new output
  directory as its sole argument. It runs sequential models with four parallel
  chains each and preserves the supplied reference fits.
- `scripts/refit_afy_pooled_centering.R`: refit the six current AFY models from
  absolute dates, preserving the November fits. It verifies and skips completed
  files; pass an optional new output directory for an independent refit.
- `scripts/export_figure_s1_panels_2026-11-20.R`: regeneration of the six Figure S1
  PNGs and combined PDF.
- `figs/Figure_S1_distinct_observations_2026-11-28/`: the six PNG panels displayed in Figure S1.
  The export script regenerates these panels and their combined PDF from the data.

The state-specific models and archived interactions are in `out/common_calendar_2026-11-27/models/`. The six current AFY breeding models are in `out/pooled_afy_2026-12-09/models/`. AFY rows below refer to the pooled directory except the archived interaction rows:

| File | Model |
| --- | --- |
| `sex.rds` | Sex and season |
| `age.rds` | Sex, age class and season |
| `migration.rds` | Sex, migratory status and season |
| `afy_first.rds` | Pooled-centered first observed breeding date, with season adjustment |
| `afy_nest.rds` | Pooled-centered last nest date, with season adjustment |
| `afy_last.rds` | Pooled-centered last observed breeding date, with season adjustment |
| `afy_last.rds` in `out/common_calendar_2026-11-27/models/` | November reference fit for the archived AFY sex interaction |
| `afy_sex_interaction.rds` | Archived AFY sex-by-mean and sex-by-deviation interactions |
| `migration_interaction.rds` | Archived sex-by-migratory-status interaction |
| `afy_first_no_season.rds` | First-date sensitivity without season adjustment |
| `afy_nest_no_season.rds` | Last-nest sensitivity without season adjustment |
| `afy_last_no_season.rds` | Last-date sensitivity without season adjustment |

The current six AFY fits use pooled absolute breeding dates. They retain the same
1,045 observations, 47 birds and 86 bird-seasons as the November AFY fits. They
were refitted because moving the predictor reference also changes where the
midpoint-intercept prior applies. Earlier fits remain locally; only the
last-breeding reference needed for the archived interaction is published here.
The pooled references and annual breeding-date means are recorded in
`out/pooled_afy_2026-12-09/centering_audit.csv`.

Each saved model contains `fitted_model` (a `brmsfit`) and its analysis `data`.
AFY models also retain the predictor, photograph-date scaling reference and
midpoint-to-days conversion. See the document's reproducibility section for the
complete input manifest, fitting calls, seeds and guidance for applying the
approach to another system.

## Figure exports

The common calendar-date inverses are used in Figures 1 and 3, with Figure 3 predictions referring to 2021–2022. Figure 1b, Figure 2 and Figure 3 exports are stored in `figs/common_calendar_2026-11-27/`; pooled AFY Figure 4 and Figure S3 exports are stored in `figs/pooled_afy_2026-12-09/`. Figures 1b and S1 plot the same 1,646 distinct scored observations used in the sex-specific model, from 100 birds across 204 bird-seasons. The 2,285 raw records remain unchanged. Records sharing bird, date, score, sex and season contribute one plotted observation, while different scores on the same date remain separate.

Figure 2 uses the current sex-model midpoint and steepness medians, with its
original hypothetical baseline. The manuscript's Figure 3 artwork adds panel
letters and rufous-band schematics to the model-derived plot regenerated here.
Figure S1 has consistent panel widths and both legends. Use the pooled AFY
Figure 4 and Figure S3 paths above for the current breeding-date results.

## AI use

AI tools assisted with R code, model implementation, documentation and parts of
the writing. The author retained responsibility for the analytical decisions,
interpretation and final wording. The full disclosure is included in the analysis
companion and manuscript.
