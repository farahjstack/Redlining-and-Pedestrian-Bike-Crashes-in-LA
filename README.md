# Redlining and Pedestrian & Bicycle Crashes in Los Angeles

## About

This repository presents an analysis of whether historic redlining is associated with present-day pedestrian and bicycle crashes in Los Angeles. The analysis combines 1930s Home Owners' Loan Corporation (HOLC) neighborhood grades, 2023 EJScreen block-group indicators, and 2020–2025 pedestrian- and bicycle-involved crash records from the Statewide Integrated Traffic Records System (SWITRS).

A Poisson regression models the number of crashes in each Census block group as a function of HOLC grade, controlling for traffic proximity and the share of low-income residents. A model comparison using the Akaike Information Criterion (AIC) tests whether HOLC grade adds explanatory power beyond traffic and income.

The goal of this analysis is to explore how decisions embedded in 1930s redlining maps may still shape how safely people walk and bike today, viewed through an environmental justice and intersectional lens.

## Repository Contents

- `blog-post.qmd`: Quarto document containing R code, statistical analysis, figures, and the written blog post.
- `clean_data.R`: R script that loads the raw data, assigns one HOLC grade to each block group, counts crashes per block group, and saves the cleaned table.
- `eda.qmd`: Exploratory data analysis.
- `output/`: Cleaned data produced by `clean_data.R` (`bg_crashes.csv`).
- `_quarto.yml`: Quarto project settings.
- `.gitignore`: Excludes the locally stored `data/` folder from Git version control.
- `README.md`: Project overview, data information, methods, and references.

## Data

The raw data are not stored in this repository. Download each dataset from the sources below and place the files in a `data/` directory with the following structure:

```
.
├── README.md
├── _quarto.yml                  # renders the blog post into docs/
├── .gitignore                   # keeps data/ and .quarto/ out of Git
├── blog-post-code.qmd           # code-only version of the blog post
├── eda.qmd                      # exploratory data analysis
├── R/
│   └── clean_data.R             # cleans raw data and saves output/bg_crashes.csv
├── reports/
│   └── blog-post.qmd            # the blog post
├── output/
│   └── bg_crashes.csv           # cleaned block-group table
├── docs/                        # rendered blog post, published with GitHub Pages
│   ├── .nojekyll
│   └── reports/                 # rendered blog-post.html and supporting files
└── data/                        # raw data (not tracked by Git; see Data section)
    ├── ejscreen/
    │   └── EJSCREEN_2023_BG_StatePct_with_AS_CNMI_GU_VI.gdb
    ├── mapping-inequality/
    │   └── mapping-inequality-los-angeles.json
    └── SWITRS_LA/
        └── Crashes.csv
```

### Sources

**Mapping Inequality (University of Richmond Digital Scholarship Lab):** Digitized 1930s HOLC "redlining" maps and neighborhood grades (A–D) for Los Angeles.

**U.S. Environmental Protection Agency (EPA) EJScreen 2023:** Block-group demographic and environmental indicators, including percent low income (`LOWINCPCT`), percent people of color (`PEOPCOLORPCT`), traffic proximity (`PTRAF`), and total population.

**Statewide Integrated Traffic Records System (SWITRS):** California Highway Patrol crash records, accessed via the Transportation Injury Mapping System (TIMS) at UC Berkeley. Filtered to pedestrian- and bicycle-involved crashes in Los Angeles from 2020 to 2025. Fatal crashes are not included in this dataset.

## Reproducing the Analysis

1. Clone or download this GitHub repository.
2. Download the data and place the files in the `data/` directory as shown above.
3. Install the required R packages.
4. Run `clean_data.R` to create `output/bg_crashes.csv`.
5. Open `blog-post.qmd` in RStudio, Positron, or another R-compatible environment.
6. Render the Quarto document to generate the figures, model output, and written analysis.

File paths are built with `here()`, so they are relative to the project root.

## Methods

Data were processed, modeled, and visualized in R using the following packages:

- tidyverse
- sf
- here
- knitr

**Data cleaning.** Crashes were filtered to pedestrian- or bicycle-involved collisions from 2020–2025 with valid coordinates. Each EJScreen block group in Los Angeles County was assigned a single HOLC grade by placing a point inside the block group (`st_point_on_surface()`) and joining it to the HOLC polygon it falls in; block groups outside graded areas were dropped. Crashes were counted within each block group (`st_intersects()`). Traffic proximity was log-transformed, `log(PTRAF + 1)`, because it was strongly right-skewed.

**Statistical model.** Because the response is a count of crashes, a Poisson generalized linear model with a log link was used:

