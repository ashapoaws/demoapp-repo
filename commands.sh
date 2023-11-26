# Define env variables 
IMAGE_TAG=latest
IMAGE_REPO_NAME=onepageapp
AWS_ACCOUNT_ID=
AWS_DEFAULT_REGION=eu-central-1


# Test env variables 
echo $IMAGE_TAG
echo $IMAGE_REPO_NAME
echo $AWS_ACCOUNT_ID
echo $AWS_DEFAULT_REGION

# Login to Amazon ECR
aws ecr get-login-password | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com

# Build Docker image
# docker build -t $IMAGE_REPO_NAME:$IMAGE_TAG ./onepageapp
docker build -t $IMAGE_REPO_NAME:$IMAGE_TAG .
docker tag $IMAGE_REPO_NAME:$IMAGE_TAG $AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com/$IMAGE_REPO_NAME:$IMAGE_TAG

# Push doker image to ECR registry 
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com/$IMAGE_REPO_NAME:$IMAGE_TAG

aws ecs describe-tasks \
    --cluster fg-cluster01 \
    --region eu-central-1 \
    --tasks 5006c5e52b5248b28c853a1d21e751a0


aws ecs run-task \
    --cluster fg-cluster01  \
    --task-definition onepageapp-td:5 \
    --network-configuration awsvpcConfiguration="{subnets=[subnet-0858372f95e697017],securityGroups=[sg-0c712c431cce4c5ae],assignPublicIp=ENABLED}" \
    --enable-execute-command \
    --launch-type FARGATE \
    --platform-version 'LATEST' \
    --region eu-central-1

aws ecs execute-command --cluster fg-cluster01 \
    --task 6944e1087dbf42dc950d04168d5bf8c4 \
    --container onepageapp \
    --interactive \
    --command "/bin/sh"

# Create a new branch 
git checkout -b demo

# Push code from new branch to remote
git push origin demo 