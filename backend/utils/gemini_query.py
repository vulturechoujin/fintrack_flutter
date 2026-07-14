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
        input="Explain how AI works in a few words"
    )
        
    return interaction.output_text