const express = require('express');
const os = require('os');

const app = express();
const PORT = process.env.PORT || 3000;
const VERSION = process.env.VERSION || '1.0';

// Request counter for demonstration
let requestCount = 0;

// Middleware to log requests
app.use((req, res, next) => {
  requestCount++;
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.path} - Request #${requestCount}`);
  next();
});

// Main endpoint
app.get('/', (req, res) => {
  const response = {
    message: 'Hello from Kubernetes!',
    hostname: os.hostname(),
    timestamp: new Date().toISOString(),
    version: VERSION,
    requestCount: requestCount,
    platform: os.platform(),
    nodeVersion: process.version,
    uptime: process.uptime(),
  };
  
  res.json(response);
});

// Health check endpoint (for Kubernetes probes)
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
  });
});

// Readiness check endpoint
app.get('/ready', (req, res) => {
  // In a real app, you'd check database connections, etc.
  res.status(200).json({
    status: 'ready',
    timestamp: new Date().toISOString(),
  });
});

// Info endpoint
app.get('/info', (req, res) => {
  res.json({
    hostname: os.hostname(),
    platform: os.platform(),
    arch: os.arch(),
    cpus: os.cpus().length,
    totalMemory: `${(os.totalmem() / 1024 / 1024 / 1024).toFixed(2)} GB`,
    freeMemory: `${(os.freemem() / 1024 / 1024 / 1024).toFixed(2)} GB`,
    uptime: `${(os.uptime() / 3600).toFixed(2)} hours`,
    nodeVersion: process.version,
    processUptime: `${(process.uptime() / 60).toFixed(2)} minutes`,
  });
});

// Simulate high CPU load (for testing auto-scaling later)
app.get('/stress', (req, res) => {
  const duration = parseInt(req.query.duration) || 5000; // 5 seconds default
  const start = Date.now();
  
  console.log(`Starting CPU stress test for ${duration}ms`);
  
  while (Date.now() - start < duration) {
    // Busy loop
    Math.random() * Math.random();
  }
  
  res.json({
    message: 'CPU stress test completed',
    duration: `${duration}ms`,
    hostname: os.hostname(),
  });
});

// Endpoint to simulate crash (for testing self-healing)
app.get('/crash', (req, res) => {
  console.log('Crash endpoint called - terminating process!');
  res.status(500).send('Simulating crash...');
  
  setTimeout(() => {
    process.exit(1);
  }, 100);
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    error: 'Not Found',
    path: req.path,
    hostname: os.hostname(),
  });
});

// Error handler
app.use((err, req, res, next) => {
  console.error('Error:', err);
  res.status(500).json({
    error: 'Internal Server Error',
    message: err.message,
    hostname: os.hostname(),
  });
});

// Start server
app.listen(PORT, '0.0.0.0', () => {
  console.log('='.repeat(50));
  console.log(`🚀 Hello Kubernetes App Starting`);
  console.log('='.repeat(50));
  console.log(`Server: http://0.0.0.0:${PORT}`);
  console.log(`Hostname: ${os.hostname()}`);
  console.log(`Version: ${VERSION}`);
  console.log(`Node.js: ${process.version}`);
  console.log(`Platform: ${os.platform()}`);
  console.log('='.repeat(50));
  console.log('Available endpoints:');
  console.log('  GET  /         - Main endpoint');
  console.log('  GET  /health   - Health check');
  console.log('  GET  /ready    - Readiness check');
  console.log('  GET  /info     - System information');
  console.log('  GET  /stress   - CPU stress test');
  console.log('  GET  /crash    - Simulate crash');
  console.log('='.repeat(50));
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM received, shutting down gracefully...');
  process.exit(0);
});

process.on('SIGINT', () => {
  console.log('SIGINT received, shutting down gracefully...');
  process.exit(0);
});
