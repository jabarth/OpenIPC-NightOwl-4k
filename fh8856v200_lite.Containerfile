FROM ubuntu:22.04 AS builder

# Install dependencies based on OpenIPC builder requirements
RUN apt-get update && \
    apt-get install -y \
        automake \
        autotools-dev \
        bc \
        build-essential \
        curl \
        fzf \
        git \
        libtool \
        rsync \
        unzip \
        mc \
        tree \
        python3 \
        python3-pip \
        wget \
        cpio && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Clone the OpenIPC firmware repository
RUN git clone --depth 1 https://github.com/OpenIPC/firmware.git /firmware

# Set working directory
WORKDIR /firmware

# Default variant for FH8656 (adaptable; use fh8856v200_lite as proxy)
ARG VARIANT=fh8856v200_lite

# Run the build script
RUN make BOARD=${VARIANT} all

# --- Final stage --- 
FROM scratch
LABEL maintainer="Gemini CLI Agent"

# Copy the built firmware from the builder stage
COPY --from=builder /firmware/output/ /firmware/

# Set the default command to list the firmware files
CMD ["ls", "-la", "/firmware/"]