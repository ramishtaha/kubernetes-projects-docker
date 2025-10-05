# Hello Kubernetes Application

This is a simple Node.js application designed for learning Kubernetes concepts.

## Features

- RESTful API with multiple endpoints
- Health check endpoints for Kubernetes probes
- Request counting and logging
- System information endpoint
- CPU stress testing endpoint (for auto-scaling demonstrations)
- Crash simulation endpoint (for self-healing demonstrations)

## Endpoints

- `GET /` - Main endpoint, returns greeting with hostname
- `GET /health` - Health check endpoint
- `GET /ready` - Readiness check endpoint
- `GET /info` - System and process information
- `GET /stress?duration=5000` - CPU stress test (duration in ms)
- `GET /crash` - Simulate application crash

## Local Development

### Prerequisites
- Node.js 18+ installed
- npm or yarn

### Setup

```bash
# Install dependencies
npm install

# Run in development mode
npm run dev

# Run in production mode
npm start
```

Access the application at: http://localhost:3000

### Environment Variables

- `PORT` - Server port (default: 3000)
- `VERSION` - Application version (default: 1.0)

## Docker

### Build Image

```bash
docker build -t hello-kubernetes:1.0 .
```

### Run Container

```bash
docker run -p 3000:3000 hello-kubernetes:1.0
```

### Test Container

```bash
curl http://localhost:3000
```

## DigitalOcean Container Registry

### Push to Registry

```bash
# Tag image
docker tag hello-kubernetes:1.0 registry.digitalocean.com/your-registry/hello-kubernetes:1.0

# Login to registry
doctl registry login

# Push image
docker push registry.digitalocean.com/your-registry/hello-kubernetes:1.0
```

## Kubernetes Deployment

See the main project README for full deployment instructions.

### Quick Deploy

```bash
# Apply manifests
kubectl apply -f ../manifests/

# Check status
kubectl get pods
kubectl get services
```

## Testing

### Test Endpoints

```bash
# Main endpoint
curl http://localhost:3000/

# Health check
curl http://localhost:3000/health

# System info
curl http://localhost:3000/info

# CPU stress (10 second test)
curl http://localhost:3000/stress?duration=10000
```

### Test Self-Healing

```bash
# This will crash the application
# Kubernetes will automatically restart the pod
curl http://localhost:3000/crash
```

## License

MIT
