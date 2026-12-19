FROM python:3.13-slim
WORKDIR /srv
RUN pip install --no-cache-dir Flask==3.1.2 gunicorn==23.0.0
COPY app.py .
COPY static static
USER 10001:10001
HEALTHCHECK --interval=10s CMD python -c "import urllib.request;urllib.request.urlopen('http://localhost:8000/health')"
CMD ["gunicorn","-b","0.0.0.0:8000","app:app"]
