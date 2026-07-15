docker run -d \
  --name desktop-test \
  --privileged \
  -e RESOLUTION=1920x1080 \
  --shm-size=512m \
  -p 6080:6080 \
  -v ~/docker-vm-lab/DiskHolder:/data \
  ubuntu-desktop-lab


