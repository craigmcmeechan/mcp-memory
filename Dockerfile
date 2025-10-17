FROM node:18-alpine

# Install build dependencies for native modules
RUN apk add --no-cache python3 make g++

# Set working directory
WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm ci --only=production

# Copy application files
COPY src/ ./src/
COPY migrations/ ./migrations/

# Create directory for model cache
RUN mkdir -p /app/.cache

# Set environment variables
ENV NODE_ENV=production
ENV TRANSFORMERS_CACHE=/app/.cache

# Expose port (MCP uses stdio, but useful for health checks)
EXPOSE 3333

# Run the server
CMD ["node", "src/server.js"]