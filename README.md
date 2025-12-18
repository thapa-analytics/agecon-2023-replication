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

## Data Availability

The replication package relies on two datasets:

- nfdd_double_diff.dta  
  Used for the difference-in-differences (DiD) analysis reported in the paper.

- nfdd_data.dta  
  Used for model specifications other than DiD.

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
