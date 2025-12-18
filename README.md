# Replication Package for Agricultural Economics (2023)

## Overview

This repository contains the replication materials for the article published in
Agricultural Economics (2023). The purpose of this repository is to ensure
transparency and reproducibility of the empirical results reported in the paper.

The replication workflow is implemented in Stata and is organized so that interested researchers can reproduce all results by running a single replication do-file.

---

## Repository Structure

agecon-2023-replication/
├── data/
│   ├── processed/                # Input datasets
│         
├── stata_code/
│   └── Replication_NFDD_AE.do   # Main replication do-file       
├── docs/                         # Paper
└── README.md

---

## Software Requirements

- Stata 16 or higher (tested using Stata 17)

Any required user-written Stata packages are installed automatically by the
replication script if they are not already available.

---

## Data Availability

The replication package relies on two datasets:

- nfdd_double_diff.dta  
  Used for the difference-in-differences (DiD) analysis reported in the paper.

- nfdd_data.dta  
  Used for model specifications other than DiD.

Due to data-use and confidentiality restrictions, these datasets are not publicly
distributed through this repository. Authorized users should place both datasets
in the following directory:

data/raw/

with the exact file names listed above.

---

## Replication Instructions

To reproduce all tables and figures reported in the article and appendix:

1. Obtain access to the required datasets and place them in data/raw/.
2. Open Stata.
3. Set the working directory to:
   agecon-2023-replication/stata_code
4. Run:
   do Replication_NFDD_AE.do

The script performs all data preparation and estimation steps automatically and
generates the replication outputs.

---

## Output Files

- Tables are saved in output/tables/
- Figures are saved in output/figures/
- Log files are saved in output/logs/

These outputs correspond to the results reported in the published article.

---

## Variable Documentation

Information on variable names, units of measurement, and construction is provided
through Stata variable labels, dataset notes, and descriptions in the main text
and appendix of the article.

---

## Citation

If you use this replication package, please cite the original article:

Thapa, Ganesh, Yam Kanta Gaihre, Dyutiman Choudhary, and Shriniwas Gautam. "Does private sector involvement improve the distribution efficiency of subsidized fertilizer? A natural experiment from Nepal." Agricultural Economics 54, no. 3 (2023): 429-446..

---

## Contact

Ganesh Thapa  
Advanced Economist  
Wisconsin Department of Natural Resources  
Email: ganesh.thapa@wisconsin.gov; thapaganesh@gmail.com
