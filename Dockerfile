# Dockerfile for Code Hotspot Analysis (CodeMaat, maat-scripts, git, Python 3)

FROM ubuntu:22.04

# Set noninteractive mode for apt
ENV DEBIAN_FRONTEND=noninteractive

# Install system dependencies
RUN apt-get update && \
    apt-get install -y git python3 python3-pip openjdk-21-jre wget cloc && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Set up working directory
WORKDIR /app

# Clone code-maat
RUN git clone https://github.com/adamtornhill/code-maat.git /app/code-maat && \
    cd /app/code-maat && \
    wget https://github.com/adamtornhill/code-maat/releases/download/v1.0.4/code-maat-1.0.4-standalone.jar -O code-maat.jar

# Clone maat-scripts
RUN git clone https://github.com/adamtornhill/maat-scripts.git /app/maat-scripts

# Install Python dependencies for maat-scripts (if any)
RUN if [ -f /app/maat-scripts/requirements.txt ]; then pip3 install -r /app/maat-scripts/requirements.txt; fi

# Expose port for HTTP server
EXPOSE 8000

COPY run_analysis.sh /app/run_analysis.sh
RUN chmod +x /app/run_analysis.sh

# Set default entrypoint to run the analysis script
ENTRYPOINT ["/app/run_analysis.sh"]
