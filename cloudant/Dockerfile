FROM node

WORKDIR /usr/app
RUN npm install --save @ibm-cloud/cloudant
RUN npm install apn --save

COPY Logger.js .
COPY Function.js .
COPY Response.js .
COPY Labels.js .
COPY Defaults.js .
COPY Feeding.js .
COPY RegisterNotifications.js .
COPY NotifyAPN.js .
COPY server.js .
COPY ibm-credentials.env .
COPY WFB-APN_Y74W2Z3S2X.p8 .

EXPOSE 8080

CMD [ "node", "server" ]