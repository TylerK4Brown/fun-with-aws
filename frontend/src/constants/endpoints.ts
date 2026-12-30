import type { ApiEndpoint } from '../types/api'

// The endpoints shown in each dropdown. Add a line here when you add a route.

// Mirrors the routes in iac/apigateway.tf
export const lambdaEndpoints: ApiEndpoint[] = [
  { method: 'GET', path: '/', description: 'Hello from Lambda' },
  { method: 'POST', path: '/chat', description: 'Chat with Bedrock' },
]

// Mirrors the routes in ec2/ec2_api.py
export const ec2Endpoints: ApiEndpoint[] = [
  { method: 'GET', path: '/health', description: 'Health check' },
  { method: 'POST', path: '/agent', description: 'Chat with Bedrock' },
]
