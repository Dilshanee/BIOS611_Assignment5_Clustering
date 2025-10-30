
# ------------------- BIOS611 Clustering Assignment – Task 1 -------------------
# I. Weerasinghe 
# 10/29/2025

# Load required packages ------------------------------------------------------
suppressPackageStartupMessages({
  library(cluster)    # for clusGap()
  library(ggplot2)    # for plotting
  library(dplyr)
  library(tidyr)
})

# 1. Function: Generate hypercube clusters -------------------------------------
generate_hypercube_clusters <- function(n, k, side_length, noise_sd = 1.0, seed = NULL) {
  if (!is.null(seed)) set.seed(seed)
  
  centers <- diag(rep(side_length, n))  # n cluster centers at positive corners
  data_list <- vector("list", n)
  labels <- integer()
  
  for (i in 1:n) {
    cluster_points <- matrix(
      rnorm(k * n, mean = 0, sd = noise_sd),
      ncol = n
    ) + matrix(rep(centers[i, ], each = k), ncol = n)
    data_list[[i]] <- cluster_points
    labels <- c(labels, rep(i, k))
  }
  
  data <- do.call(rbind, data_list)
  df <- as.data.frame(data)
  df$cluster <- factor(labels)
  return(df)
}

# 2. Simulation parameters ----------------------------------------------------
set.seed(123)  # global reproducibility

dimensions <- c(6, 5, 4, 3, 2)
side_lengths <- 10:1
k <- 100
noise_sd <- 1.0

# Create output directories
if (!dir.exists("plots")) dir.create("plots")
if (!dir.exists("results")) dir.create("results")

# Initialize results data frame
results <- data.frame(n = integer(), side_length = numeric(), estimated_clusters = numeric())

# 3. Simulation loop ----------------------------------------------------------
for (n in dimensions) {
  cat("Running simulations for n =", n, "dimensions...\n")
  
  for (L in side_lengths) {
    cat("  Side length =", L, "\n")
    
    # Generate dataset with fixed seed for reproducibility
    df <- generate_hypercube_clusters(n, k, L, noise_sd, seed = 1000 + n * 10 + L)
    df_matrix <- df[, 1:n]  # exclude true labels
    
    # Run Gap Statistic using kmeans clustering
    gap <- clusGap(
      df_matrix,
      FUN = kmeans,
      K.max = n + 3,
      B = 30,
      nstart = 20,
      iter.max = 50
    )
    
    # Extract estimated clusters using Tibshirani SE rule
    est_k <- maxSE(gap$Tab[, "gap"], gap$Tab[, "SE.sim"], method = "Tibs2001SEmax")
    
    # Append to results
    results <- rbind(results, data.frame(n = n, side_length = L, estimated_clusters = est_k))
  }
}

# 4. Visualization -------------------------------------------------------------
library(ggplot2)

plot_data <- results %>%
  mutate(n = factor(n)) %>%
  arrange(n, desc(side_length))

p <- ggplot(plot_data, aes(x = side_length, y = estimated_clusters, color = n, group = n)) +
  geom_line(size = 1.1) +
  geom_point(size = 2) +
  geom_hline(aes(yintercept = as.numeric(as.character(n)), color = n),
             linetype = "dashed", alpha = 0.5) +
  scale_x_reverse(breaks = 10:1) +
  labs(
    title = "Gap Statistic: Estimated Number of Clusters vs Side Length",
    subtitle = "Hypercube clusters with kmeans clustering",
    x = "Side Length (Cluster Separation)",
    y = "Estimated Number of Clusters",
    color = "Dimensions (n)"
  ) +
  theme_minimal(base_size = 13)

ggsave("plots/gap_statistic_results.png", p, width = 8, height = 5, dpi = 300)
print(p)

# 5. Summarize where estimation breaks down -----------------------------------
summary_table <- results %>%
  group_by(n) %>%
  summarize(
    side_length_where_underestimation_begins = min(side_length[estimated_clusters < n], na.rm = TRUE)
  )

print(summary_table)

write.csv(results, "results/gap_results.csv", row.names = FALSE)
write.csv(summary_table, "results/gap_summary.csv", row.names = FALSE)
