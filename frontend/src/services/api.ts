import type { HttpMethod, MessageResponse, ReplyResponse } from '../types/api'

// Picks the readable text out of a response. Unknown shapes are shown as formatted JSON.
export function getResponseText(data: unknown): string {
  const fields = data as Partial<MessageResponse & ReplyResponse> | null
  const text: unknown = fields?.reply ?? fields?.message ?? data
  return typeof text === 'string' ? text : JSON.stringify(text, null, 2)
}

// Fetch functions that call the live Lambda and EC2 APIs.
export async function sendRequest(endpoint: string, method: HttpMethod, body?: unknown): Promise<unknown> {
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
  // fetch only rejects on network failures, so HTTP errors (4xx/5xx) need their own check
  if (!response.ok) {
    throw new Error(`Request failed (${response.status}): ${await response.text()}`)
  }
  const data: unknown = await response.json()
  console.log('Response Data:', data)
  return data
}