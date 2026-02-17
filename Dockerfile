FROM python:3.11-slim

WORKDIR /app

# Copy dependency file first → better layer caching
COPY requirements.txt .

# Install dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of the code
COPY . .

# Default command = run all tests verbosely
CMD ["pytest", "-v"]