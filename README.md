## Getting Started

```
git submodule init derbynet
git submodule update derbynet
docker compose build
# Configure the CA
bash init-step-ca.sh
docker compose up -d
```

You'll need to specify which serial port to use in .env
