import os
import dotenv
from supabase import create_client
environment_file = dotenv.find_dotenv()
dotenv.load_dotenv(environment_file)
#creating a connection to supabase
supabase = create_client(
    os.environ.get("SUPABASE_URL"),
    os.environ.get("SUPABASE_SERVICE_ROLE_KEY")
)