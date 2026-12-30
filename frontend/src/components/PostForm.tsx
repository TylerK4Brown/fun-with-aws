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
      {/* The label draws the box, so its padding keeps the resize handle off the border. */}
      <label className="textarea textarea-sm min-h-2 flex-1 pr-2">
        <textarea
          className="block min-h-4 w-full resize-y"
          placeholder="Type a message..."
          aria-label={`Message for ${endpoint.method} ${endpoint.path}`}
          value={message}
          onChange={(event) => setMessage(event.target.value)}
          required
        />
      </label>
      <SendButton
        type="submit"
        endpoint={endpoint}
        pendingEndpoint={pendingEndpoint}
      />
    </form>
  )
}

export default PostForm
