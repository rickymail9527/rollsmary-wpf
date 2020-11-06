FROM node:8.10.0-alpine

# The base node image sets a very verbose log level.
ENV NPM_CONFIG_LOGLEVEL warn

# Copy all local files into the image.
COPY ./build .

# Build for production.
# RUN npm run build --production

# Install `serve` to run the application.
RUN npm install -g serve

# Set the command to start the node server.
# CMD serve -s .build 
CMD serve -s . -p 5000

# Tell Docker about the port we'll run on.
EXPOSE 5000


