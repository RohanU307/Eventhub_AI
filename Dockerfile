# Use the official Playwright image matching the project's exact version.
# This image ships with Chromium and all system-level browser dependencies,
# so no separate browser install step is needed.
FROM mcr.microsoft.com/playwright:v1.58.2-noble

WORKDIR /app

# Install Node dependencies first (separate layer — cached unless package files change)
COPY package.json package-lock.json ./
RUN npm ci

# Copy only what the tests need — keeps the image lean
COPY playwright.config.ts ./
COPY tests/ ./tests/

# Reports and test artifacts are written here; these paths are volume-mounted
# in docker-compose.yml so output is accessible on the host after the run.
CMD ["npx", "playwright", "test"]
