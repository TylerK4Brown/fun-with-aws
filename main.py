# Will evenutally build out
import requests, json
API_URL = "https://0afwcfot32.execute-api.us-east-1.amazonaws.com/"

if __name__ == "__main__":
    response = requests.get(API_URL)
    print(f"RESPONSE FROM THE API FOR A DEFAULT PATH GET: {response.text}")

    chat_msg = input("TESTING THE POST, enter your chat message\n: ")
    response = requests.post(f"{API_URL}chat", data=json.dumps({"message": chat_msg}), headers={"Content-Type": "application/json"})
    reply = print(json.dumps(response.text, indent=4))