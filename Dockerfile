# Use the official Node.js 22 image
FROM node:22

# Create and use the application directory
WORKDIR /app

# Copy package files first
COPY package*.json ./

# Install project dependencies
RUN npm install

# Copy the remaining project files
COPY . .

# Expose the Svelte development server port
EXPOSE 5173

# Start the development server
CMD ["npm", "run", "dev", "--", "--host"]