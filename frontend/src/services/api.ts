// Fetch functions that call the live Lambda and EC2 APIs will go here.
export async function sendRequest(endpoint: string, method: 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE', body?: any) {
    if (body) {
        console.log('Request Body:', body)
    }
  const response = await fetch(endpoint, {
    method,
    headers: {
      'Content-Type': 'application/json',
    },
    body: body ? JSON.stringify(body) : undefined,
  })
  const data = await response.json()
  console.log('Response Data:', data)
  return data
}