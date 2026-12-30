from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import boto3
from pydantic import BaseModel

class AgentRequest(BaseModel):
    message: str

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"]
)

@app.get("/health")
def read_root():
    return {"message": "THIS IS AN EC2 API YIPPEE!!"}

@app.post("/agent")
async def agent_response(message: AgentRequest):
    bedrock = boto3.client("bedrock-runtime", region_name="us-east-1")
    model_id = "amazon.nova-lite-v1:0"
    
    response = bedrock.invoke_model(
        modelId=model_id,
        messages=[
            {
                "role": "user",
                "content": [
                    {
                        "text": message.message
                    }
                ]
            }
        ]
    )
    reply = response["output"]["messages"]["content"][0]["text"]
    return {
        "reply": reply
    }


