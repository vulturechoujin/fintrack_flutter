import os
import dotenv
from supabase import create_client
dotenv.load_dotenv('./assets/.env')
#creating a connection to supabase
supabase = create_client(
    os.environ.get("SUPABASE_URL"),
    os.environ.get("SUPABASE_SERVICE_ROLE_KEY")
)