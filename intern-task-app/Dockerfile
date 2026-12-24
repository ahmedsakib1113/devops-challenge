FROM python:3.13-slim

ENV PORT=8080

WORKDIR /app
COPY app/app.py .

USER 10001:10001

EXPOSE 8080
STOPSIGNAL SIGINT

CMD ["python", "app.py"]