- **Simple model:** crashes ~ log traffic proximity + percent low income
- **Complex model:** crashes ~ log traffic proximity + percent low income + HOLC grade (grade A as reference)

Coefficients were exponentiated and interpreted as multiplicative changes in expected crash counts. The two models were compared using AIC.

**Causal assumptions.** A directed acyclic graph (DAG) in the blog post lays out the theorized relationships between HOLC grade, traffic proximity, income, race, and crashes, and justifies the choice of control variables.

**Diagnostics and limitations.** Model fit was assessed with a plot of deviance residuals versus fitted values. The model shows substantial overdispersion (residual deviance about 4.5 times its degrees of freedom), and crash counts may be spatially autocorrelated, so standard errors and p-values are likely smaller than they should be. Additional data limitations, including police-report underreporting and the mismatch between historic HOLC boundaries and modern block groups, are discussed in the blog post.

## Key Findings

After controlling for traffic proximity and low-income share, block groups in historically lower-graded neighborhoods had more expected pedestrian and bicycle crashes than grade A block groups: about 28% more in grade B, 52% more in grade C, and 53% more in grade D. The model including HOLC grade had a substantially lower AIC (22,022.50 vs. 22,133.81) than the model without it.

## Author

Farah Stack

## References

Aaronson, D., Hartley, D., & Mazumder, B. (2021). The effects of the 1930s HOLC "redlining" maps. *American Economic Journal: Economic Policy, 13*(4), 355–392. <https://doi.org/10.1257/pol.20190414>

Archer, D. N. (2020). "White men's roads through Black men's homes": Advancing racial equity through highway reconstruction. *Vanderbilt Law Review, 73*(5), 1259–1330.

California Highway Patrol. (n.d.). *Statewide Integrated Traffic Records System (SWITRS)* [Data set]. Accessed via the Transportation Injury Mapping System (TIMS), Safe Transportation Research and Education Center, University of California, Berkeley. Retrieved November 13, 2026, from <https://tims.berkeley.edu/>

Estrada, G. (2005). If you build it, they will move: The Los Angeles freeway system and the displacement of Mexican East Los Angeles, 1944–1972. *Southern California Quarterly, 87*(3), 287–315.

Harjai, K. (2026, February 11). Once again, more people were killed in collisions on LA streets than by homicide last year. *LAist*. <https://laist.com/transportation/traffic-collisions-vision-zero>

Linton, J. (2026, March 5). Measure HLA at two years: A timeline of how L.A. City has resisted safer multimodal streets. *Streetsblog Los Angeles*. <https://la.streetsblog.org/2026/03/05/measure-hla-at-two-years-a-timeline-of-how-l-a-city-has-resisted-safer-multimodal-streets>

Meisenhelter, J. (2018, March 27). *How 1930s discrimination shaped inequality in today's cities*. National Community Reinvestment Coalition. <https://ncrc.org/how-1930s-discrimination-shaped-inequality-in-todays-cities/>

Smart Growth America. (2024). *Dangerous by design 2024*. Smart Growth America and National Complete Streets Coalition. <https://smartgrowthamerica.org/dangerous-by-design/>

Taylor, N. L., Porter, J. M., Bryan, S., Harmon, K. J., & Sandt, L. S. (2023). Structural racism and pedestrian safety: Measuring the association between historical redlining and contemporary pedestrian fatalities across the United States, 2010–2019. *American Journal of Public Health, 113*(4), 420–428. <https://doi.org/10.2105/AJPH.2022.307192>

U.S. Environmental Protection Agency. (2023). *EJScreen: Environmental justice screening and mapping tool, 2023 block group data (state percentiles)* [Data set]. Unofficial copy hosted by Public Environmental Data Partners. Retrieved November 20, 2026, from <https://pedp-ejscreen.azurewebsites.net>

Vilchis Zarate, L. (2023). *Union de Vecinos: Challenging the largest displacement in 20th century Boyle Heights* [Master's thesis, University of California, Los Angeles]. eScholarship. <https://escholarship.org/uc/item/8x7808kj>

UCSB Master of Environmental Data Science. *EDS 222: Statistics for Environmental Data Science.* https://eds-222-stats-f26.github.io/

See the References section of `blog-post.qmd` for the full list of sources cited in the blog post.

## Acknowledgements

Special thanks to Dr. Max Czapanskiy and Sloane Stephenson for their instruction and guidance throughout EDS 222. Additional appreciation goes to the UCSB MEDS Class of 2027 cohort for their collaboration, shared learning, and support.
