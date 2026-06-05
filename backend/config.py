import dotenv
import os

env = os.getenv("ENV", "production")
environment_file = dotenv.find_dotenv(f".env.{env}")
dotenv.load_dotenv(environment_file)
WEBHOOK_URL = os.getenv("WEBHOOK_URL")
WEBSOCKET_URL = os.getenv("WEBSOCKET_URL")
