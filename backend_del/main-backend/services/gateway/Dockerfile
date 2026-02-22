# Stage 1: Build
FROM node:20-alpine AS builder

WORKDIR /app

# Copy only package.json to rebuild the lockfile in the container environment
COPY package.json ./

# Install all dependencies (generating a fresh lockfile for the build stage)
RUN npm install

# Copy source
COPY . .

# Stage 2: Runtime
FROM node:20-alpine

WORKDIR /app

# Install dumb-init for proper signal handling
RUN apk add --no-cache dumb-init

# Copy package.json
COPY package.json ./

# Install production dependencies only
RUN npm install --only=production

# Copy source from builder
COPY --from=builder /app ./

# Expose port
EXPOSE 4000

# Use dumb-init to handle signals properly
ENTRYPOINT ["dumb-init", "--"]

CMD ["node", "index.js"]
