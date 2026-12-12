FROM python:3.11-slim
WORKDIR /app
ENV PYTHONPATH=/app/src PYTHONUNBUFFERED=1
# CPU-only torch keeps the image small; remove the pytorch-forecasting stack if you only serve the GBM models
COPY requirements.txt .
RUN pip install --no-cache-dir torch --index-url https://download.pytorch.org/whl/cpu \
 && pip install --no-cache-dir -r requirements.txt
COPY . .
RUN python -m demandcast.data_generator && python -m demandcast.train_gbm
EXPOSE 8000
CMD ["uvicorn", "demandcast.api:app", "--host", "0.0.0.0", "--port", "8000"]
