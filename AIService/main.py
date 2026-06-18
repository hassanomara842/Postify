import os
import google.generativeai as genai
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from dotenv import load_dotenv

load_dotenv()

app = FastAPI(title="Postify AI Service")

# Configure Gemini (Expects GEMINI_API_KEY in .env)
api_key = os.getenv("GEMINI_API_KEY", "DUMMY_KEY")
if api_key != "DUMMY_KEY":
    genai.configure(api_key=api_key)
else:
    print("WARNING: GEMINI_API_KEY not found. Using dummy key. API calls will return mock data.")

class PostRequest(BaseModel):
    topic: str
    tone: str = "professional" # professional, casual, promotional, funny
    dialect: str = "Modern Standard Arabic" # Egyptian, Saudi, Levantine, etc.
    platform: str = "Facebook"

class PostResponse(BaseModel):
    content: str
    hashtags: list[str]

@app.get("/")
def read_root():
    return {"status": "ok", "message": "Postify AI Service is running"}

@app.get("/health")
def health_check():
    return {"status": "healthy"}

@app.post("/generate", response_model=PostResponse)
async def generate_post(request: PostRequest):
    if api_key == "DUMMY_KEY":
        # Return a mock response if API key is not configured (for demo/testing)
        return PostResponse(
            content=f"[MOCK] 🚀 هذا بوست تجريبي باللهجة {request.dialect} عن {request.topic} بنبرة {request.tone} لمنصة {request.platform}.",
            hashtags=["#تجربة", f"#{request.platform}"]
        )

    try:
        model = genai.GenerativeModel('gemini-1.5-flash')
        
        prompt = f"""
        You are an expert social media manager for the Middle East.
        Write a highly engaging {request.platform} post about: "{request.topic}".
        
        Requirements:
        1. Language and Dialect: Must be written strictly in {request.dialect}.
        2. Tone of Voice: The tone must be {request.tone}.
        3. Emojis: Include relevant emojis naturally.
        4. Hashtags: Provide 3-5 trending and relevant hashtags at the end.
        
        Output format should be clean text ready for publishing. Do not output markdown code blocks.
        """
        
        response = model.generate_content(prompt)
        text_content = response.text
        
        # Simple extraction of hashtags (assuming they start with #)
        words = text_content.split()
        hashtags = [w for w in words if w.startswith('#')]
        
        return PostResponse(content=text_content, hashtags=hashtags)
        
    except Exception as e:
        import traceback
        error_details = traceback.format_exc()
        print(error_details)
        raise HTTPException(status_code=500, detail=f"{str(e)}")
