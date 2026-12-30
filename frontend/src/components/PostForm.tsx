import { useState, type SubmitEvent } from 'react'
import type { ApiEndpoint } from '../types/api'
import { sendRequest } from '../services/api'

interface PostFormProps {
  endpoint: ApiEndpoint
}

function PostForm({ endpoint }: PostFormProps) {
  const [message, setMessage] = useState('')

  function onSubmit(event: SubmitEvent<HTMLFormElement>) {
    console.log(`Sending POST request to ${endpoint.method} ${endpoint.path} with message:`, message)
    event.preventDefault() // stops the browser from reloading the page
    // wrap message in braces to send it as an object (body becomes {message: '...'})
    sendRequest(endpoint.endpointLink!, endpoint.method, { message })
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
      <button
        type="submit"
        className="btn btn-primary btn-sm"
        aria-label={`Send ${endpoint.method} ${endpoint.path}`}
      >
        Send
      </button>
    </form>
  )
}

export default PostForm
