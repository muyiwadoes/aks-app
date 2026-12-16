FROM node:24-bookworm-slim

WORKDIR /app

ENV NODE_ENV=production

# Install production dependencies
COPY package.json ./
RUN npm install --omit=dev && npm cache clean --force

# Copy application source
COPY app.js ./
COPY views ./views

# Run the application as the non-root Node.js user
USER node

# Application listening port
EXPOSE 8888

CMD ["node", "app.js"]
