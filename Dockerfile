# ---- Builder ----
    FROM node:20-bookworm-slim AS builder
    WORKDIR /app
    
    RUN apt-get update && apt-get install -y openssl && rm -rf /var/lib/apt/lists/*
    
    # ⬇️ DO NOT set NODE_ENV=production in the builder
    # Make sure dev + optional dependencies get installed
    ENV PRISMA_SKIP_POSTINSTALL_GENERATE=true \
        NPM_CONFIG_PRODUCTION=false \
        npm_config_optional=true
    
    COPY package*.json ./
    COPY prisma ./prisma/
    
    # ⬇️ Install dev deps + optional deps so prisma CLI has @prisma/engines
    RUN npm ci --include=dev --include=optional
    
    # ⬇️ Generate client using configuration from schema.prisma
    RUN npx prisma generate --schema=prisma/schema.prisma
    
    # ⬇️ DEBUG: List the generated Prisma Client files
    RUN ls -laR node_modules/.prisma/client/
    
    # now bring the rest of the app and build
    COPY . .
    RUN npm run build
    
    # ---- Production ----
    FROM node:20-bookworm-slim AS runner
    WORKDIR /app
    ENV NODE_ENV=production
    RUN apt-get update && apt-get install -y openssl && rm -rf /var/lib/apt/lists/*
    
    COPY --from=builder /app/package*.json ./
    COPY --from=builder /app/node_modules ./node_modules
    # This line copies the generated .prisma folder
    COPY --from=builder /app/node_modules/.prisma ./node_modules/.prisma
    COPY --from=builder /app/prisma ./prisma/
    COPY --from=builder /app/.next ./.next
    COPY --from=builder /app/public ./public
    
    EXPOSE 3000
    CMD ["npm", "start"]