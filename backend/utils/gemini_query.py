from google import genai
import dotenv
import os
environment_file = dotenv.find_dotenv()
dotenv.load_dotenv(environment_file)
GEMINI_API_KEY = os.environ.get("GEMINI_API_KEY"),
client = genai.Client(api_key=GEMINI_API_KEY)
def query_json_spending_analysis(content_str):
    response = client.models.generate_content(
        model="gemini-2.5-flash",
        contents="Analyze this spending data" + content_str + """Return JSON with: 
        merchant,category, amount""",  
        config={"response_mime_type": "application/json"}
    )
    return response