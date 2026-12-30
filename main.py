# Will evenutally build out
import requests, json
import os
from dotenv import load_dotenv

load_dotenv()

API_URL = os.getenv("API_URL")
EC2_URL = os.getenv("EC2_URL")

print(f"API_URL: {API_URL}")
print(f"EC2_URL: {EC2_URL}")

if __name__ == "__main__":
    #Test the default GET endpoint of the Lambda API
    response = requests.get(API_URL)
    print(f"RESPONSE FROM THE API FOR A DEFAULT PATH GET: {response.text}")

    # Tests bedrock invocation from our Lambda API
    chat_msg = input("TESTING THE POST, enter your chat message\n: ")
    response = requests.post(f"{API_URL}chat", data=json.dumps({"message": chat_msg}), headers={"Content-Type": "application/json"})
    reply = print(json.dumps(response.text, indent=4))

    # Test the health endpoint of the EC2 instance
    ec2_response = requests.get(f"{EC2_URL}health")
    json_response = json.loads(ec2_response.text)
    print(type(json_response))
    print()
    print(f"RESPONSE FROM THE EC2 INSTANCE FOR /health: {json_response['message']}")

    # Test the bedrock endpoint EC2
    ec2_chat_msg = input("TESTING THE EC2 POST, enter your chat message:\n ")
    ec2_response = requests.post(
        f"{EC2_URL}agent", 
        data=json.dumps({"message": ec2_chat_msg}), 
        headers={"Content-Type": "application/json"}
    )
    ec2_reply = json.loads(ec2_response.text)["reply"]
    print(f"RESPONSE FROM THE EC2 INSTANCE FOR /agent: {ec2_reply}")