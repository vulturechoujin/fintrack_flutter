from google import genai
import dotenv
import os
environment_file = dotenv.find_dotenv()
dotenv.load_dotenv(environment_file)
GEMINI_API_KEY = os.environ.get("GEMINI_API_KEY")
client = genai.Client(api_key=GEMINI_API_KEY)
AI_Prompt_List = ['Give me financial advice given the data.']
def query_json_spending_analysis(content_str:str): 
    interaction = client.interactions.create(
        model="gemini-3-flash-preview",
        input=AI_Prompt_List[0] + " " + content_str,
    )
    return interaction.output_text