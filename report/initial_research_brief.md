# Gotham Loops × Apophenia — New Statistical Methodology Research Project

## Background

I am an applied statistician and R package developer. I am developing a research program called Gotham Loops, motivated by the general problem of maximizing heterogeneity or novelty while preserving a salient structural relationship.

The original motivation arose from a practical problem in my life: introducing novelty into everyday walking routes while retaining familiarity with the surrounding environment. I subsequently explored the idea through mathematical reasoning, a physical probability game, a computational game, and statistical methodology research.

My first manuscript, **“Directional Geometry and Stochastic Dynamics of an Intraclass Correlation Frontier,”** has now been submitted to Metrika and is at the Technical Check stage.

The manuscript establishes exact directional geometry and sequential dynamics for grouped data subject to a fixed balanced one-way ANOVA sample ICC constraint.

### Manuscript 1 checkpoint

- Repository: [https://github.com/mightymetrika/gothamloops.stats](https://github.com/mightymetrika/gothamloops.stats)
- Final submission commit: `70746c9`
- Archived computational source commit: `1c566a2`
- Research release tag: `manuscript-1-v1.0`
- Reproducibility archive: [https://doi.org/10.5281/zenodo.25159251](https://doi.org/10.5281/zenodo.25159251)
- R package version: `0.0.0.9000`
- All 285 package tests passed.
- R package check returned 0 errors, 0 warnings and 0 notes.
- All six archived numerical datasets were reproduced from a fresh source archive.
- Mathematical development through H12 is frozen for Manuscript 1.
- Stable CRAN publication is deferred until manuscript acceptance so that the implementation can remain aligned with the accepted mathematics.

Do not reopen or expand Manuscript 1 as part of this new research project.

## Apophenia

I previously developed another probability and statistics game called Apophenia as part of my randomplayables initiative.

Repository: [https://github.com/randomplayables/apophenia](https://github.com/randomplayables/apophenia)

The game draws upon graphical statistical inference, particularly the lineup and Rorschach protocols developed by Buja et al. (2009) and Wickham et al. (2010).

The existing game:

- Generates data using configurable mathematical functions.
- Presents a structured plot among plots generated through permutation.
- Allows configurable sample sizes, numbers of plots and noise progression.
- Increases difficulty following correct identification.
- Includes a Rorschach calibration phase.
- Includes a physical version using playing cards.
- Contains infrastructure for recording gameplay information for potential citizen science investigations.

I am attaching the source code. Examine the actual implementation rather than assuming its behavior solely from the README.

The original game was designed for human observers. I am now interested in applying related experimental principles to multimodal AI models.

## New scientific motivation

Consider situations in which individuals are represented by multivariate profiles.

Examples might include demographic, psychometric, behavioral, financial or other measurements relevant to a particular research application.

We may wish to obtain substantial heterogeneity among individuals while retaining the grouping structure that makes their profiles scientifically meaningful.

For example, we could have a sufficiently large sample to deliberately include diverse individuals within predefined groups rather than concentrating observations near their group means.

I recognize that greater heterogeneity does not automatically establish representativeness or generalizability. The initial mathematical objective concerns diversity under structural constraints. Population coverage and generalizability are potential later applications that require their own assumptions.

My idea is to define the preservation of grouping structure using an Apophenia-style visual inference experiment.

We generate grouped multivariate data and construct visual representations of the profiles. We then create appropriate null representations that disrupt the grouping structure while preserving other relevant properties of the data.

A human or AI observer is presented with a randomized lineup and asked to identify the structured representation among the null representations.

As we increase heterogeneity or introduce perturbations, we investigate the conditions under which the grouping structure remains statistically detectable.

Eventually, we would like to characterize the boundary at which detectability is no longer sufficient under a prespecified experimental criterion.

This is an extension of the general Gotham Loops philosophy, but not an extension of the mathematical scope of Manuscript 1.

## Two possible research contributions

### Contribution A: Apophenia as an AI evaluation framework

Investigate the ability of multimodal AI models to distinguish genuine statistical structure from patterns occurring through randomness.

Potential outcomes include:

- Detection probability under controlled alternatives.
- False declarations of structure in all-null experiments.
- Sensitivity to varying signal strength and noise.
- Confidence calibration.
- Robustness to sample size, visualization choices and dimensionality.
- Comparisons with conventional statistical procedures and theoretically optimal observers.

Distinguish genuine apophenia from forced guessing. All-null experiments should permit the observer to indicate that no convincing structure is present.

### Contribution B: Apophenia as a Gotham Loops structural criterion

Investigate the maximum attainable heterogeneity in multivariate grouped data subject to a statistical detectability constraint.

Potential mathematical questions concern:

- Definitions of heterogeneity and admissible perturbations.
- Appropriate null hypotheses and exchangeability conditions.
- Observer-specific detection probabilities.
- Existence, finiteness and geometry of detectability frontiers.
- Directional variation in the frontier.
- Statistical estimation of the frontier from noisy evaluations.
- Relationships between empirical AI detection and conventional mathematical measures of group separation.
- Possible sequential constrained data generation.

Do not assume that the detectability frontier is monotone, unique, finite or smooth. These are possible mathematical questions rather than established properties.

My initial preference is to develop the second contribution as the principal Gotham Loops research direction while recognizing that the first may deserve a separate manuscript.

## Preliminary mathematical formulation

Consider a dataset D containing multivariate profiles X and predefined group labels G.

Let H(D) be an appropriate measure of within-group heterogeneity.

Let q_M(D) denote the probability that an observer M correctly identifies the structured representation of D in a prespecified lineup experiment.

A preliminary optimization problem is:

Maximize H(D), subject to q_M(D) being at least a prespecified detectability threshold, with D belonging to a scientifically admissible data space.

Alternatively, define directional perturbations D(r,u), where r is perturbation magnitude and u is perturbation direction, and study the maximum admissible r.

These definitions are provisional. I would like to investigate whether they are mathematically useful rather than adopt them unquestioningly.

With m exchangeable panels under the null and one designated target, the chance probability of a correct forced-choice response is 1/m. Appropriate experimental replication can support statistical inference about detection performance.

However, failure to reject chance performance is not proof that the grouping structure is absent. We must distinguish insufficient evidence, practically inadequate detectability and evidence of equivalence to chance.

I would also like to distinguish:

1. Underlying mathematical structure.
2. Detectability by a theoretically optimal observer.
3. Detectability by a conventional statistical procedure.
4. Detectability by a particular AI model using a particular visualization and experimental protocol.

Ideally, the mathematical contribution should remain useful even as AI models improve.

## Initial research scope

I recommend beginning with a small, tractable problem involving:

- Two predefined groups.
- Two continuous variables.
- Synthetic data only.
- A known data-generating process.
- One controlled parameter governing heterogeneity.
- A mathematically defensible null mechanism.
- A fixed graphical representation.
- A conventional statistical or analytical benchmark.

Develop this canonical problem before considering high-dimensional profiles, mixed variable types, realistic population data, extensive AI benchmarking or sequential dynamics.

A useful initial investigation could involve normally distributed groups, controlled within-group covariance, and the relationship between heterogeneity and distinguishability.

I do not want to build a large application, conduct expensive API experiments or design a complete general-purpose framework before we have established that the mathematical and experimental ideas are sound.

## Preliminary literature

Please conduct a focused literature assessment, including but not limited to:

- Buja et al. (2009), Statistical inference for exploratory data analysis and model diagnostics. [https://doi.org/10.1098/rsta.2009.0120](https://doi.org/10.1098/rsta.2009.0120)
- Wickham et al. (2010), Graphical inference for Infovis. [https://doi.org/10.1109/TVCG.2010.161](https://doi.org/10.1109/TVCG.2010.161)
- Majumder et al. (2013), Validation of visual statistical inference, applied to linear models. [https://doi.org/10.1080/01621459.2013.808157](https://doi.org/10.1080/01621459.2013.808157)
- VanderPlas et al. (2021), Statistical significance calculations for scenarios in visual inference. [https://doi.org/10.1002/sta4.337](https://doi.org/10.1002/sta4.337)
- Li et al. (2024), A plot is worth a thousand tests: Assessing residual diagnostics with the lineup protocol. [https://doi.org/10.1080/10618600.2024.2344612](https://doi.org/10.1080/10618600.2024.2344612)
- Li et al., automated residual plot assessment with autovi. [https://doi.org/10.1111/anzs.70027](https://doi.org/10.1111/anzs.70027)
- Bendeck and Stasko, An empirical evaluation of the GPT-4 multimodal language model on visualization literacy tasks. [https://doi.org/10.1109/TVCG.2024.3456155](https://doi.org/10.1109/TVCG.2024.3456155)

Investigate relevant work on automated visual inference, observer-dependent statistical power, multivariate distinguishability, statistical decision theory and diversity under structural constraints.

Do not claim novelty without sufficient investigation. Distinguish what is established in the literature from what might constitute our contribution.

## How I work with AI

I use AI as an active research collaborator in mathematical exploration, computational implementation, critical assessment and manuscript development.

The motivating research concepts originate from my own interests and prior work. I direct the research questions, scope and development of the project.

I value AI assistance in exploring mathematics more fully, including identifying errors, counterexamples, possible theorems and alternative approaches.

Do not agree with a proposed mathematical claim simply because I suggest it. Challenge assumptions and distinguish intuition, conjecture, numerical evidence and proof.

I prefer to proceed through bounded research tasks with tangible checkpoints. We should avoid excessive planning, speculative architecture and unnecessary implementation.

For important mathematical results, I may obtain independent assessments from separate AI conversations. We should reconcile those assessments rather than treat agreement among models as proof.

Maintain a transparent record of substantive AI assistance suitable for eventual manuscript disclosure.

## Development workflow

My usual development environment is:

- Windows 11 x64
- Windows PowerShell 5.1
- R 4.6.0
- RStudio
- Git and GitHub

My public research repositories use the GitHub account `mightymetrika`. Private and client work uses a separate account. Do not change global Git credentials or account routing.

For R development:

- Follow Hadley Wickham and Jenny Bryan's R package development conventions.
- Place reusable functions in `R/`.
- Use roxygen2 for documentation and NAMESPACE generation.
- Use testthat edition 3 for automated tests.
- Keep exploratory research and reproducible analysis under `data-raw/` and `report/`.
- Use R Markdown for mathematical research reports and reproducible numerical work.
- Maintain Word renderings when useful for reviewing mathematical reports.
- Prefer full files or complete path-preserving ZIP patches rather than fragmented code or diffs.
- Provide concise PowerShell 5.1 commands for applying patches, running checks and making Git checkpoints.
- Use the attached repository snapshot as the authoritative source.
- Request a new source export when the current baseline is uncertain.
- Preserve accepted behavior and avoid unrelated changes.
- Do not claim that code or mathematical checks have been executed unless they actually have.

I prefer to run R code and computational experiments locally. I will return relevant console outputs and generated research artifacts to the conversation.

For AI experiments, prefer reproducible API-based evaluation when appropriate. Record model identifiers, prompts, settings, experimental seeds, image generation settings, responses, failures and costs. Keep API keys local and never include credentials in repository exports.

Do not initiate paid API experiments without my explicit approval of the experimental scope and budget.

## Handoff policy

Once we establish the new project, maintain a tracked root-level `PROJECT_HANDOFF.txt`.

The handoff should record:

- The current scientific question and agreed scope.
- Mathematical definitions and assumptions.
- Conjectures, established results and supporting evidence.
- Rejected or deferred approaches.
- Implementation and validation status.
- Accepted Git checkpoints.
- Outstanding issues and the next bounded task.

Append clear dated checkpoints so that new conversations can resume the project without reconstructing its history.

## Repository decision

A possible new repository name is `gothamloops.apophenia`.

My current preference is to keep exploratory development separate from the submitted `gothamloops.stats` implementation. However, repository creation and eventual package integration should follow our initial scientific assessment rather than precede it.

Do not modify the archived Manuscript 1 release, move its tag or change its submitted mathematical scope.

## First task

Please examine the attached Gotham Loops and Apophenia materials, critically assess the proposed research directions, and help formulate the first mathematically tractable canonical problem.

In particular:

1. Identify what existing literature already establishes.
2. Assess whether the proposed combination has a potentially distinct statistical contribution.
3. Clarify the mathematical objects required for the first investigation.
4. Recommend a small initial mathematical example and conventional statistical benchmark.
5. Identify the assumptions and potential failure modes.
6. Propose one concrete next research task.

I do not want to write a manuscript prematurely. I would prefer to develop the mathematics and reproducible evidence first, following the approach that worked for the first Gotham Loops manuscript.
