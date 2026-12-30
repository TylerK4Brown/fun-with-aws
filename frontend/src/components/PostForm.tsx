import { useState, type SubmitEvent } from 'react'
import type { ApiEndpoint } from '../types/api'

interface PostFormProps {
  endpoint: ApiEndpoint
}

function PostForm({ endpoint }: PostFormProps) {
  const [message, setMessage] = useState('')

  // SAMPLE: replace the console.log with a call to a fetch function in services/api.ts.
  function onSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault() // stops the browser from reloading the page
    const body = { message }
    console.log(`${endpoint.method} ${endpoint.path}`, body)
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
