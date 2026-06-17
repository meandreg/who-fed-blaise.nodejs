FROM debian

ARG wfbuser

RUN ["apt-get","update"]
RUN ["apt-get","-y","install","systemd"]
RUN ["apt-get","-y","install","nodejs"]
RUN ["apt-get","-y","install","npm"]
RUN ["apt-get","-y","install","mariadb-client"]
RUN ["apt-get","-y","install","jq"]
RUN ["apt-get","-y","install","curl"]

ENV WFB_HOME=/usr/app
#RUN useradd -r ${wfbuser} --home-dir ${WFB_HOME} --create-home --shell /usr/bin/bash
WORKDIR ${WFB_HOME}
#USER ${wfbuser}

RUN ["npm","install","mariadb","--save"]
RUN ["npm","install","apn","--save"]
RUN ["npm","install","winston","--save"]
RUN ["npm","install","winston-daily-rotate-file","--save"]

#USER root

COPY . /usr/app
#RUN chmod +r /usr/app/*
RUN ["ls","-l","/usr/app"]

ARG wfbport
EXPOSE ${wfbport}:${wfbport}

#RUN chmod +x *.sh
#ARG wfbuser
#ENV wfbuser=${wfbuser}
#CMD su ${wfbuser} -c ./wfb.sh start
CMD ./wfb.sh start
