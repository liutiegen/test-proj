FROM test-acr-business-registry-vpc.cn-shanghai.cr.aliyuncs.com/test-llm-compressor/repo-test-proj:3.12-slim
WORKDIR /app
COPY app.py /app/app.py
CMD ["python", "/app/app.py"]