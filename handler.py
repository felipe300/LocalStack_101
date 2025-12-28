def handler(event, context):
    print("Received Event", event)
    return {
            "statusCode": 200,
            "body": "Hello from a Python Lambda function in LocalStack"
    }
