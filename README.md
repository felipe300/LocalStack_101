# LocalStack

> [!IMPORTANT]
> [ LocalStack ](https://www.localstack.cloud/)

_**LocalStack** is a cloud service emulator that allows you to run a complete **AWS environment on your own computer** (using Docker) without the need to connect to the internet or possess a real Amazon account_.

- Emulator: It mimics the behavior of AWS APIs.
- Local Execution: It runs locally on your machine, saving costs and allowing for offline development.
- Docker-based: It uses containers for easy setup and consistency.

**Advantages**

- Cost Savings: You can experiment, run integration tests, and develop for AWS without spending a single cent on cloud bills.
- Offline Development: You can code and test your cloud infrastructure on a plane, a train, or anywhere without an internet connection.
- Instant Feedback: Deployments to LocalStack are nearly instantaneous compared to real AWS, where provisioning resources (like CloudFormation or RDS) can take minutes.
- Ease of Testing (CI/CD): It is excellent for automated pipelines. You can spin up a fresh "mini-cloud" for every test run and tear it down immediately, ensuring a clean state every time.
- Safety: There is zero risk of accidentally deleting production data or leaving expensive resources running (like a large EC2 instance) that could lead to a "surprise" bill.
- Hot Reloading: For Lambda functions, you can update your code locally and see the changes reflected immediately without having to redeploy.

**Disadvantages**

- Not a 100% Match: LocalStack is an emulator, not a clone. Some behaviors, error messages, or edge cases in real AWS may not be perfectly replicated.
- Service Limitations (Free vs. Pro):The Free version covers core services (S3, Lambda, DynamoDB, SQS).
  - Many advanced services (RDS, Cognito, EKS, Athena) and features like persistence (saving your data after a restart) are locked behind the Pro/Paid version.
- Resource Intensive: Running a full suite of AWS services inside Docker can consume a lot of RAM and CPU on your local computer.
- IAM Accuracy: It often struggles to perfectly replicate complex IAM (Identity and Access Management) permissions. A script that works in LocalStack might fail in real AWS due to a missing permission you didn't notice.
- Configuration Overhead: You often have to point your AWS CLI or SDKs to a specific local endpoint (e.g., `http://localhost:4566`), which requires extra configuration in your code.
- No "Scale" Testing: You cannot test how your application handles real-world cloud limits, such as network latency, throttling, or regional outages.

**Installation**

```sh
# Install Docker
docker --version

# Install AWS CLI
> curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
> unzip awscliv2.zip
> sudo ./aws/install
# I you get this warning
Found preexisting AWS CLI installation: /usr/local/aws-cli/v2/current. Please rerun install script with --update flag.
> sudo ./aws/install --update

❯ aws --version
aws-cli/2.32.23 Python/3.13.11 Linux/6.17.4-76061704-generic exe/x86_64.pop.22

# For local development with LocalStack use "AWSlocal" instead of "AWS CLI"
# Install Python
sudo apt install python3-pip python3-venv
python3 --version

# Install AWSlocal
pip install awscli-local

awslocal --version
aws-cli/2.32.23 Python/3.13.11 Linux/6.17.4-76061704-generic exe/x86_64.pop.22
```

**Run**

```sh
# Go to Docker Hub and copy the run command
> docker run --rm -it -p 4566:4566 -p 4510-4559:4510-4559 localstack/localstack
```

Instead of using a command line, use Docker compose. `- "127.0.0.1:4566:4566" # LocalStack Gateway`.

- `docker-compose.yml`

```yml
services:
  localstack:
    container_name: "localstack-main"
    image: localstack/localstack:latest
    ports:
      - "4566:4566" # LocalStack Gateway
      - "4510-4559:4510-4559" # external services port range
    environment:
      - SERVICES=s3,sqs,dynamodb,lambda
      - ENFORCE_IAM=0
      - DEBUG=1
      - PERSISTANCE=1
    volumes:
      - "${LOCALSTACK_VOLUME_DIR:-./volume}:/var/lib/localstack"
      - "/var/run/docker.sock:/var/run/docker.sock"
```

```sh
# Look for your docker-compose up for LocalStack
> docker compose up
```

## S3

```sh
# Create bucket
awslocal s3 mb s3://my-test-bucket

# Load a file
awslocal s3 cp commands/s3_data/test.txt s3://my-test-bucket

# Download a file
awslocal s3 cp s3://my-test-bucket/test.txt test-download.txt

# Syncs your entire local s3_data folder with the bucket
awslocal s3 sync commands/s3_data/ s3://my-test-bucket

# List all buckets (the buckets have to contain something to show)
awslocal s3 ls s3://my-test-bucket

# Attach versioning
awslocal --endpoint-url=http://localhost:4566 s3api put-bucket-versioning --bucket my-test-bucket --versioning-configuration Status=Enabled

# Verify versioning status
awslocal s3api get-bucket-versioning --bucket my-test-bucket

# Attach policy
awslocal s3api put-bucket-policy --bucket my-test-bucket --policy file://commands/s3_data/policy.json

# Verify the policy is active
awslocal s3api get-bucket-policy --bucket my-test-bucket
```

## DynamoDB

To test DynamoDB give permissions to `./init.sh` and `./cleanup.sh`. Both bash files will run a docker compose command.

`init.sh`, will create a simple table `Users` with an unique key `UserId`, and it will populate the db with a single user to make tests.

`cleanup.sh`, will stop the docker container and will remove the volume, a simple cleanup.

```sh
# Make them executable
chmod +x init.sh
chmod +x cleanup.sh

# Go to your main directory
cd LocalStack_101

# Run Docker compose with DynamoDB
./init.sh

# Check the files in the commands folder to get more information
# Update an Item
awslocal dynamodb update-item \
    --table-name Users \
    --key file://read_data.json \
    --update-expression "SET Age = :age" \
    --expression-attribute-values file://update_data.json

# Delete an Item
awslocal dynamodb delete-item \
    --table-name Users \
    --key file://read_data.json

# Stop Docker compose with DynamoDB
./cleanup.sh
```

## Lambda

- `hanlder.py`

```python
def handler(event, context):
    print("Recieved Event", event)
    return {
            "statusCode": 200,
            "body": "Hello from Lambda in LocalStack"
    }
```

```sh
# Create a file
touch handler.py

# Zip the file
zip handler.zip handler.py

# Start docker-compose.yml
docker compose up

# Check if the service is available
curl http://localhost:4566/_localstack/health
# Check for Lambda
curl http://localhost:4566/_localstack/health | jq ".services.lambda"

# Create Lambda function
awslocal lambda create-function --function-name MyHandlerFunction --runtime python3.11 --handler handler.handler --zip-file fileb://handler.zip --role arn:aws:iam::000000000000:role/fake-role

# List Lambda functions
awslocal lambda list-functions

# Run Lambda
awslocal lambda invoke --function MyHandlerFunction --payload '{}' lambda_py_result.json

# Update Lambda
# Make a change in handler.py
awslocal lambda update-function-code --function-name MyHandlerFunction --zip-file fileb://handler.zip

# Node Example
zip handler_js.zip handler.js
awslocal lambda create-function \
    --function-name MyJSHandlerFunction \
    --runtime nodejs22.x \
    --handler handler_js.handler \
    --zip-file fileb://handler_js.zip \
    --role arn:aws:iam::000000000000:role/fake-role

awslocal lambda invoke --function MyJSHandlerFunction --payload '{}' lambda_js_result.json

awslocal lambda update-function-code \
    --function-name MyJSHandlerFunction \
    --zip-file fileb://handler_js.zip

# Stop docker-compose.yml
docker compose down
```

Create a bucket that every time you push a file it will trigger a Lambda function.

- `file.json`

```json
{
  "LambdaFunctionConfigurations": [
    {
      "LambdaFunctionArn": "arn:aws:lambda:us-east-1:000000000000:function:MyHandlerFunction",
      "Events": ["s3:ObjectCreated:*"]
    }
  ]
}
```

```sh
# Create bucket
awslocal s3 mb s3://my-lambda-bucket

# Give Permissions
awslocal lambda add-permission --function-name MyHandlerFunction --statement-id s3invoke --action lambda:InvokeFunction --principal s3.amazonaws.com --source-arn arn:aws:s3::my-lambda-bucket

# Remove Permissions
awslocal lambda remove-permission \
    --function-name MyHandlerFunction \
    --statement-id s3invoke

# Create notification
awslocal s3api put-bucket-notification-configuration --bucket my-lambda-bucket --notification-configuration file://commands/s3_lambda/file.json

# Before uploading - check for the error: '{}'
# if you get a json response is OK.
# check your dockers logs
awslocal s3api get-bucket-notification-configuration --bucket my-lambda-bucket

# Upload a file
awslocal s3 cp handler.py s3://my-lambda-bucket
```

## API Gateway

To test API Gateway, you will be using the file `handler.js`

```sh
# Create file
touch handler.js

# zip
zip handler_js.zip handler.js

# Create lambda function
awslocal lambda create-function --function-name MyLambdaFunction --runtime nodejs22.x --handler handler.handler --zip-file fileb://handler_js.zip --role arn:aws:iam::000000000000:role/fake-role

# Create a Rest API
# as a response you will get an 'id': 'kxqricx7mf'
awslocal apigateway create-rest-api --name "MyLambdaAPI"

# Get id from root resource '/'
# as a response you will get 'gm5he17tbi'
awslocal apigateway get-resources --rest-api-id kxqricx7mf --query "items[0].id" --output text

# Create Get Method
awslocal apigateway put-method --rest-api-id kxqricx7mf --resource-id gm5he17tbi --http-method GET --authorization-type NONE

# Connect Lambda function with Get Method
awslocal apigateway put-integration --rest-api-id kxqricx7mf --resource-id gm5he17tbi --http-method GET --type AWS_PROXY --integration-http-method POST --uri arn:aws:apigateway:us-east-1:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-1:000000000000:function:MyLambdaFunction/invocations

# Give Permissions to incoke Lambda function
awslocal lambda add-permission --function-name MyLambdaFunction --statement-id apigateway-test --action lambda:InvokeFunction --principal apigateway.amazonaws.com

# Deploy of the API
# as a response you will get: "id": "hlbtr0j4cx",
awslocal apigateway create-deployment --rest-api-id kxqricx7mf --stage-name dev

# Consume Endpoint
# the port comes from 'docker-compose.yml'
# Rest api id kxqricx7mf
# Special route of LocalStack to simulate requests: _user_request_
curl http://localhost:4566/restapis/kxqricx7mf/dev/_user_request_/

# Check the response in your browser
http://localhost:4566/restapis/kxqricx7mf/dev/_user_request_/
```

Example API Response from create an API

```json
{
  "id": "kxqricx7mf",
  "name": "MyLambdaAPI",
  "createdDate": "2025-12-29T16:35:50-03:00",
  "apiKeySource": "HEADER",
  "endpointConfiguration": {
    "types": ["EDGE"],
    "ipAddressType": "ipv4"
  },
  "disableExecuteApiEndpoint": false,
  "rootResourceId": "gm5he17tbi"
}
```
