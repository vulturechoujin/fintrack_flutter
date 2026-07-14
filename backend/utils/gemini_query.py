from google import genai
import dotenv
import os
environment_file = dotenv.find_dotenv()
dotenv.load_dotenv(environment_file)
GEMINI_API_KEY = os.environ.get("GEMINI_API_KEY")
client = genai.Client(api_key=GEMINI_API_KEY)
def query_json_spending_analysis(content_str=""):
    
    interaction = client.interactions.create(
        model="gemini-3.5-flash",
        input="Give me 3 popular anime movies."  + """Return JSON with: 
        name,company,director""",
        response_format={
            "type": "text",
            "mime_type": "application/json",
            "schema": Recipe.model_json_schema()
        },
    )

    response = client.models.generate_content(
        model="gemini-3.5-flash",
        contents="Give me 3 popular anime movies."  + """Return JSON with: 
        name,company,director""",  
        config={"response_mime_type": "application/json"}
    )
    return response