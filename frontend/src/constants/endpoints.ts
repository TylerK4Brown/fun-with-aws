import type { ApiEndpoint } from '../types/api'
const LAMBDA_API_URL = import.meta.env.VITE_LAMBDA_API_URL
const EC2_API_URL = import.meta.env.VITE_EC2_API_URL

// The endpoints shown in each dropdown. Add a line here when you add a route.

// Mirrors the routes in iac/apigateway.tf
export const lambdaEndpoints: ApiEndpoint[] = [
  { method: 'GET', path: '/', description: 'Hello from Lambda', endpointLink: `${LAMBDA_API_URL}` },
  { method: 'POST', path: '/chat', description: 'Chat with Bedrock', endpointLink: `${LAMBDA_API_URL}chat` },
]

// Mirrors the routes in ec2/ec2_api.py
export const ec2Endpoints: ApiEndpoint[] = [
  { method: 'GET', path: '/health', description: 'Health check', endpointLink: `${EC2_API_URL}health` },
  { method: 'POST', path: '/agent', description: 'Chat with Bedrock', endpointLink: `${EC2_API_URL}agent` },
]
