import json
import boto3

bedrock = boto3.client("bedrock-runtime", region_name="us-east-1")
MODEL_ID = "amazon.nova-lite-v1:0"

def lambda_handler(event, context):

    method = event["requestContext"]["http"]["method"]
    path = event["rawPath"] # unused intentionally for now - we only have two paths

    if method == "GET":
        return {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'application/json'
            },
            'body': json.dumps('Hello from Lambda!')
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
                            "type": "text",
                            "text": event["body"]
                        }
                    ]
                }
            ]
        )
        return {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'application/json'
            },
            'body': json.dumps(resp)
        }

if __name__ == "__main__":
    print(json.dumps(lambda_handler({}, None), indent=4))