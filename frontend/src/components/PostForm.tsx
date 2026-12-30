import { useState, type SubmitEvent } from 'react'
import type { ApiEndpoint } from '../types/api'
import SendButton from './SendButton'

interface PostFormProps {
  endpoint: ApiEndpoint
  pendingEndpoint: ApiEndpoint | null
  onSend: (endpoint: ApiEndpoint, message: string) => void
}

function PostForm({ endpoint, pendingEndpoint, onSend }: PostFormProps) {
  const [message, setMessage] = useState('')

  function onSubmit(event: SubmitEvent<HTMLFormElement>) {
    console.log(`Sending POST request to ${endpoint.method} ${endpoint.path} with message:`, message)
    event.preventDefault() // stops the browser from reloading the page
    onSend(endpoint, message)
  }

  return (
    <form className="mt-3 flex gap-2" onSubmit={onSubmit}>
      <input
        type="text"
        className="input input-sm flex-1"
        placeholder="Type a message..."
        aria-label={`Message for ${endpoint.method} ${endpoint.path}`}
        value={message}
        onChange={(event) => setMessage(event.target.value)}
        required
      />
      <SendButton
        type="submit"
        endpoint={endpoint}
        pendingEndpoint={pendingEndpoint}
      />
    </form>
  )
}

export default PostForm
