from fastapi import FastAPI,WebSocket,WebSocketDisconnect,Request
from dotenv import load_dotenv #dotenv is a library for loading environment variables from a .env file, used here to load environment variables for the application
from services.frontend_api import init_frontend
from fastapi.middleware.cors import CORSMiddleware
import uvicorn
from datetime import datetime
from utils.pdf_parser import parse_transaction
import utils.gemini_query as gemini_query
import database.database_operations as database
import schema.class_schema as schema
import algo.financial_warning as fin_alert
import utils.categorize_dataset as categorize
import pandas as pd
from utils.pdf_parser import parse_transaction
# This is a simple Flask application that defines a User class and a single route that returns a test user in JSON format. The application is set to run on all available IP addresses on port 8000, and it includes error handling to return any exceptions as JSON responses.
app = FastAPI()
origins = ["*"]
app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.middleware("http")
async def cache_header_middleware(request: Request, call_next):
    response = await call_next(request)
    response.headers["Cache-Control"] = "no-store"   
    return response

init_frontend(app)
if __name__ == '__main__':
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True
    )
    # parse_transaction()