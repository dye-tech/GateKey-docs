# Build stage
FROM cgr.dev/chainguard/node:latest-dev@sha256:50cc8cce65b1b573dfeb522f653fcc0838ccf91c9ff80ae8dac58e451cde48a9 AS builder

WORKDIR /app

# Copy package files
COPY --chown=65532:65532 package.json package-lock.json* ./

# Install dependencies
RUN npm ci

# Copy source files
COPY --chown=65532:65532 . .

# Build the static site
RUN npm run build

# Production stage (rootless Chainguard nginx UID 65532 on port 8080)
FROM cgr.dev/chainguard/nginx:latest@sha256:faf8c04a996ab78cbdb2a94afbf5ab8c7c3eeaba04a250bf6cd32ddcc4576af5

# Copy custom nginx config
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy built static files
COPY --from=builder /app/build /usr/share/nginx/html

EXPOSE 8080

CMD ["-g", "daemon off;"]
