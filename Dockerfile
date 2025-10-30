# Multi-stage build for production
FROM node:18-alpine AS builder

# Set working directory
WORKDIR /app

# Copy package files
COPY package*.json ./
COPY backend/package*.json ./backend/
COPY frontend/package*.json ./frontend/

# Install dependencies
RUN npm install
RUN cd backend && npm install
RUN cd frontend && npm install

# Build frontend
COPY frontend ./frontend
RUN cd frontend && npm run build

# Copy backend files
COPY backend ./backend

# Production stage
FROM node:18-alpine AS production

WORKDIR /app

# Copy built assets
COPY --from=builder /app/backend ./backend
COPY --from=builder /app/frontend/build ./backend/public

# Install only production dependencies for backend
WORKDIR /app/backend
COPY backend/package*.json ./
RUN npm ci --only=production

# Expose port
EXPOSE 5000

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:5000/api/contacts || exit 1

# Start app
CMD ["npm", "start"]