FROM debian

RUN apt-get update
RUN apt-get -y install npm
RUN apt-get -y install openssh-server

# WORKDIR before RUN pnm install !!!
WORKDIR /usr/app
RUN npm install winston --save
RUN npm install winston-daily-rotate-file --save

ENV WFB_LOGLEVEL=info

COPY test/test.js .
COPY wfb/Defaults.mjs .
COPY wfb/Labels.mjs .
COPY wfb/Logger.mjs .
COPY wfb/Response.mjs .

EXPOSE 8080:8080

CMD bash 
#CMD cd /var/lib/mysql & nohup /usr/sbin/mariadbd --user=mysql --socket=/var/lib/mysql/mysql.sock --pid-file=/var/lib/mysql/mysql.pid --init_file=/var/lib/mysql/wfbdb.sql
