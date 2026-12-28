import json

def lambda_handler(event, context):
    return {
        'statusCode': 200,
        'headers': {
            'Content-Type': 'application/json'
        },
        'body': json.dumps('Hello from Lambda!')
    }

if __name__ == "__main__":
    print(json.dumps(lambda_handler({}, None), indent=4))