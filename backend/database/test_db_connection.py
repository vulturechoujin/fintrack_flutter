from backend.database.database import supabase

try:
    result = supabase.table("AppAccount").select("*").execute()
    print("Supabase connection works")
    print(result)
except Exception as e:
    print(f"Connection failed: {e}")