FROM node:22-alpine

WORKDIR /app

COPY package*.json /app/

RUN npm ci --omet=dev

COPY . .

RUN npm test

EXPOSE 3000

CMD [ "npm", "start" ]