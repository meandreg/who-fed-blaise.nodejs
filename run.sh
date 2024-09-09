docker image build -t icr.io/gude/who-fed-blaise:latest .
docker run -d -p 8080:8080 --name wfb  --env-file ibm-credentials.env icr.io/gude/who-fed-blaise
docker container logs -f wfb &
curl "http://localhost:8080/get?petname=saucisse&devicetoken=AAAA"
curl http://localhost:8080/add?petname=blaise&timestamp=2024-06-14T13:00:00Z

