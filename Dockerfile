FROM node

WORKDIR /usr/app
RUN npm install --save @ibm-cloud/cloudant
#RUN npm install dotenv --save

COPY server.js .
COPY ibm-credentials.env .

EXPOSE 8080
CMD [ "node", "server.js" ]