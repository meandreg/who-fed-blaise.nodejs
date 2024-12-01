pwd
docker rm wfb --force
docker images -a | grep none | awk '{ print $3; }' | xargs docker rmi --force
pwd
ls notification
docker image build -t icr.io/gude/who-fed-blaise:latest .
docker run -d -p 8080:8080 --name wfb  --env-file ibm-credentials.env icr.io/gude/who-fed-blaise
docker container logs -f wfb &
#curl "http://localhost:8080/notification/sub?petname=saucisse&devicetoken=A"
#curl "http://localhost:8080/feeding/get?petname=saucisse"
#curl "http://localhost:8080/feeding/add?petname=saucisse&timestamp=2024-10-01T01:00:00Z"


