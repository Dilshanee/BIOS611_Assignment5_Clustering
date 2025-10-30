
# ------------------- BIOS611 Clustering Assignment – Task 2 -------------------
# I. Weerasinghe 
# 10/29/2025

# Load necessary libraries
suppressPackageStartupMessages({
  library(plotly)
  library(cluster)
  library(ggplot2)
  library(dplyr)
})

# -----------------------------
# 1. Generate concentric shells
# -----------------------------
generate_shell_clusters <- function(n_shells, k_per_shell, max_radius, noise_sd = 0.1) {
  total_points <- n_shells * k_per_shell
  data <- matrix(0, nrow = total_points, ncol = 3)
  
  radii <- seq(max_radius / n_shells, max_radius, length.out = n_shells)
  
  idx <- 1
  for (r in radii) {
    for (i in 1:k_per_shell) {
      # Random spherical coordinates
      theta <- runif(1, 0, pi)
      phi <- runif(1, 0, 2*pi)
      x <- r * sin(theta) * cos(phi)
      y <- r * sin(theta) * sin(phi)
      z <- r * cos(theta)
      # Add radial Gaussian noise
      r_noisy <- r + rnorm(1, 0, noise_sd)
      if(r == 0) r <- 1e-10
      data[idx, ] <- c(x, y, z) / r * r_noisy
      idx <- idx + 1
    }
  }
  
  return(data)
}

# -----------------------------
# 2. Spectral clustering wrapper
# -----------------------------
spectral_clustering <- function(x, k, d_threshold = 1) {
  n <- nrow(x)
  
  # Build adjacency matrix
  dist_mat <- as.matrix(dist(x))
  A <- matrix(0, n, n)
  A[dist_mat < d_threshold] <- 1
  diag(A) <- 0
  
  # Degree matrix
  D <- diag(rowSums(A))
  
  # Laplacian
  L <- D - A
  
  # Symmetric normalized Laplacian
  D_inv_sqrt <- diag(1 / sqrt(diag(D)))
  D_inv_sqrt[is.infinite(D_inv_sqrt)] <- 0
  L_sym <- D_inv_sqrt %*% L %*% D_inv_sqrt
  
  # Eigenvectors for smallest k eigenvalues
  eig <- eigen(L_sym, symmetric = TRUE)
  eig_order <- order(eig$values)
  U <- eig$vectors[, eig_order[1:k]]
  
  # Row-normalize
  row_norms <- sqrt(rowSums(U^2))
  row_norms[row_norms == 0] <- 1e-10
  U_norm <- U / row_norms
  
  # Run k-means
  km <- kmeans(U_norm, centers = k, nstart = 20, iter.max = 50)
  return(list(cluster = km$cluster))
}

# -----------------------------
# 3. Run simulation over max_radius
# -----------------------------
run_simulation <- function(max_radii = seq(10, 1, by = -1), 
                           n_shells = 4, k_per_shell = 100, noise_sd = 0.1, d_threshold = 1) {
  results <- data.frame(max_radius = numeric(), est_clusters = numeric())
  
  for (r in max_radii) {
    cat("Running for max_radius =", r, "\n")
    data <- generate_shell_clusters(n_shells, k_per_shell, max_radius = r, noise_sd = noise_sd)
    
    gap <- clusGap(data,
                   FUN = function(x, k) spectral_clustering(x, k, d_threshold = d_threshold),
                   K.max = 6,
                   B = 20)
    
    est_k <- maxSE(gap$Tab[, "gap"], gap$Tab[, "SE.sim"], method = "firstSEmax")
    
    results <- rbind(results, data.frame(max_radius = r, est_clusters = est_k))
  }
  
  return(results)
}

# -----------------------------
# 4. Create folders if missing
# -----------------------------
if (!dir.exists("plots")) dir.create("plots")
if (!dir.exists("results")) dir.create("results")

# -----------------------------
# 5. Run simulation
# -----------------------------
set.seed(123)
max_radii <- seq(10, 1, by = -1)
results <- run_simulation(max_radii = max_radii)

# Save results
write.csv(results, "results/spectral_results.csv", row.names = FALSE)

# -----------------------------
# 6. Plot results
# -----------------------------
p <- ggplot(results, aes(x = max_radius, y = est_clusters)) +
  geom_line(color = "blue", size = 1) +
  geom_point(color = "red", size = 2) +
  geom_hline(yintercept = 4, linetype = "dashed", color = "black") +
  scale_x_reverse() +
  labs(title = "Spectral Clustering: Estimated Clusters vs Max Radius",
       x = "Maximum Radius of Shells",
       y = "Estimated Number of Clusters") +
  theme_minimal(base_size = 13)

# Save plot
ggsave("plots/spectral_clustering_results.png", p, width = 8, height = 5, dpi = 300)

# Show plot
print(p)
