const Redis = require('ioredis');
const RedisMock = require('ioredis-mock');

let client;

const connectRedis = async () => {
  if (!process.env.REDIS_URL) {
    console.warn('REDIS_URL not set, using Redis mock.');
    client = new RedisMock();
    return;
  }

  console.log('Attempting to connect to Redis...');
  try {
    const realClient = new Redis(process.env.REDIS_URL, {
      maxRetriesPerRequest: 1,
      enableReadyCheck: true,
      lazyConnect: true,
      connectTimeout: 2000,
      retryStrategy: () => null, // Stop reconnecting on error
    });

    realClient.on('error', () => {
      // Suppress unhandled error events
    });

    await Promise.race([
      realClient.connect(),
      new Promise((_, reject) =>
        setTimeout(() => reject(new Error('Redis connect timeout')), 2500)
      ),
    ]);

    client = realClient;
    console.log('Redis connected successfully.');
  } catch (err) {
    console.warn('Redis connection failed, using mock:', err.message);
    client = new RedisMock();
  }
};

const getRedisClient = () => {
  if (!client) throw new Error('Redis client not initialized. Call connectRedis() first.');
  return client;
};

module.exports = { connectRedis, getRedisClient };
