const request = require('supertest');
const app = require('../src/app');
const mongoose = require('mongoose');
const { MongoMemoryServer } = require('mongodb-memory-server');
const connectDB = require('../src/config/db');
const { connectRedis } = require('../src/config/redis');

let mongoServer;

beforeAll(async () => {
  process.env.JWT_ACCESS_SECRET = process.env.JWT_ACCESS_SECRET || 'test-access-secret';
  process.env.JWT_REFRESH_SECRET = process.env.JWT_REFRESH_SECRET || 'test-refresh-secret';
  delete process.env.REDIS_URL;
  await connectRedis();
  mongoServer = await MongoMemoryServer.create();
  process.env.MONGO_URL = mongoServer.getUri();
  await connectDB();
});

afterAll(async () => {
  await mongoose.disconnect();
  await mongoServer.stop();
});

describe('Auth Endpoints', () => {
  it('should return 422 for invalid signup', async () => {
    const res = await request(app).post('/api/v1/auth/signup').send({
      email: 'invalid',
    });
    expect(res.statusCode).toEqual(422); // Unprocessable Entity because of validation
  });

  it('should signup, login with normalized email, fetch /me, and refresh token', async () => {
    const signupRes = await request(app).post('/api/v1/auth/signup').send({
      name: 'Fast User',
      email: 'FastUser@Example.com',
      password: 'Password123',
    });
    expect(signupRes.statusCode).toEqual(201);
    expect(signupRes.body.success).toBe(true);
    expect(signupRes.body.data.accessToken).toBeTruthy();
    expect(signupRes.body.data.refreshToken).toBeTruthy();

    const loginRes = await request(app).post('/api/v1/auth/login').send({
      email: 'fastuser@example.com',
      password: 'Password123',
    });
    expect(loginRes.statusCode).toEqual(200);
    expect(loginRes.body.success).toBe(true);
    const { accessToken, refreshToken } = loginRes.body.data;

    const meRes = await request(app)
      .get('/api/v1/auth/me')
      .set('Authorization', `Bearer ${accessToken}`);
    expect(meRes.statusCode).toEqual(200);
    expect(meRes.body.data.email).toEqual('fastuser@example.com');

    const refreshRes = await request(app)
      .post('/api/v1/auth/refresh')
      .send({ refreshToken });
    expect(refreshRes.statusCode).toEqual(200);
    expect(refreshRes.body.data.accessToken).toBeTruthy();
  });

  it('should return 401 for wrong password', async () => {
    const res = await request(app).post('/api/v1/auth/login').send({
      email: 'fastuser@example.com',
      password: 'WrongPassword',
    });
    expect(res.statusCode).toEqual(401);
    expect(res.body.success).toBe(false);
  });
});