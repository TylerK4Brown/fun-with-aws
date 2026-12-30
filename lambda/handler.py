import json
import boto3

# initialize Bedrock client and model ID at the top of the file
# prevents subsequent lambda invocations from reinitializing the client and model ID
bedrock = boto3.client("bedrock-runtime", region_name="us-east-1")
MODEL_ID = "amazon.nova-lite-v1:0"

def lambda_handler(event, context):
    method = event["requestContext"]["http"]["method"]
    path = event["rawPath"] # unused intentionally for now - we only have two paths

    if method == "GET":
        return {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*'
            },
            'body': json.dumps({
                "message": "Hello from Lambda!",
                "status": "success"
            })
        }
    if method == "POST":
        # use bedrock coverse API to invoke model
        resp = bedrock.converse(
            modelId=MODEL_ID,
            messages=[
                {
                    "role": "user",
                    "content": [
                        {
                            "text": json.loads(event["body"])["message"]
                        }
                    ]
                }
            ]
        )
        reply = resp["output"]["message"]["content"][0]["text"]

        return {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*'
            },
            'body': json.dumps({
                'status': "success",
                'reply': reply
            })
        }