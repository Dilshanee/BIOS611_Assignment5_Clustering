# BIOS611 - Clustering Assignment 5

## Objective
This assignment gives us a better understanding of clustering techniques by analyzing two methods: K-means clustering with the Gap Statistic and Spectral Clustering. It explores how data structure and properties affect clustering performance.

## Contents
- R scripts for simulations and clustering
- Makefile automating project execution
- Generated plots and results

---

## Task 1: Gap Statistic on Hypercube Clusters

In this task, we evaluated the Gap Statistic combined with k-means clustering to estimate the number of clusters in data arranged at the positive corners of an n-dimensional hypercube.

Simulations tested dimensions \( n \) from 2 to 6, varying cluster separation (side length) from 10 down to 1, with 100 points per cluster and Gaussian noise (\( \sigma=1.0 \)).

**Key findings:**
- The Gap Statistic reliably estimates the true cluster count when side length is greater than 1.
- At a side length of 1, it sharply underestimates clusters across all dimensions, indicating clusters are too close for reliable distinction.
- This suggests a clear separation boundary for k-means clustering governed by absolute cluster spacing rather than dimensionality.
  
Thus, the Gap Statistic effectively detects cluster structure when clusters are well-separated but fails when overlap caused by noise and proximity increases.

---

## Task 2: Spectral Clustering on Concentric Shells

This task applied spectral clustering to datasets of concentric shells in 3D, varying the maximum shell radius from 10 to 1, with a fixed similarity threshold for graph construction.

**Key observations:**
- Estimated cluster counts fluctuate irregularly and do not consistently match the true cluster number (4).
- At small radii (4 and below), the algorithm significantly underestimates clusters, often merging all points.
- The fixed distance threshold for the similarity graph may not suit all shell spacings, leading to inconsistent cluster identification.
  
Spectral clustering on complex geometries like concentric shells is sensitive to parameter choice and data configuration. Parameter tuning may improve accuracy and stability.

---

## Conclusion

This assignment highlights differences in clustering approaches:
- K-means with the Gap Statistic performs reliably on well-separated, spherical clusters.
- Spectral clustering, while more flexible for complex shapes, requires careful parameter tuning to handle varying data geometries.

Future work could explore adaptive thresholds and noise modeling to enhance clustering robustness.

---

## How to Run

Use the provided Makefile to install dependencies, run simulations, and generate all plots and results.

```bash
make setup
make all
