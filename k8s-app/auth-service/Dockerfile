FROM python:3.13-slim AS test

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .
COPY tests ./tests

RUN python -m unittest discover -s tests

FROM python:3.13-slim

WORKDIR /app

COPY --from=test /usr/local /usr/local
COPY app.py .

EXPOSE 5000

CMD [ "python", "app.py" ]
