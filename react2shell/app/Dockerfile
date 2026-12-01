# Versi SENGAJA VULNERABLE untuk laboratorium (CVE-2025-55182 / React2Shell).
# Patch: Next.js >= 15.5.7 dan React >= 19.2.3.
FROM node:22-alpine

WORKDIR /app
COPY package.json package-lock*.json* ./
RUN npm install --no-audit --no-fund
COPY . .
EXPOSE 3000
CMD ["npm", "run", "dev", "--", "-H", "0.0.0.0"]
