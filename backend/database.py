import os
from dotenv import load_dotenv
from supabase import create_client

load_dotenv()
#creating a connection to supabase
supabase = create_client(
    os.environ.get("SUPABASE_URL"),
    os.environ.get("SUPABASE_SERVICE_ROLE_KEY")
)