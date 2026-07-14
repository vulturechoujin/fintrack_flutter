FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

RUN python -m nltk.downloader punkt
RUN python -m nltk.downloader punkt_tab

COPY . .

WORKDIR /app/backend
ENV PYTHONPATH=/app/backend
ENV ENV=production
CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port ${PORT:-8000}"]
# CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
