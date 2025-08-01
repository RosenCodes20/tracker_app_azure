# I am on mac, so to install azure CLI I need this command

brew update && brew install azure-cli

# After the install of azure CLI we need to login to azure so we do

az login

# It will asko you to place number for registry so you place 1 : )

# After that we create our image with:
docker build -t tracker_app_image .

# When it is build we should see if it is here with:

docker images

# After that we test if the project is okay by starting a new container with:
docker run -d -p 80:80 tracker_app_image:latest

#After everything is okay we can delete it with

docker stop #id

docker rm #id

#So by now let's create resource group with the command:

az group create --name trackerapprg --location westeurope

# After that we create container registry with the command

az acr create --resource-group trackerapprg --name trackerappcrrosen --sku Basic

# You can check if it is created in Azure GUI

# Next we need to login to the container registry

az acr login --name trackerappcrrosen # Login Succeeded

# Next we get the full login server name for your Azure container registry with the command:

az acr show --name trackerappcrrosen --query loginServer --output table

# For otuput we get:
# Result
# ----------------------------
# trackerappcrrosen.azurecr.io

# --- That is our login server name for our Azure container registry --- #

# Then we change the version and name of the image, so we will be able to push it to azure repostories!

docker tag tracker_app_image trackerappcrrosen.azurecr.io/tracker_app_image:v1

# We can check if everythin is okay by:
docker images or docker image ls

# Then we push it to Azure container registry repositories:

docker push trackerappcrrosen.azurecr.io/tracker_app_image:v1

# Checking if it is pushed by:

az acr repository list --name trackerappcrrosen

# RESULT:
# [
#   "tracker_app_image"
# ]

# Now everything is ready for deploy, but we need to get registry details with following commands:
ACR_NAME='trackerappcrrosen'
SERVICE_PRINCIPAL_NAME='trackerappsp'
ACR_REGISTRY_ID=$(az acr show --name $ACR_NAME --query "id" --output tsv)
PASSWORD=(az ad sp create-for-rbac --name $SERVICE_PRINCIPAL_NAME --scopes $ACR_REGISTRY_ID --role acrpull --query "password" --output tsv)
USER_NAME=$(az ad sp list --display-name $SERVICE_PRINCIPAL_NAME --query "[].appId" --output tsv)

# WE CAN CHECK IF EVERYTHING IS OK WITH THE COMMAND:

echo $nameOfEnvVariable # for example echo $ACR_NAME

# We are getting close so by now we should deploy, and create our container with the command:

# You can access the registry login username and password by going to the container registry settings
# and go to access keys and get it!!

az container create \
  --resource-group trackerapprg \
  --name trackerapp \
  --image trackerappcrrosen.azurecr.io/tracker_app_image:v1 \
  --cpu 1 \
  --memory 1 \
  --registry-login-server your registry login server \
  --registry-username your registry username \
  --registry-password 'your registry pass ' \
  --ip-address Public \
  --dns-name-label trackerappdnsrosen \
  --ports 80 \
  --os-type Linux

# If no problems appear we have to check if the container is running:

az container show --resource-group trackerapprg --name trackerapp --query instanceView.state

# OTUPUT: "Running"

# Finnaly we have to get the fqdn address of our deployed site:

az container show --resource-group trackerapprg --name trackerapp --query ipAddress.fqdn

# FOR OUTPUT WE GET: "trackerappdnsrosen.westeurope.azurecontainer.io"

# SO WE VISIT THIS PAGE AND VOILA IT IS OUR WEBISTE !!!!!