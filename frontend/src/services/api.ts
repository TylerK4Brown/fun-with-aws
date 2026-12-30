// Home for all API calls. Nothing is wired up yet: these lists only label the dropdowns.
// Routes mirror iac/apigateway.tf (Lambda) and ec2/ec2_api.py (EC2).

export interface ApiEndpoint {
  method: 'GET' | 'POST'
  path: string
  description: string
}

export const lambdaEndpoints: ApiEndpoint[] = [
  { method: 'GET', path: '/', description: 'Hello from Lambda' },
  { method: 'POST', path: '/chat', description: 'Chat with Bedrock' },
]

export const ec2Endpoints: ApiEndpoint[] = [
  { method: 'GET', path: '/health', description: 'Health check' },
  { method: 'POST', path: '/agent', description: 'Chat with Bedrock' },
]
