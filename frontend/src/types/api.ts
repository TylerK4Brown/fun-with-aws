export type HttpMethod = 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE'

export interface ApiEndpoint {
  method: HttpMethod
  path: string
  description: string
  endpointLink: string
}

/** GET / (Lambda) and GET /health (EC2). Only Lambda includes a status. */
export interface MessageResponse {
  message: string
  status?: string
}

/** POST /chat (Lambda) and POST /agent (EC2). Only Lambda includes a status. */
export interface ReplyResponse {
  reply: string
  status?: string
}
