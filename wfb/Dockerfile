FROM debian

RUN apt-get update
RUN apt-get -y install systemd
RUN apt-get -y install nodejs
RUN apt-get -y install npm
RUN apt-get -y install mariadb-server

ENV WFB_HOME=/usr/app
ENV MARIADB_HOME=/var/lib/mysql
WORKDIR ${MARIADB_HOME}
COPY wfbdb.sql .

ENV WFB_USER=wfb
RUN useradd -r ${WFB_USER} --home-dir ${WFB_HOME} --create-home --shell /usr/bin/bash
WORKDIR ${WFB_HOME}
COPY docker-wfb.env .
RUN chmod +x docker-wfb.env
RUN echo ". ./docker-wfb.env" >> .bashrc

RUN npm install mariadb --save
RUN npm install apn --save
RUN npm install winston --save
RUN npm install winston-daily-rotate-file --save

COPY Defaults.mjs .
COPY Feeding.mjs .
COPY Function.mjs .
COPY Labels.mjs .
COPY Logger.mjs .
COPY Response.mjs .
COPY server.js .
COPY package.json .
#COPY test.js .

COPY NotifyAPN.mjs .
COPY WFB-APN_Y74W2Z3S2X.p8 .

COPY mariadbd.sh .
RUN chmod +x mariadbd.sh

EXPOSE 8080:8080

CMD /usr/bin/bash ./mariadbd.sh 
#CMD bash
#CMD cd /var/lib/mysql & nohup /usr/sbin/mariadbd --user=mysql --socket=/var/lib/mysql/mysql.sock --pid-file=/var/lib/mysql/mysql.pid --init_file=/var/lib/mysql/wfbdb.sql
