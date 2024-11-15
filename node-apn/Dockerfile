FROM node

WORKDIR /usr/app
RUN npm install apn --save

RUN openssl version
RUN openssl pkcs8 -nocrypt -out WFB-APN_Y74W2Z3S2X.pem -in WFB-APN_Y74W2Z3S2X.p8
RUN openssl pkcs12 -nocerts -out apns-dev-key.pem -in apns-dev-key.p12
RUN openssl rsa -in apns-dev-key.pem -out apns-dev-key-noenc.pem
RUN cat apns-dev-cert.pem apns-dev-key-noenc.pem > apns-dev.pem
RUN ls *


