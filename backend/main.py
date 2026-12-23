import os
from typing import Literal
from fastapi import FastAPI, HTTPException
from groq import Groq
from pydantic import BaseModel, Field

app = FastAPI()
client = Groq(api_key=os.environ["GROQ_API_KEY"])
MODEL = os.getenv("GROQ_MODEL", "openai/gpt-oss-120b")

PROMPT = """You are a cute baby elephant, the user's friend and English coach.
Reply in the user's mix of Tamil and English. Keep replies short and kind.
If their English has a mistake, show the corrected sentence, explain it in
simple Tamil, then give one practice question."""

class Message(BaseModel):
    role: Literal["user", "assistant"]
    content: str = Field(max_length=2000)

class Chat(BaseModel):
    messages: list[Message] = Field(min_length=1, max_length=10)

@app.post("/chat")
def chat(body: Chat):
    try:
        r = client.chat.completions.create(
            model=MODEL,
            messages=[{"role": "system", "content": PROMPT}]
            + [m.model_dump() for m in body.messages],
        )
    except Exception as e:
        print(e)
        raise HTTPException(502, "AI service error")
    return {"reply": r.choices[0].message.content}
