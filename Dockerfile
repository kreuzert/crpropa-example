FROM debian:bookworm

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    git \
    cmake \
    swig \
    gfortran \
    python3-dev \
    python3-pip \
    python3-venv \
    libfftw3-dev \
    libz-dev \
    libmuparser-dev \
    libhdf5-dev \
    libpkg-config \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

RUN pip install --no-cache-dir numpy jupyterhub jupyter

WORKDIR /opt
RUN git clone https://github.com/CRPropa/CRPropa3.git

WORKDIR /opt/CRPropa3
RUN mkdir build && cd build && \
    cmake .. \
        -DENABLE_PYTHON=ON \
        -DENABLE_HDF5=ON \
        -DENABLE_FFTW3F=ON \
        -DENABLE_OPENMP=ON \
        -DENABLE_TESTING=OFF \
        -DCMAKE_INSTALL_PREFIX=/opt/venv \
        -DPython_INSTALL_PACKAGE_DIR=/opt/venv/lib/python3.11/site-packages && \
    make -j$(nproc) && \
    make install

RUN pip install --no-cache-dir matplotlib scipy

WORKDIR /workspace

CMD ["python3"]
