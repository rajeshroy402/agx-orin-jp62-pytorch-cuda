#!/bin/bash
# install_pytorch_stack.sh
echo "Author: rajeshroy402@gmail.com"
# Complete setup for NVIDIA JetPack 6.2 (CUDA 12.6) + PyTorch 2.5.0 + Torchvision 0.20.0

set -e  # Exit immediately if a command exits with a non-zero status

echo "--- [1/6] Update System & Install Dependencies ---"
sudo apt-get update
sudo apt-get install -y libopenblas-base libopenmpi-dev libomp-dev \
    libjpeg-dev zlib1g-dev libpython3-dev libavcodec-dev libavformat-dev libswscale-dev \
    git wget python3-pip

echo "--- [2/6] Fix Missing CUDA Libraries (libcusparselt0) ---"
# This fixes the "ImportError: libcusparseLt.so.0" error
wget https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2204/arm64/cuda-keyring_1.1-1_all.deb
sudo dpkg -i cuda-keyring_1.1-1_all.deb
sudo apt-get update
sudo apt-get install -y libcusparselt0 libcusparselt-dev

echo "--- [3/6] Install PyTorch 2.5.0 (CUDA 12.6) ---"
# URL for JetPack 6.2 compatible wheel
TORCH_WHEEL="torch-2.5.0a0+872d972e41.nv24.08.17622132-cp310-cp310-linux_aarch64.whl"
TORCH_URL="https://developer.download.nvidia.com/compute/redist/jp/v61/pytorch/$TORCH_WHEEL"

if [ ! -f "$TORCH_WHEEL" ]; then
    wget -q --show-progress "$TORCH_URL"
else
    echo "Found existing wheel, skipping download."
fi

# Uninstall potential wrong versions first
pip3 uninstall -y torch torchvision ultralytics || true
pip3 install "$TORCH_WHEEL"

echo "--- [4/6] Build & Install Torchvision v0.20.0 ---"
# Torchvision 0.20.0 is the required match for PyTorch 2.5
if [ ! -d "torchvision" ]; then
    git clone https://github.com/pytorch/vision torchvision
fi

cd torchvision
git fetch --all --tags
git checkout v0.20.0
# Clean previous builds
python3 setup.py clean
# Install
python3 setup.py install --user
cd ..  # Return to main directory

echo "--- [5/6] Install Ultralytics ---"
# Install without deps to prevent it from overwriting our custom torch
pip3 install ultralytics --no-deps

echo "--- [6/6] Final Verification ---"
python3 -c "import torch; print(f'✅ SUCCESS! PyTorch {torch.__version__} is installed.'); print(f'🔥 CUDA Available: {torch.cuda.is_available()}'); print(f'🚀 Device: {torch.cuda.get_device_name(0)}')"
